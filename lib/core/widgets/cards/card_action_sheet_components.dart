import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../models/card.dart';
import '../../theme/app_tokens.dart';
import '../flanki_hairline_card.dart';

/// Shared color and localized label helpers for Anki card flags.
abstract final class CardFlagHelper {
  const CardFlagHelper._();

  static Color getColor(BuildContext context, CardFlag flag) {
    final colors = context.colors;
    return switch (flag) {
      CardFlag.none => AppColors.mutedGrey,
      CardFlag.red => colors.flagRed,
      CardFlag.orange => colors.flagOrange,
      CardFlag.green => colors.flagGreen,
      CardFlag.blue => colors.flagBlue,
      CardFlag.pink => colors.flagPink,
      CardFlag.turquoise => colors.flagTurquoise,
      CardFlag.purple => colors.flagPurple,
    };
  }

  static String getLabel(AppLocalizations l10n, CardFlag flag) {
    return switch (flag) {
      CardFlag.none => '',
      CardFlag.red => l10n.flagRedLabel,
      CardFlag.orange => l10n.flagOrangeLabel,
      CardFlag.green => l10n.flagGreenLabel,
      CardFlag.blue => l10n.flagBlueLabel,
      CardFlag.pink => l10n.flagPinkLabel,
      CardFlag.turquoise => l10n.flagTurquoiseLabel,
      CardFlag.purple => l10n.flagPurpleLabel,
    };
  }
}

/// Responsive 8-option flag picker that fits 320px+ without horizontal overflow.
class CardFlagSelector extends StatelessWidget {
  final CardFlag currentFlag;
  final ValueChanged<CardFlag> onSelectFlag;

  const CardFlagSelector({
    super.key,
    required this.currentFlag,
    required this.onSelectFlag,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelectFlag(CardFlag.none),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.touchTargetMin,
                ),
                child: Center(
                  child: Container(
                    width: AppDimensions.statDividerHeight,
                    height: AppDimensions.statDividerHeight,
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: currentFlag == CardFlag.none
                            ? theme.colorScheme.foreground
                            : colors.borderHairline,
                        width: currentFlag == CardFlag.none
                            ? AppDimensions.borderSelected
                            : AppDimensions.hairline,
                      ),
                    ),
                    child: Icon(
                      LucideIcons.ban,
                      size: AppIconSize.xsPlus,
                      color: currentFlag == CardFlag.none
                          ? theme.colorScheme.foreground
                          : theme.colorScheme.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        for (final flag in CardFlag.values.where((f) => f != CardFlag.none))
          Expanded(
            child: _FlagDotButton(
              color: CardFlagHelper.getColor(context, flag),
              isSelected: currentFlag == flag,
              onTap: () => onSelectFlag(flag),
            ),
          ),
      ],
    );
  }
}

class _FlagDotButton extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FlagDotButton({
    required this.color,
    required this.isSelected,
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.touchTargetMin,
          ),
          child: Center(
            child: Container(
              width: AppDimensions.statDividerHeight,
              height: AppDimensions.statDividerHeight,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(
                        color: theme.colorScheme.foreground,
                        width: AppDimensions.borderSelected,
                      )
                    : null,
              ),
              child: isSelected
                  ? const Icon(
                      LucideIcons.check,
                      size: AppIconSize.xsPlus,
                      color: AppColors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// 2x2 hairline FSRS stats grid displaying Stability, Difficulty, Reps, Lapses.
class CardFsrsStatsCard extends StatelessWidget {
  final CardModel card;

  const CardFsrsStatsCard({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    final hDivider = Divider(
      height: AppDimensions.hairline,
      thickness: AppDimensions.hairline,
      color: colors.borderHairline,
    );

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatCell(
                    label: l10n.stabilityLabel,
                    value: '${card.stability.toStringAsFixed(1)}d',
                  ),
                ),
                Container(
                  width: AppDimensions.hairline,
                  color: colors.borderHairline,
                ),
                Expanded(
                  child: _StatCell(
                    label: l10n.difficultyLabel,
                    value: card.difficulty.toStringAsFixed(1),
                  ),
                ),
              ],
            ),
          ),
          hDivider,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatCell(
                    label: l10n.repsLabel,
                    value: '${card.reps}',
                  ),
                ),
                Container(
                  width: AppDimensions.hairline,
                  color: colors.borderHairline,
                ),
                Expanded(
                  child: _StatCell(
                    label: l10n.lapsesLabel,
                    value: '${card.lapses}',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;

  const _StatCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppEdgeInsets.h16v12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.xSmallMuted,
          ),
          AppGaps.v2,
          Text(
            value,
            style: context.textStyles.code.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
