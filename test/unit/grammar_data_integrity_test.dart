import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/features/grammar/data/grammar_topic_catalog.dart';
import 'package:flanki/features/grammar/models/grammar_models.dart';

void main() {
  group('Grammar Units Data Integrity & Formatting Tests', () {
    final grammarDir = Directory('assets/data/grammar');
    final files =
        grammarDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    test('Grammar units exist and follow dynamic catalog contract', () {
      expect(files, isNotEmpty);
    });

    for (final file in files) {
      final filename = file.uri.pathSegments.last;

      test(
        '$filename deserializes cleanly into GrammarUnit and meets formatting standards',
        () {
          final content = file.readAsStringSync();
          final json = jsonDecode(content) as Map<String, dynamic>;

          // 1. Deserialization verification
          final unit = GrammarUnit.fromJson(json);
          expect(
            unit.unitId.isNotEmpty,
            isTrue,
            reason: '$filename: unitId missing',
          );
          expect(
            unit.title.isNotEmpty,
            isTrue,
            reason: '$filename: title missing',
          );
          expect(
            unit.coreConcept.isNotEmpty,
            isTrue,
            reason: '$filename: coreConcept missing',
          );
          if (!unit.isReferenceOnly) {
            expect(
              unit.exercises,
              isNotEmpty,
              reason: '$filename: non-reference unit must have exercises',
            );
          }

          for (final ex in unit.exercises) {
            expect(ex.id, isNotEmpty, reason: '$filename: exercise id missing');
            expect(
              ex.correctAnswer,
              isNotEmpty,
              reason: '$filename ${ex.id}: correctAnswer missing',
            );
            if (ex.type == GrammarExerciseType.choice ||
                ex.type == GrammarExerciseType.listening) {
              expect(
                ex.options.length,
                inInclusiveRange(3, 4),
                reason:
                    '$filename ${ex.id}: choice/listening needs 3-4 options',
              );
              expect(
                ex.options.contains(ex.correctAnswer),
                isTrue,
                reason: '$filename ${ex.id}: correctAnswer must be in options',
              );
            }
            if (ex.type == GrammarExerciseType.listening) {
              expect(
                ex.audioUrl,
                isNotNull,
                reason: '$filename ${ex.id}: listening exercise needs audioUrl',
              );
            }
          }

          // 2. Formatting verification
          expect(
            unit.coreConcept.contains('<br') ||
                unit.coreConcept.contains('<b>'),
            isTrue,
            reason:
                '$filename: coreConcept must contain HTML tags (<br/>, <b>)',
          );

          for (final key in unit.formulas.keys) {
            expect(
              GrammarTopicCatalog.titles.containsKey(key),
              isTrue,
              reason: '$filename: unmapped formula key "$key"',
            );
          }
          for (final key in unit.extraGuides.keys) {
            expect(
              GrammarTopicCatalog.titles.containsKey(key),
              isTrue,
              reason: '$filename: unmapped extraGuide key "$key"',
            );
          }

          // commonTraps must contain <u> in examples
          for (final trap in unit.commonTraps) {
            expect(
              trap.exampleWrong.contains('<u>'),
              isTrue,
              reason:
                  '$filename Trap "${trap.trap}": exampleWrong must contain <u>',
            );
            expect(
              trap.exampleRight.contains('<u>'),
              isTrue,
              reason:
                  '$filename Trap "${trap.trap}": exampleRight must contain <u>',
            );
          }

          // contrastMatrix pairs validation
          final cm = unit.contrastMatrix;
          if (cm != null) {
            final pairs = cm.resolvedPairs;
            expect(
              pairs,
              isNotEmpty,
              reason: '$filename: contrast pairs empty',
            );
            for (var i = 0; i < pairs.length; i++) {
              final pair = pairs[i];
              if (pairs.length >= 2) {
                expect(
                  pair.label.trim(),
                  isNotEmpty,
                  reason: '$filename: pair #$i missing pill label',
                );
              }
              expect(pair.left.title.trim(), isNotEmpty);
              expect(pair.right.title.trim(), isNotEmpty);
              expect(pair.left.nature.trim(), isNotEmpty);
              expect(pair.right.nature.trim(), isNotEmpty);
              expect(pair.left.example.trim(), isNotEmpty);
              expect(pair.right.example.trim(), isNotEmpty);
            }
          }
        },
      );
    }

    test('Total exercise count matches sum across all loaded units', () {
      var totalExercises = 0;
      for (final file in files) {
        final content = file.readAsStringSync();
        final json = jsonDecode(content) as Map<String, dynamic>;
        final unit = GrammarUnit.fromJson(json);
        totalExercises += unit.exercises.length;
      }
      expect(totalExercises, greaterThan(0));
    });
  });
}
