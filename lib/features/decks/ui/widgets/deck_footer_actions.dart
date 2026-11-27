import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

/// Shared footer row for [DeckCard] and [GroupedDeckCard]:
/// displays due/new pills, total cards count, and a primary or secondary CTA.
class DeckFooterActions extends StatelessWidget {
  final int dueCount;
  final int newCount;
  final int totalCount;
  final bool isPrimaryCta;
  final VoidCallback onStudy;

  const DeckFooterActions({
    super.key,
    required this.dueCount,
    required this.newCount,
    required this.totalCount,
    required this.isPrimaryCta,
    required this.onStudy,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Wrap(
            spacing: AppSpacing.s6,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (dueCount > 0)
                FlankiStatusPill(
                  label: l10n.dueCardsCount(dueCount),
                  tone: FlankiPillTone.due,
                ),
              if (newCount > 0)
                FlankiStatusPill(
                  label: l10n.newCardsCount(newCount),
                  tone: FlankiPillTone.neutral,
                  fontWeight: FontWeight.w500,
                ),
              Text(
                l10n.cardsCount(totalCount),
                style: context.textStyles.monoMetric.copyWith(
                  fontFamily: AppTypography.fontFamilySans,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        AppGaps.h8,
        if (isPrimaryCta)
          PrimaryButton(
            alignment: Alignment.center,
            onPressed: onStudy,
            size: ButtonSize.small,
            leading: const Icon(LucideIcons.play, size: AppIconSize.sm),
            child: Text(l10n.studyNow, maxLines: 1, softWrap: false),
          )
        else
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onStudy,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.buttonHeightStandard,
                ),
                padding: AppEdgeInsets.h12v8,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: AppRadius.borderMd,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.reviewDeckAction,
                      maxLines: 1,
                      softWrap: false,
                      style: context.textStyles.nav.copyWith(
                        color: theme.colorScheme.foreground,
                      ),
                    ),
                    AppGaps.h4,
                    Icon(
                      LucideIcons.chevronRight,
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
}
