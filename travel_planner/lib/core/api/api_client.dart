import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

// R5: the only class that knows http exists (with the repositories).
// Out come decoded JSON or one of OUR exceptions — never a Response.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this.basePath = '',
    required this.store,
    this.onUnauthorized,
    this.apiKey,
  });

  /// The real network client. Lives here so main.dart needs no http.
  ApiClient.real({
    required String host,
    String basePath = '',
    required SecureStore store,
    VoidCallback? onUnauthorized,
    String? apiKey,
  }) : this(
         http.Client(),
         host: host,
         basePath: basePath,
         store: store,
         onUnauthorized: onUnauthorized,
         apiKey: apiKey,
       );

  final http.Client _client; // injected: tests pass a MockClient
  final SecureStore store; // R9: the token lives here
  final String host; // e.g. restcountries.com
  final String basePath; // e.g. /api/v1 for a MockAPI project

  /// F3: called on every 401, BEFORE the exception is thrown.
  /// main.dart passes "sign out and go to the login screen".
  final VoidCallback? onUnauthorized;

  /// A public API's own key (REST Countries v5). When it is set, it goes
  /// into Authorization INSTEAD of the user's token: our login token
  /// means nothing to someone else's server and must not leak there.
  final String? apiKey;

  static const timeout = Duration(seconds: 10); // one place (pool task 3)

  /// R5: addresses are built with Uri.https, never with '+'.
  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.https(host, '$basePath$path', query);

  // R9: the token is added HERE; repositories and screens never see it.
  Future<Map<String, String>> _headers({bool json = false}) async => {
    'Accept': 'application/json',
    if (json) 'Content-Type': 'application/json',
    if (apiKey case final k?)
      'Authorization': 'Bearer $k'
    else if (await store.readToken() case final t?)
      'Authorization': 'Bearer $t',
  };

  Future<dynamic> get(Uri uri) async {
    final headers = await _headers();
    final r = await _send(() => _client.get(uri, headers: headers));
    _check(r);
    return _decode(r);
  }

  Future<dynamic> post(Uri uri, Object body, {int expect = 201}) async {
    final headers = await _headers(json: true);
    final r = await _send(
      () => _client.post(uri, headers: headers, body: jsonEncode(body)),
    );
    _check(r);
    _expect(r, {expect});
    return _decode(r);
  }

  Future<dynamic> put(Uri uri, Object body) async {
    final headers = await _headers(json: true);
    final r = await _send(
      () => _client.put(uri, headers: headers, body: jsonEncode(body)),
    );
    _check(r);
    _expect(r, {200});
    return _decode(r);
  }

  Future<void> delete(Uri uri) async {
    final headers = await _headers();
    final r = await _send(() => _client.delete(uri, headers: headers));
    _check(r);
    _expect(r, {200, 204});
  }

  // 1. The wire. No answer at all -> NoConnectionException.
  Future<http.Response> _send(Future<http.Response> Function() call) async {
    final watch = Stopwatch()..start();
    try {
      final r = await call().timeout(timeout);
      // R11: debug only; method, path, status, time — never the token.
      if (kDebugMode) {
        log(
          '${r.request?.method} ${r.request?.url.path} → ${r.statusCode} '
          '(${watch.elapsedMilliseconds} ms)',
          name: 'api',
        );
      }
      return r;
    } on SocketException {
      throw const NoConnectionException(); // airplane mode, bad host
    } on TimeoutException {
      throw const NoConnectionException(); // Wi-Fi that leads nowhere
    } on http.ClientException {
      throw const NoConnectionException(); // http wraps socket errors
    }
  }

  // 2. The status, BEFORE the body.
  void _check(http.Response r) {
    final s = r.statusCode;
    if (s == 401) {
      onUnauthorized?.call(); // F3: the whole app goes back to login
      throw const UnauthorizedException();
    }
    if (s == 404) throw const NotFoundException();
    if (s >= 400 && s < 500) throw RequestException(s);
    if (s >= 500) throw ServerException(s);
  }

  void _expect(http.Response r, Set<int> ok) {
    if (!ok.contains(r.statusCode)) {
      throw BadResponseException('expected $ok, got ${r.statusCode}');
    }
  }

  // 3. The body.
  dynamic _decode(http.Response r) {
    if (r.bodyBytes.isEmpty) return null;
    try {
      // bytes as UTF-8: a server that forgets "charset=utf-8" would
      // otherwise turn ₸ and Қазақстан into garbage (latin1).
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }
}
