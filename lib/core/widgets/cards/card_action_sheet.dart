import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../models/card.dart';
import '../../theme/app_tokens.dart';
import '../adaptive_modal.dart';
import '../flanki_hairline_card.dart';
import '../flanki_status_pill.dart';
import 'card_action_edit_form.dart';
import 'card_action_sheet_components.dart';

/// Adaptive card action sheet/dialog styled per Stitch `DESIGN.md`.
class CardActionSheet extends HookWidget {
  final CardModel card;
  final ValueChanged<CardFlag> onSetFlag;
  final VoidCallback onBury;
  final VoidCallback onSuspend;
  final void Function(String front, String back) onEdit;
  final VoidCallback? onDelete;
  final bool isDesktop;

  const CardActionSheet({
    super.key,
    required this.card,
    required this.onSetFlag,
    required this.onBury,
    required this.onSuspend,
    required this.onEdit,
    this.onDelete,
    this.isDesktop = false,
  });

  static Future<void> show(
    BuildContext context, {
    required CardModel card,
    required ValueChanged<CardFlag> onSetFlag,
    required VoidCallback onBury,
    required VoidCallback onSuspend,
    required void Function(String front, String back) onEdit,
    VoidCallback? onDelete,
  }) {
    return AdaptiveModal.show(
      context: context,
      useRootNavigator: true,
      desktopMaxWidth: 520,
      builder: (ctx, isDesktop) => CardActionSheet(
        card: card,
        onSetFlag: onSetFlag,
        onBury: onBury,
        onSuspend: onSuspend,
        onEdit: onEdit,
        onDelete: onDelete,
        isDesktop: isDesktop,
      ),
    );
  }

  /// Returns dynamic semantic flag color based on theme context.
  static Color getFlagColor(BuildContext context, CardFlag flag) =>
      CardFlagHelper.getColor(context, flag);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final isEditing = useState(false);
    final hPad = isDesktop ? AppSpacing.lg : AppSpacing.md;

    final hDivider = Divider(
      height: AppDimensions.hairline,
      thickness: AppDimensions.hairline,
      color: colors.borderHairline,
    );

    return AdaptiveModalFrame(
      isDesktop: isDesktop,
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      header: isEditing.value
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    hPad,
                    isDesktop ? AppSpacing.md : AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.smPlus,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.cardActionTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.largeBold,
                            ),
                          ),
                          AppGaps.h8,
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: AppDimensions.touchTargetMin,
                              minHeight: AppDimensions.touchTargetMin,
                            ),
                            child: IconButton.ghost(
                              icon: const Icon(
                                LucideIcons.x,
                                size: AppIconSize.sm,
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ],
                      ),
                      if (card.tags.isNotEmpty) ...[
                        AppGaps.v6,
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final t in card.tags.take(4))
                              FlankiStatusPill(
                                label: '#$t',
                                tone: FlankiPillTone.neutral,
                                padding: AppEdgeInsets.h8v4,
                                fontSize: AppTypography.sub,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                hDivider,
              ],
            ),
      child: isEditing.value
          ? CardActionEditForm(
              card: card,
              isDesktopMode: isDesktop,
              onCancel: () => isEditing.value = false,
              onSave: onEdit,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.flagSelector,
                  style: context.textStyles.xSmallSemiBold,
                ),
                AppGaps.v6,
                CardFlagSelector(
                  currentFlag: card.flag,
                  onSelectFlag: (flag) {
                    onSetFlag(flag);
                    Navigator.of(context).pop();
                  },
                ),
                AppGaps.v16,
                FlankiHairlineCard(
                  padding: AppEdgeInsets.zero,
                  clipAntiAlias: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _ActionTile(
                                icon: LucideIcons.clock,
                                label: l10n.buryCard,
                                centered: true,
                                onTap: () {
                                  onBury();
                                  Navigator.of(context).pop();
                                },
                              ),
                            ),
                            Container(
                              width: AppDimensions.hairline,
                              color: colors.borderHairline,
                            ),
                            Expanded(
                              child: _ActionTile(
                                icon: LucideIcons.pause,
                                label: l10n.suspendCard,
                                centered: true,
                                onTap: () {
                                  onSuspend();
                                  Navigator.of(context).pop();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      hDivider,
                      _ActionTile(
                        icon: LucideIcons.filePenLine,
                        label: l10n.editCardContent,
                        trailing: Icon(
                          LucideIcons.chevronRight,
                          size: AppIconSize.sm,
                          color: theme.colorScheme.mutedForeground,
                        ),
                        onTap: () => isEditing.value = true,
                      ),
                      if (onDelete != null) ...[
                        hDivider,
                        _ActionTile(
                          icon: LucideIcons.trash2,
                          label: l10n.deleteCard,
                          foregroundColor: colors.ratingAgainInk,
                          onTap: () => _confirmDelete(context),
                        ),
                      ],
                    ],
                  ),
                ),
                AppGaps.v16,
                CardFsrsStatsCard(card: card),
              ],
            ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;

    final confirmed = await m.showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AdaptiveModal.wrapMaterialTheme(
        dialogCtx,
        Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.dialogSmMaxWidth,
            ),
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: FlankiHairlineCard(
              borderRadius: AppRadius.borderXl,
              padding: AppEdgeInsets.all20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: AppDimensions.iconBadgeSize,
                        height: AppDimensions.iconBadgeSize,
                        decoration: BoxDecoration(
                          color: colors.ratingAgainSoft,
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: Icon(
                          LucideIcons.trash2,
                          size: AppIconSize.md,
                          color: colors.ratingAgainInk,
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: Text(
                          l10n.deleteCardTitle,
                          style: theme.typography.large.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppGaps.v12,
                  Text(
                    l10n.deleteCardConfirm,
                    style: theme.typography.small.copyWith(
                      color: theme.colorScheme.mutedForeground,
                      height: AppTypography.lineHeightNormal,
                    ),
                  ),
                  AppGaps.v20,
                  Row(
                    children: [
                      Expanded(
                        child: OutlineButton(
                          alignment: Alignment.center,
                          onPressed: () => Navigator.of(dialogCtx).pop(false),
                          child: Text(l10n.cancel),
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: DestructiveButton(
                          alignment: Alignment.center,
                          onPressed: () => Navigator.of(dialogCtx).pop(true),
                          child: Text(l10n.delete),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.of(context).pop();
      onDelete?.call();
    }
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final Color? foregroundColor;
  final bool centered;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.foregroundColor,
    this.centered = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = foregroundColor ?? theme.colorScheme.foreground;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.touchTargetMin,
            ),
            padding: AppEdgeInsets.h16v12,
            child: Row(
              mainAxisAlignment: centered
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(icon, size: AppIconSize.sm, color: fg),
                AppGaps.h8,
                if (centered)
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.nav.copyWith(color: fg),
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.nav.copyWith(color: fg),
                    ),
                  ),
                if (trailing != null) ...[AppGaps.h8, trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
