import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/core/api/api_client.dart';
import 'package:joyfulpath_mobile/core/api/api_exception.dart';

import '../helpers/fakes.dart';

ApiClient clientWith(FakeAdapter adapter,
    {String? token, void Function()? onUnauthorized}) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test/api'))
    ..httpClientAdapter = adapter;
  return ApiClient(
      tokenReader: () => token, onUnauthorized: onUnauthorized, dio: dio);
}

void main() {
  test('adds bearer header when a token exists', () async {
    final adapter = FakeAdapter((_) => jsonBody('{}', 200));
    await clientWith(adapter, token: 'abc').get<Object?>('/x');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer abc');
  });

  test('auth:false requests carry no bearer header', () async {
    final adapter = FakeAdapter((_) => jsonBody('{}', 200));
    await clientWith(adapter, token: 'abc')
        .post<Object?>('/auth/login', auth: false);
    expect(adapter.requests.single.headers.containsKey('Authorization'),
        isFalse);
  });

  test('maps 401 to unauthorized and fires the expiry callback', () async {
    var fired = 0;
    final adapter = FakeAdapter(
        (_) => jsonBody('{"statusCode":401,"message":"Unauthorized"}', 401));
    final client =
        clientWith(adapter, token: 't', onUnauthorized: () => fired++);
    await expectLater(
      client.get<Object?>('/users/me'),
      throwsA(isA<ApiException>()
          .having((e) => e.kind, 'kind', ApiErrorKind.unauthorized)),
    );
    expect(fired, 1);
  });

  test('a failed login (auth:false) does not fire the expiry callback',
      () async {
    var fired = 0;
    final adapter = FakeAdapter(
        (_) => jsonBody('{"message":"Invalid credentials"}', 401));
    final client = clientWith(adapter, onUnauthorized: () => fired++);
    await expectLater(client.post<Object?>('/auth/login', auth: false),
        throwsA(isA<ApiException>()));
    expect(fired, 0);
  });

  test('joins validation message lists', () async {
    final adapter = FakeAdapter(
        (_) => jsonBody('{"message":["a is bad","b is bad"]}', 400));
    await expectLater(
      clientWith(adapter).post<Object?>('/x', body: {}),
      throwsA(isA<ApiException>()
          .having((e) => e.kind, 'kind', ApiErrorKind.validation)
          .having((e) => e.message, 'message', 'a is bad\nb is bad')),
    );
  });

  test('maps 500 to server', () async {
    final adapter = FakeAdapter((_) => jsonBody('{"message":"boom"}', 500));
    await expectLater(
      clientWith(adapter).get<Object?>('/x'),
      throwsA(isA<ApiException>()
          .having((e) => e.kind, 'kind', ApiErrorKind.server)),
    );
  });

  test('unwrapList accepts {data: []} and bare arrays', () {
    expect(unwrapList({'data': [{'a': 1}]}), [{'a': 1}]);
    expect(unwrapList([{'a': 2}]), [{'a': 2}]);
    expect(unwrapList(null), isEmpty);
  });
}
