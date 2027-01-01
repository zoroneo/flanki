import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../models/grammar_models.dart';

import 'grammar_contrast_matrix.dart';
import 'grammar_micro_lesson_list.dart';

/// Structured, card-based presentation for grammar unit core concepts.
/// Transforms long walls of text into distinct, scannable educational cards.
class GrammarConceptCardView extends StatelessWidget {
  final GrammarUnit unit;
  final bool isMobile;

  const GrammarConceptCardView({
    super.key,
    required this.unit,
    this.isMobile = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final raw = unit.coreConcept;
    final normalized = raw.replaceAll(RegExp(r'<br\s*/?>'), '\n').trim();
    final parts = normalized.split(RegExp(r'\n+(?=(?:<b>)?\d+\.\s)'));
    final hasContrast = GrammarContrastMatrix.hasContrastData(
      unit.unitId,
      unit.contrastMatrix,
    );

    final contentPad = isMobile ? AppEdgeInsets.h16 : AppEdgeInsets.zero;

    // Fallback if content doesn't match standard multi-part format
    if (parts.length < 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (unit.microLessons.isNotEmpty) ...[
            GrammarMicroLessonList(unit: unit, isMobile: isMobile),
            AppGaps.v16,
          ],
          if (hasContrast) ...[
            GrammarContrastMatrix(
              unitId: unit.unitId,
              contrastData: unit.contrastMatrix,
              isMobile: isMobile,
            ),
            AppGaps.v16,
            Padding(
              padding: contentPad,
              child: Divider(
                height: 1,
                thickness: 1,
                color: colors.borderHairline,
              ),
            ),
            AppGaps.v16,
          ],
          Padding(
            padding: contentPad,
            child: RichCardContent(
              content: unit.coreConcept,
              crossAxisAlignment: CrossAxisAlignment.start,
              textAlign: TextAlign.start,
              textStyle: TextStyle(
                fontSize: isMobile ? AppTypography.small : AppTypography.base,
                height: AppTypography.lineHeightBody,
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
        ],
      );
    }

    final startsWithNumbered = RegExp(
      r'^(?:<b>)?\d+\.\s',
    ).hasMatch(parts.first.trim());
    final leadIntro = startsWithNumbered ? '' : parts.first.trim();
    final sections = startsWithNumbered ? parts : parts.sublist(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (unit.microLessons.isNotEmpty) ...[
          GrammarMicroLessonList(unit: unit, isMobile: isMobile),
          AppGaps.v16,
        ],
        if (leadIntro.isNotEmpty) ...[
          Padding(
            padding: contentPad,
            child: _buildLeadTakeawayCard(
              context,
              theme,
              colors,
              l10n,
              leadIntro,
            ),
          ),
          AppGaps.v12,
        ],
        if (hasContrast) ...[
          GrammarContrastMatrix(
            unitId: unit.unitId,
            contrastData: unit.contrastMatrix,
            isMobile: isMobile,
          ),
          AppGaps.v16,
        ],
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0 || hasContrast || leadIntro.isNotEmpty)
            Padding(
              padding: contentPad,
              child: Divider(
                height: 1,
                thickness: 1,
                color: colors.borderHairline,
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? AppSpacing.md : 0,
              vertical: isMobile ? AppSpacing.smPlus : AppSpacing.md,
            ),
            child: RichCardContent(
              content: sections[i].trim().replaceAll('\n', '<br/>'),
              crossAxisAlignment: CrossAxisAlignment.start,
              textAlign: TextAlign.start,
              textStyle: TextStyle(
                fontSize: isMobile ? AppTypography.small : AppTypography.base,
                height: AppTypography.lineHeightBody,
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Callout well for the core mindset takeaway
  Widget _buildLeadTakeawayCard(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
    String content,
  ) {
    return Container(
      padding: AppEdgeInsets.all16,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.grammarCoreConceptTitle,
            style: TextStyle(
              fontSize: AppTypography.nav,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.mutedForeground,
            ),
          ),
          AppGaps.v6,
          RichCardContent(
            content: content.replaceAll('\n', '<br/>'),
            crossAxisAlignment: CrossAxisAlignment.start,
            textAlign: TextAlign.start,
            textStyle: TextStyle(
              fontSize: isMobile ? AppTypography.small : AppTypography.base,
              height: AppTypography.lineHeightBody,
              color: theme.colorScheme.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
