import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/deck.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_icon_badge.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

class DeckPickerDropdown extends StatelessWidget {
  final dynamic l10n;
  final List<DeckModel> decks;
  final String selectedDeckId;
  final ValueChanged<String> onSelected;

  const DeckPickerDropdown({
    super.key,
    required this.l10n,
    required this.decks,
    required this.selectedDeckId,
    required this.onSelected,
  });

  DeckModel? _resolveSelectedDeck() {
    if (decks.isEmpty) return null;
    for (final deck in decks) {
      if (deck.id == selectedDeckId) return deck;
    }
    return decks.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedDeck = _resolveSelectedDeck();
    final title = selectedDeck?.title ?? (l10n.deckLabel as String);
    final description = selectedDeck?.description.trim() ?? '';

    return FlankiHairlineCard(
      padding: AppEdgeInsets.h12v8,
      onTap: decks.isEmpty ? null : () => _openDeckPickerModal(context),
      child: Row(
        children: [
          const FlankiIconBadge(
            icon: LucideIcons.folder,
            size: AppDimensions.buttonHeightStandard - 6,
            iconSize: AppIconSize.smPlus,
          ),
          AppGaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.smallSemiBold,
                ),
                if (description.isNotEmpty) ...[
                  AppGaps.v2,
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.xSmallMuted,
                  ),
                ],
              ],
            ),
          ),
          AppGaps.h8,
          Icon(
            LucideIcons.chevronDown,
            size: AppIconSize.md,
            color: theme.colorScheme.mutedForeground,
          ),
        ],
      ),
    );
  }

  void _openDeckPickerModal(BuildContext context) {
    final activeId = _resolveSelectedDeck()?.id ?? selectedDeckId;
    AdaptiveModal.show<void>(
      context: context,
      useRootNavigator: true,
      builder: (modalContext, isDesktop) {
        final theme = Theme.of(modalContext);
        final colors = modalContext.colors;

        return AdaptiveModalFrame(
          isDesktop: isDesktop,
          header: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md + AppSpacing.smPlus,
              isDesktop ? AppSpacing.md : AppSpacing.xs,
              AppSpacing.md + AppSpacing.smPlus,
              AppSpacing.smPlus,
            ),
            child: Text(
              l10n.editorSelectDeckTitle as String,
              style: theme.typography.base.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final deck in decks) ...[
                _DeckOptionTile(
                  deck: deck,
                  countLabel:
                      l10n.browserCardCountPill(deck.totalCount) as String,
                  isSelected: deck.id == activeId,
                  surfaceSubtle: colors.surfaceSubtle,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onSelected(deck.id);
                  },
                ),
                AppGaps.v4,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DeckOptionTile extends StatelessWidget {
  final DeckModel deck;
  final String countLabel;
  final bool isSelected;
  final Color surfaceSubtle;
  final VoidCallback onTap;

  const _DeckOptionTile({
    required this.deck,
    required this.countLabel,
    required this.isSelected,
    required this.surfaceSubtle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.touchTargetMin,
          ),
          padding: AppEdgeInsets.h12v8,
          decoration: BoxDecoration(
            color: isSelected ? surfaceSubtle : AppColors.transparent,
            borderRadius: AppRadius.borderMd,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      deck.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.small.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    if (deck.description.trim().isNotEmpty) ...[
                      AppGaps.v2,
                      Text(
                        deck.description.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.xSmallMuted,
                      ),
                    ],
                  ],
                ),
              ),
              AppGaps.h8,
              FlankiStatusPill(
                label: countLabel,
                tone: FlankiPillTone.neutral,
                padding: AppEdgeInsets.countBadge,
                borderRadius: AppRadius.borderFull,
              ),
              if (isSelected) ...[
                AppGaps.h8,
                Icon(
                  LucideIcons.check,
                  size: AppIconSize.sm,
                  color: theme.colorScheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
