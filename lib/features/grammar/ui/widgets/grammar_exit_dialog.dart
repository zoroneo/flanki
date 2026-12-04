import 'package:material_ui/material_ui.dart' as m;
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';

class GrammarExitDialog extends StatelessWidget {
  const GrammarExitDialog({super.key});

  static Future<void> show(BuildContext context) {
    return m.showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) =>
          AdaptiveModal.wrapMaterialTheme(ctx, const GrammarExitDialog()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;

    return Center(
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.dialogMaxWidth,
        ),
        margin: AppEdgeInsets.all24,
        child: FlankiHairlineCard(
          borderRadius: AppRadius.borderXl,
          padding: AppEdgeInsets.all24,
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
                      LucideIcons.triangleAlert,
                      size: AppIconSize.md,
                      color: colors.ratingAgainInk,
                    ),
                  ),
                  AppGaps.h12,
                  Expanded(
                    child: Text(
                      l10n.grammarExitDialogTitle,
                      style: theme.typography.large.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              AppGaps.v12,
              Text(
                l10n.grammarExitDialogContent,
                style: theme.typography.small.copyWith(
                  color: theme.colorScheme.mutedForeground,
                  height: AppTypography.lineHeightNormal,
                ),
              ),
              AppGaps.v24,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlineButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.grammarContinueStudying),
                  ),
                  AppGaps.h8,
                  DestructiveButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.pop();
                    },
                    child: Text(l10n.grammarExitConfirm),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
