import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:typemonkey/core/config/dio_config.dart';

void main() {
  test('dioConfig builds a Dio with the base url and 20s timeouts', () {
    dotenv.loadFromString(envString: 'ENV=development');
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final dio = container.read(dioConfigProvider('http://example.test'));

    expect(dio.options.baseUrl, 'http://example.test');
    expect(dio.options.connectTimeout, const Duration(seconds: 20));
    expect(dio.options.receiveTimeout, const Duration(seconds: 20));
    expect(dio.options.sendTimeout, const Duration(seconds: 20));
    expect(dio.interceptors.whereType<LogInterceptor>(), isNotEmpty);
  });
}
