import 'package:flanki/core/widgets/card_content_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CardContentParser implicit dictation typing', () {
    test('detects audio + cloze blank cards as dictation type-in', () {
      const front = '[sound:clip_01.mp3]\nWe will ____ the contract tomorrow.';
      expect(CardContentParser.isImplicitDictationCard(front), isTrue);
      expect(CardContentParser.hasTypeInput(front), isTrue);
      expect(CardContentParser.parse(front).hasTypeInput, isTrue);
    });

    test('detects audio + dot blank cards as dictation type-in', () {
      const front = '[sound:clip_02.mp3] Please send the .... by Friday.';
      expect(CardContentParser.isImplicitDictationCard(front), isTrue);
      expect(CardContentParser.hasTypeInput(front), isTrue);
    });

    test('does not trigger typing mode when audio or blank is missing', () {
      expect(
        CardContentParser.isImplicitDictationCard('[sound:clip.mp3] Hello world'),
        isFalse,
      );
      expect(
        CardContentParser.isImplicitDictationCard('We will ____ the report.'),
        isFalse,
      );
      expect(
        CardContentParser.hasTypeInput('[sound:clip.mp3] Hello world'),
        isFalse,
      );
    });

    test('extractDictationExpectedAnswer prefers bold span then first line', () {
      expect(
        CardContentParser.extractDictationExpectedAnswer(
          'We will <b>finalize</b> the contract.<br/>Chúng tôi sẽ chốt hợp đồng.',
        ),
        'finalize',
      );
      expect(
        CardContentParser.extractDictationExpectedAnswer(
          'invoice\nHóa đơn',
        ),
        'invoice',
      );
    });
  });
}
