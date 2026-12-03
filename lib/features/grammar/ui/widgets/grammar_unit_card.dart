import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../models/grammar_models.dart';

class GrammarUnitCard extends StatelessWidget {
  final GrammarUnit unit;
  final UnitProgressSummary summary;
  final bool isMobile;
  final bool isBookmarked;

  const GrammarUnitCard({
    super.key,
    required this.unit,
    required this.summary,
    this.isMobile = false,
    this.isBookmarked = false,
  });

  String _formatUnitPrefix(String unitId) {
    final match = RegExp(r'(\d+)').firstMatch(unitId);
    if (match != null) {
      return 'Unit ${match.group(1)!.padLeft(2, '0')}';
    }
    return unitId;
  }

  /// Strips leading `"Unit XX: "` redundancy and splits trailing parenthetical
  /// translation `(Tiếng Việt)` into a clean secondary line.
  ({String headline, String? translation}) _splitUnitTitle(String rawTitle) {
    var clean = rawTitle.trim();
    clean = clean.replaceFirst(
      RegExp(r'^Unit\s+\d+\s*[:.-]\s*', caseSensitive: false),
      '',
    );
    final match = RegExp(r'^(.*?)\s*\(([^()]+)\)\s*$').firstMatch(clean);
    if (match != null) {
      final head = match.group(1)!.trim();
      final sub = match.group(2)!.trim();
      if (head.isNotEmpty && sub.isNotEmpty) {
        return (headline: head, translation: sub);
      }
    }
    return (headline: clean, translation: null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = context.colors;
    final levelText = unit.level.getLocalizedName(l10n);
    final unitPrefix = _formatUnitPrefix(unit.unitId);
    final parsedTitle = _splitUnitTitle(unit.title);
    final subtitleText =
        parsedTitle.translation ?? unit.category.getLocalizedName(l10n);

    return FlankiHairlineCard(
      padding: isMobile ? AppEdgeInsets.all16 : AppEdgeInsets.all20,
      onTap: () => context.push(AppRoutes.grammarTheory(unit.unitId)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: isMobile
            ? MainAxisAlignment.start
            : MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderRow(context, theme, l10n, '$unitPrefix · $levelText'),
              AppGaps.v8,
              Text(
                parsedTitle.headline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    (isMobile
                            ? context.textStyles.smallSemiBold
                            : context.textStyles.bodySemiBold)
                        .copyWith(height: AppTypography.lineHeightTight),
              ),
              AppGaps.v2,
              Text(
                subtitleText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ),
          if (isMobile) AppGaps.v12,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!unit.isReferenceOnly) ...[
                _buildMasteryBar(context, theme, colors),
                AppGaps.v12,
              ],
              if (!isMobile) ...[
                const Divider(height: AppDimensions.hairline),
                AppGaps.v12,
              ],
              _buildActionButtons(context, theme, colors, l10n),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    String metaLabel,
  ) {
    final FlankiStatusPill? statusPill;
    if (summary.ghostCount > 0) {
      statusPill = FlankiStatusPill(
        label: l10n.grammarMistakeCountPill(summary.ghostCount),
        tone: FlankiPillTone.due,
        padding: AppEdgeInsets.h8v4,
        borderRadius: AppRadius.borderMd,
      );
    } else if (summary.dueCount > 0) {
      statusPill = FlankiStatusPill(
        label: l10n.grammarDueCountPill(summary.dueCount),
        tone: FlankiPillTone.warning,
        padding: AppEdgeInsets.h8v4,
        borderRadius: AppRadius.borderMd,
      );
    } else if (summary.isMastered) {
      statusPill = FlankiStatusPill(
        label: l10n.grammarMasteredBadge,
        tone: FlankiPillTone.success,
        padding: AppEdgeInsets.h8v4,
        borderRadius: AppRadius.borderMd,
      );
    } else if (unit.kind == GrammarUnitKind.listening) {
      statusPill = FlankiStatusPill(
        label: l10n.grammarTypeListening,
        tone: FlankiPillTone.info,
        icon: LucideIcons.headphones,
        padding: AppEdgeInsets.h8v4,
        borderRadius: AppRadius.borderMd,
      );
    } else {
      statusPill = null;
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            metaLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.xSmall.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.mutedForeground,
            ),
          ),
        ),
        if (statusPill != null) ...[AppGaps.h8, statusPill],
        if (isBookmarked) ...[
          AppGaps.h6,
          Icon(
            LucideIcons.bookmarkCheck,
            size: AppIconSize.xsPlus,
            color: theme.colorScheme.primary,
          ),
        ],
      ],
    );
  }

  Widget _buildMasteryBar(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
  ) {
    final total = unit.totalExercises > 0
        ? unit.totalExercises
        : summary.totalExercises;
    final ratio = (summary.masteryPercentage / 100.0).clamp(0.0, 1.0);
    final pct = summary.masteryPercentage.toStringAsFixed(0);

    return Row(
      children: [
        Expanded(child: FlankiProgressBar(value: ratio)),
        AppGaps.h12,
        Text(
          '${summary.completedCount}/$total · $pct%',
          style: context.textStyles.xSmall.copyWith(
            fontWeight: summary.isMastered ? FontWeight.w600 : FontWeight.w500,
            color: summary.isMastered
                ? colors.ratingEasyInk
                : theme.colorScheme.mutedForeground,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
  ) {
    if (!isMobile) {
      final desktopTheoryButton = SizedBox(
        height: AppDimensions.buttonHeightStandard,
        child: GhostButton(
          size: ButtonSize.small,
          alignment: Alignment.center,
          leading: const Icon(LucideIcons.fileText, size: AppIconSize.sm),
          onPressed: () => context.push(AppRoutes.grammarTheory(unit.unitId)),
          child: Text(l10n.grammarTheoryButton, maxLines: 1, softWrap: false),
        ),
      );

      if (unit.isReferenceOnly) {
        return Align(
          alignment: Alignment.centerLeft,
          child: desktopTheoryButton,
        );
      }

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          desktopTheoryButton,
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push(AppRoutes.grammarPractice(unit.unitId)),
              child: Container(
                height: AppDimensions.buttonHeightStandard,
                padding: AppEdgeInsets.h12,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: AppRadius.borderMd,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.grammarPracticeButton,
                      maxLines: 1,
                      softWrap: false,
                      style: context.textStyles.nav.copyWith(
                        color: theme.colorScheme.foreground,
                      ),
                    ),
                    AppGaps.h4,
                    Icon(
                      LucideIcons.arrowRight,
                      size: AppIconSize.sm,
                      color: theme.colorScheme.foreground,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    final theoryButton = OutlineButton(
      size: ButtonSize.small,
      alignment: Alignment.center,
      onPressed: () => context.push(AppRoutes.grammarTheory(unit.unitId)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.bookOpen, size: AppIconSize.xsPlus),
          AppGaps.h4,
          Flexible(
            child: Text(
              l10n.grammarTheoryButton,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    final practiceButton = PrimaryButton(
      size: ButtonSize.small,
      alignment: Alignment.center,
      onPressed: () => context.push(AppRoutes.grammarPractice(unit.unitId)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.play, size: AppIconSize.xsPlus),
          AppGaps.h4,
          Flexible(
            child: Text(
              l10n.grammarPracticeButton,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (unit.isReferenceOnly) {
      return theoryButton;
    }

    return Row(
      children: [
        Expanded(child: theoryButton),
        AppGaps.h8,
        Expanded(child: practiceButton),
      ],
    );
  }
}
