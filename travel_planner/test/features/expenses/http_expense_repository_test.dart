import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/expenses/http_expense_repository.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_api.dart';

void main() {
  test('getForTrip asks the SERVER to filter: /expenses?tripId=7', () async {
    late Uri asked;
    final repo = HttpExpenseRepository(
      testApi((req) async {
        asked = req.url;
        return jsonResponse('[$expenseJson]', 200);
      }, basePath: '/api/v1'),
    );
    final list = await repo.getForTrip('7');
    expect(asked.path, '/api/v1/expenses');
    expect(asked.queryParameters, {'tripId': '7'});
    expect(list.single.title, 'Train to Almaty');
  });

  test('404 on a filter = no expenses yet, not an error', () async {
    final repo = HttpExpenseRepository(
      testApi((_) async => http.Response('"Not found"', 404)),
    );
    expect(await repo.getForTrip('7'), isEmpty);
  });

  test('a loose filter match ("7" in "17") is dropped', () async {
    final other = (jsonDecode(expenseJson) as Map<String, dynamic>)
      ..['id'] = '12'
      ..['tripId'] = '17';
    final repo = HttpExpenseRepository(
      testApi(
        (_) async => jsonResponse('[$expenseJson, ${jsonEncode(other)}]', 200),
      ),
    );
    final list = await repo.getForTrip('7');
    expect(list.map((e) => e.id), ['11']);
  });

  test('a broken field -> BadResponseException naming the resource', () {
    final broken = (jsonDecode(expenseJson) as Map<String, dynamic>)
      ..['amount'] = 'free';
    final repo = HttpExpenseRepository(
      testApi((_) async => jsonResponse('[${jsonEncode(broken)}]', 200)),
    );
    expect(
      repo.getForTrip('7'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          contains('expenses'),
        ),
      ),
    );
  });
}
