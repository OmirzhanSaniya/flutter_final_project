import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/storage/secure_store.dart';

/// An ApiClient over a fake network and an in-memory secure store.
ApiClient testApi(
  MockClientHandler handler, {
  String host = 'example.test',
  String basePath = '',
  Map<String, String> secure = const {},
  void Function()? onUnauthorized,
}) {
  FlutterSecureStorage.setMockInitialValues(Map.of(secure));
  return ApiClient(
    MockClient(handler),
    host: host,
    basePath: basePath,
    store: const SecureStore(),
    onUnauthorized: onUnauthorized,
  );
}

/// A fresh temporary folder — never the real Documents.
Future<Directory> Function() tempDir() {
  final dir = Directory.systemTemp.createTempSync('travel_test');
  return () async => dir;
}

/// A JSON answer encoded as UTF-8 bytes, like a real server sends.
http.Response jsonResponse(String body, int status) =>
    http.Response.bytes(utf8.encode(body), status);
