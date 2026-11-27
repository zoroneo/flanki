import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/deck.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_icon_badge.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import 'deck_footer_actions.dart';
import 'subdeck_row_item.dart';

class GroupedDeckCard extends HookWidget {
  final String parentName;
  final List<DeckModel> subdecks;
  final bool autoExpand;
  final bool isPrimaryCta;
  final void Function(String deckId) onStudyDeck;

  const GroupedDeckCard({
    super.key,
    required this.parentName,
    required this.subdecks,
    required this.autoExpand,
    this.isPrimaryCta = true,
    required this.onStudyDeck,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExpanded = useState(autoExpand);

    useEffect(() {
      if (autoExpand) {
        isExpanded.value = true;
      }
      return null;
    }, [autoExpand]);

    final totalDue = subdecks.fold<int>(0, (sum, d) => sum + d.dueCount);
    final totalNew = subdecks.fold<int>(0, (sum, d) => sum + d.newCount);
    final totalCards = subdecks.fold<int>(0, (sum, d) => sum + d.totalCount);

    final targetStudyDeck = subdecks.firstWhere(
      (d) => d.dueCount > 0,
      orElse: () => subdecks.firstWhere(
        (d) => d.newCount > 0,
        orElse: () => subdecks.first,
      ),
    );

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildParentHeader(
            context: context,
            theme: theme,
            isExpanded: isExpanded,
            totalDue: totalDue,
            totalNew: totalNew,
            totalCards: totalCards,
            targetStudyDeck: targetStudyDeck,
          ),
          if (isExpanded.value) ...[
            const Divider(height: AppDimensions.hairline),
            _buildSubdecksList(context: context, theme: theme),
          ],
        ],
      ),
    );
  }

  Widget _buildParentHeader({
    required BuildContext context,
    required ThemeData theme,
    required ValueNotifier<bool> isExpanded,
    required int totalDue,
    required int totalNew,
    required int totalCards,
    required DeckModel targetStudyDeck,
  }) {
    final l10n = context.l10n;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        isExpanded.value = !isExpanded.value;
      },
      child: Padding(
        padding: AppEdgeInsets.all16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FlankiIconBadge(
                  icon: isExpanded.value
                      ? LucideIcons.folderOpen
                      : LucideIcons.folder,
                ),
                AppGaps.h12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FlankiStatusPill(
                        label: l10n.subdecksCount(subdecks.length),
                        tone: FlankiPillTone.brandSoft,
                        padding: AppEdgeInsets.h8v2,
                        fontSize: AppTypography.caption,
                      ),
                      AppGaps.v4,
                      Text(
                        parentName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySemiBold.copyWith(
                          height: AppTypography.lineHeightTight,
                        ),
                      ),
                      AppGaps.v4,
                      Text(
                        l10n.importedFromApkg,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.nav.copyWith(
                          fontWeight: FontWeight.w400,
                          color: theme.colorScheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.ghost(
                  size: ButtonSize.small,
                  icon: AnimatedRotation(
                    turns: isExpanded.value ? 0.5 : 0.0,
                    duration: AppDurations.normal,
                    child: const Icon(
                      LucideIcons.chevronDown,
                      size: AppIconSize.md,
                    ),
                  ),
                  onPressed: () {
                    isExpanded.value = !isExpanded.value;
                  },
                ),
              ],
            ),
            AppGaps.v16,
            DeckFooterActions(
              dueCount: totalDue,
              newCount: totalNew,
              totalCount: totalCards,
              isPrimaryCta: isPrimaryCta,
              onStudy: () => onStudyDeck(targetStudyDeck.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubdecksList({
    required BuildContext context,
    required ThemeData theme,
  }) {
    final colors = context.colors;

    return Container(
      color: colors.surfaceSubtle,
      child: Padding(
        padding: AppEdgeInsets.v4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int index = 0; index < subdecks.length; index++) ...[
              if (index > 0)
                Divider(
                  height: AppDimensions.hairline,
                  indent: AppSpacing.xxxl,
                  endIndent: AppSpacing.md,
                  color: theme.colorScheme.border,
                ),
              SubdeckRowItem(deck: subdecks[index], onStudyDeck: onStudyDeck),
            ],
          ],
        ),
      ),
    );
  }
}
