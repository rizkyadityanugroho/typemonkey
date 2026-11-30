import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:typemonkey/features/typing/data/typing_repository.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<String> paths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

TypingRepository _repo(_FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'));
  dio.httpClientAdapter = adapter;
  return TypingRepository(dio: dio);
}

void main() {
  group('getNewText', () {
    test('requests the given language and maps the DTO', () async {
      final adapter = _FakeAdapter(
        (_) => _json({
          'name': 'indonesian',
          'words': ['saya', 'makan'],
        }),
      );

      final text = await _repo(adapter).getNewText(languages: 'indonesian');

      expect(adapter.paths, ['/languages/indonesian']);
      expect(text.words.map((w) => w.word).join(' '), 'saya makan');
    });

    test('defaults to english when no language is given', () async {
      final adapter = _FakeAdapter(
        (_) => _json({
          'name': 'english',
          'words': ['hello'],
        }),
      );

      await _repo(adapter).getNewText();

      expect(adapter.paths, ['/languages/english']);
    });

    test('falls back to the bundled lipsum text on a Dio error', () async {
      final adapter = _FakeAdapter(
        (_) => _json({'error': 'boom'}, status: 500),
      );

      final text = await _repo(adapter).getNewText();

      expect(text.words, isNotEmpty);
    });
  });

  group('getLanguageOptions', () {
    test('returns the options with the first one as current', () async {
      final adapter = _FakeAdapter(
        (_) => _json({
          'option': ['english', 'indonesian'],
        }),
      );

      final config = await _repo(adapter).getLanguageOptions();

      expect(adapter.paths, ['/languages']);
      expect(config.options, ['english', 'indonesian']);
      expect(config.current, 'english');
    });

    test('falls back to english only on a Dio error', () async {
      final adapter = _FakeAdapter(
        (_) => _json({'error': 'boom'}, status: 503),
      );

      final config = await _repo(adapter).getLanguageOptions();

      expect(config.options, ['english']);
      expect(config.current, 'english');
    });
  });
}
