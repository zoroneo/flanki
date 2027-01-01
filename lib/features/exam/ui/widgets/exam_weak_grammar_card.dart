import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../../grammar/models/grammar_unit.dart';
import '../../models/exam_models.dart';

/// Aggregated weak grammar recommendation derived from missed exam questions.
class WeakGrammarRecommendation {
  final GrammarUnit unit;
  final GrammarMicroLesson? lesson;
  final int wrongCount;

  const WeakGrammarRecommendation({
    required this.unit,
    this.lesson,
    required this.wrongCount,
  });

  String get targetRoute => lesson != null
      ? AppRoutes.grammarPractice(unit.unitId, lessonId: lesson!.id)
      : AppRoutes.grammarTheory(unit.unitId);
}

/// Groups wrong/unanswered exam questions by `(grammarUnitId, grammarLessonId)`,
/// resolves them against [units], and returns the top [limit] recommendations.
List<WeakGrammarRecommendation> computeWeakGrammarRecommendations({
  required List<ExamQuestionModel> questions,
  required ExamSubmissionModel submission,
  required List<GrammarUnit> units,
  int limit = 3,
}) {
  if (questions.isEmpty || units.isEmpty || limit <= 0) {
    return const [];
  }

  final unitsById = {for (final u in units) u.unitId: u};
  final counts = <(String, String), int>{};

  for (final q in questions) {
    final unitId = q.grammarUnitId?.trim();
    if (unitId == null || unitId.isEmpty) continue;
    if (!unitsById.containsKey(unitId)) continue;

    final userAnswer = (submission.answers[q.id] ?? '').trim().toUpperCase();
    final correctAnswer = q.correctAnswer.trim().toUpperCase();
    final isWrong = userAnswer.isEmpty || userAnswer != correctAnswer;
    if (!isWrong) continue;

    final lessonId = (q.grammarLessonId ?? '').trim();
    final key = (unitId, lessonId);
    counts[key] = (counts[key] ?? 0) + 1;
  }

  if (counts.isEmpty) return const [];

  final sorted = counts.entries.toList()
    ..sort((a, b) {
      final cmpCount = b.value.compareTo(a.value);
      if (cmpCount != 0) return cmpCount;
      final cmpUnit = a.key.$1.compareTo(b.key.$1);
      if (cmpUnit != 0) return cmpUnit;
      return a.key.$2.compareTo(b.key.$2);
    });

  final results = <WeakGrammarRecommendation>[];
  for (final entry in sorted.take(limit)) {
    final unit = unitsById[entry.key.$1];
    if (unit == null) continue;
    GrammarMicroLesson? matchedLesson;
    if (entry.key.$2.isNotEmpty) {
      for (final lesson in unit.microLessons) {
        if (lesson.id == entry.key.$2) {
          matchedLesson = lesson;
          break;
        }
      }
    }
    results.add(
      WeakGrammarRecommendation(
        unit: unit,
        lesson: matchedLesson,
        wrongCount: entry.value,
      ),
    );
  }

  return results;
}

/// Compact summary card recommending up to 3 grammar micro-lessons to review
/// based on mistakes recorded in the completed exam submission.
class ExamWeakGrammarCard extends StatelessWidget {
  final List<WeakGrammarRecommendation> recommendations;
  final AppLocalizations l10n;

  const ExamWeakGrammarCard({
    super.key,
    required this.recommendations,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    final colors = context.colors;

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.bookOpen, size: AppIconSize.xsPlus),
              AppGaps.h8,
              Expanded(
                child: Text(
                  l10n.examWeakGrammarTitle,
                  style: context.textStyles.bodySemiBold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          AppGaps.v12,
          for (var i = 0; i < recommendations.length; i++) ...[
            if (i > 0)
              Divider(
                height: AppSpacing.md,
                thickness: AppDimensions.hairline,
                color: colors.borderHairline,
              ),
            _RecommendationRow(
              recommendation: recommendations[i],
              l10n: l10n,
            ),
          ],
        ],
      ),
    );
  }
}

class _RecommendationRow extends StatelessWidget {
  final WeakGrammarRecommendation recommendation;
  final AppLocalizations l10n;

  const _RecommendationRow({
    required this.recommendation,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final title = recommendation.lesson?.title ?? recommendation.unit.title;
    final subtitle = recommendation.lesson != null
        ? recommendation.unit.title
        : null;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: context.textStyles.smallSemiBold,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...[
                AppGaps.v4,
                Text(
                  subtitle,
                  style: context.textStyles.xSmallMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        AppGaps.h8,
        FlankiStatusPill(
          label: l10n.examWeakGrammarWrongCount(recommendation.wrongCount),
          tone: FlankiPillTone.due,
          borderRadius: AppRadius.borderFull,
          padding: AppEdgeInsets.h8v4,
          fontSize: AppTypography.sub,
        ),
        AppGaps.h8,
        OutlineButton(
          size: ButtonSize.small,
          onPressed: () => context.push(recommendation.targetRoute),
          child: Text(l10n.examWeakGrammarPracticeCta),
        ),
      ],
    );
  }
}
