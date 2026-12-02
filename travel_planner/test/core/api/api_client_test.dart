import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:travel_planner/core/api/api_exception.dart';

import '../../helpers/test_api.dart';

void main() {
  group('status -> exception', () {
    Future<void> expectStatus(int status, Matcher m) async {
      final api = testApi((_) async => http.Response('{}', status));
      await expectLater(api.get(api.uri('/x')), throwsA(m));
    }

    test('404', () => expectStatus(404, isA<NotFoundException>()));
    test('401', () => expectStatus(401, isA<UnauthorizedException>()));
    test('422', () => expectStatus(422, isA<RequestException>()));
    test(
      '500',
      () => expectStatus(
        500,
        isA<ServerException>().having((e) => e.status, 'status', 500),
      ),
    );
  });

  test('F3: a 401 calls onUnauthorized once, then throws', () async {
    var calls = 0;
    final api = testApi(
      (_) async => http.Response('{}', 401),
      onUnauthorized: () => calls++,
    );
    await expectLater(
      api.get(api.uri('/x')),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(calls, 1);
  });

  test('a 500 does not sign anybody out', () async {
    var calls = 0;
    final api = testApi(
      (_) async => http.Response('{}', 500),
      onUnauthorized: () => calls++,
    );
    await expectLater(api.get(api.uri('/x')), throwsA(isA<ServerException>()));
    expect(calls, 0);
  });

  test('UTF-8 from bytes: ₸ survives a server with no charset', () async {
    final api = testApi((_) async => jsonResponse('{"symbol": "₸"}', 200));
    final json = await api.get(api.uri('/x')) as Map<String, dynamic>;
    expect(json['symbol'], '₸');
  });

  test('SocketException -> NoConnectionException', () async {
    final api = testApi((_) async => throw const SocketException('down'));
    expect(api.get(api.uri('/x')), throwsA(isA<NoConnectionException>()));
  });

  test('a server that never answers -> NoConnectionException', () {
    fakeAsync((async) {
      final api = testApi((_) => Completer<http.Response>().future);
      Object? error;
      api.get(api.uri('/x')).catchError((Object e) => error = e);
      async.elapse(const Duration(seconds: 11)); // past the 10 s timeout
      expect(error, isA<NoConnectionException>());
    });
  });

  test('not JSON -> BadResponseException', () async {
    final api = testApi((_) async => http.Response('<html>', 200));
    expect(api.get(api.uri('/x')), throwsA(isA<BadResponseException>()));
  });

  test('the token becomes the Authorization header', () async {
    late http.BaseRequest sent;
    final api = testApi((req) async {
      sent = req;
      return http.Response('[]', 200);
    }, secure: {'token': 'tok_1'});
    await api.get(api.uri('/x'));
    expect(sent.headers['Authorization'], 'Bearer tok_1');
  });
}
