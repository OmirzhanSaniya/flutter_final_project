import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/http_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_api.dart';

void main() {
  final trip = Trip.fromJson(jsonDecode(tripJson) as Map<String, dynamic>);

  test('create: POST JSON to /api/v1/trips, expects 201', () async {
    late http.Request sent;
    final repo = HttpTripRepository(
      testApi((req) async {
        sent = req;
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        return jsonResponse(jsonEncode({...body, 'id': '42'}), 201);
      }, basePath: '/api/v1'),
    );
    final saved = await repo.create(trip.copyWith(id: ''));
    expect(saved.id, '42');
    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/v1/trips');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
  });

  test('create answered with 200 instead of 201 -> BadResponse', () async {
    final repo = HttpTripRepository(
      testApi((_) async => jsonResponse(tripJson, 200)),
    );
    expect(repo.create(trip), throwsA(isA<BadResponseException>()));
  });

  test('update: PUT /trips/7', () async {
    late http.Request sent;
    final repo = HttpTripRepository(
      testApi((req) async {
        sent = req;
        return jsonResponse(req.body, 200);
      }),
    );
    final saved = await repo.update(trip.copyWith(rating: 3));
    expect(sent.method, 'PUT');
    expect(sent.url.path, '/trips/7');
    expect(saved.rating, 3);
  });

  test('delete: DELETE /trips/7, 200 is fine', () async {
    late http.Request sent;
    final repo = HttpTripRepository(
      testApi((req) async {
        sent = req;
        return jsonResponse(tripJson, 200);
      }),
    );
    await repo.delete('7');
    expect(sent.method, 'DELETE');
  });

  test('getById 404 -> NotFoundException', () async {
    final repo = HttpTripRepository(
      testApi((_) async => jsonResponse('"Not found"', 404)),
    );
    expect(repo.getById('999'), throwsA(isA<NotFoundException>()));
  });
}
