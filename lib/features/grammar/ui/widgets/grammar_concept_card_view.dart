import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../models/grammar_models.dart';

import 'grammar_contrast_matrix.dart';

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

    // Fallback if content doesn't match standard multi-part format
    if (parts.length < 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasContrast) ...[
            GrammarContrastMatrix(
              unitId: unit.unitId,
              contrastData: unit.contrastMatrix,
              isMobile: isMobile,
            ),
            AppGaps.v12,
          ],
          Card(
            padding: isMobile ? AppEdgeInsets.h12v8 : AppEdgeInsets.all20,
            child: RichCardContent(
              content: unit.coreConcept,
              crossAxisAlignment: CrossAxisAlignment.start,
              textAlign: TextAlign.start,
              textStyle: TextStyle(
                fontSize: isMobile ? AppTypography.nav : AppTypography.base,
                height: 1.5,
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
        ],
      );
    }

    final startsWithNumbered = RegExp(r'^(?:<b>)?\d+\.\s')
        .hasMatch(parts.first.trim());
    final leadIntro = startsWithNumbered ? '' : parts.first.trim();
    final sections = startsWithNumbered ? parts : parts.sublist(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leadIntro.isNotEmpty) ...[
          _buildLeadTakeawayCard(context, theme, colors, l10n, leadIntro),
          AppGaps.v12,
        ],
        if (hasContrast) ...[
          GrammarContrastMatrix(
            unitId: unit.unitId,
            contrastData: unit.contrastMatrix,
            isMobile: isMobile,
          ),
          AppGaps.v12,
        ],
        _ExpandableDetailSection(
          sections: sections,
          isMobile: isMobile,
          theme: theme,
          colors: colors,
        ),
      ],
    );
  }

  /// Elegant callout card for the core mindset takeaway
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

/// Expandable accordion section to prevent wall-of-text fatigue.
/// Collapsed by default so user sees interactive visual tools first.
class _ExpandableDetailSection extends StatefulWidget {
  final List<String> sections;
  final bool isMobile;
  final ThemeData theme;
  final AppColorsExtension colors;

  const _ExpandableDetailSection({
    required this.sections,
    required this.isMobile,
    required this.theme,
    required this.colors,
  });

  @override
  State<_ExpandableDetailSection> createState() =>
      _ExpandableDetailSectionState();
}

class _ExpandableDetailSectionState extends State<_ExpandableDetailSection> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = !widget.isMobile;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final colors = widget.colors;
    final isMobile = widget.isMobile;

    if (!isMobile) {
      // Desktop: Render flat cards directly on the canvas without outer container border or accordion button
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: widget.sections.asMap().entries.map((entry) {
          final index = entry.key;
          final content = entry.value.trim();
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _buildSectionCard(
              context,
              theme,
              colors,
              index,
              content,
              false,
            ),
          );
        }).toList(),
      );
    }

    // Mobile: Clean subtle toggle + borderless section wells
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: AppEdgeInsets.h16v12,
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: AppRadius.borderLg,
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.bookOpen,
                  size: AppIconSize.sm,
                  color: theme.colorScheme.foreground,
                ),
                AppGaps.h8,
                Expanded(
                  child: Text(
                    context.l10n.grammarReadDetailedTheory(
                      widget.sections.length,
                    ),
                    style: TextStyle(
                      fontSize: AppTypography.small,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.foreground,
                    ),
                  ),
                ),
                Icon(
                  _isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: AppIconSize.sm,
                  color: theme.colorScheme.mutedForeground,
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: AppDurations.normal,
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _isExpanded
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.smPlus),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.sections.asMap().entries.map((entry) {
                      final index = entry.key;
                      final content = entry.value.trim();
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.smPlus,
                        ),
                        child: _buildSectionCard(
                          context,
                          theme,
                          colors,
                          index,
                          content,
                          isMobile,
                        ),
                      );
                    }).toList(),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    int index,
    String content,
    bool isMobile,
  ) {
    return Container(
      padding: isMobile ? AppEdgeInsets.all16 : AppEdgeInsets.all20,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: RichCardContent(
        content: content.replaceAll('\n', '<br/>'),
        crossAxisAlignment: CrossAxisAlignment.start,
        textAlign: TextAlign.start,
        textStyle: TextStyle(
          fontSize: isMobile ? AppTypography.small : AppTypography.base,
          height: AppTypography.lineHeightBody,
          color: theme.colorScheme.foreground,
        ),
      ),
    );
  }
}
