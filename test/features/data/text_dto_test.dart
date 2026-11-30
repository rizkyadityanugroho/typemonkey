import 'package:flutter_test/flutter_test.dart';
import 'package:typemonkey/features/typing/data/text_dto.dart';

void main() {
  group('TextDto', () {
    test('fromJson parses name and words', () {
      final dto = TextDto.fromJson({
        'name': 'english',
        'words': ['the', 'quick', 'fox'],
      });

      expect(dto.name, 'english');
      expect(dto.words, ['the', 'quick', 'fox']);
    });

    test('toJson round trips', () {
      final dto = TextDto(name: 'indonesian', words: ['saya', 'makan']);

      final copy = TextDto.fromJson(dto.toJson());

      expect(copy.name, 'indonesian');
      expect(copy.words, ['saya', 'makan']);
    });

    test('toEntity joins words with a space', () {
      final dto = TextDto(name: 'english', words: ['the', 'quick', 'fox']);

      final text = dto.toEntity();

      expect(text.words.length, 3);
      expect(text.words.map((w) => w.word).join(' '), 'the quick fox');
    });
  });
}
