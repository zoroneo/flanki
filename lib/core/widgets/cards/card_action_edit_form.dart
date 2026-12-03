import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../models/card.dart';
import '../../theme/app_tokens.dart';
import '../form_focus_helper.dart';

/// Inline Stitch edit form rendered inside [CardActionSheet].
class CardActionEditForm extends HookWidget {
  final CardModel card;
  final bool isDesktopMode;
  final VoidCallback onCancel;
  final void Function(String front, String back) onSave;

  const CardActionEditForm({
    super.key,
    required this.card,
    required this.isDesktopMode,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final frontController = useTextEditingController(text: card.front);
    final backController = useTextEditingController(text: card.back);

    void handleSave() {
      onSave(frontController.text, backController.text);
      Navigator.of(context).pop();
    }

    final editFocusNodes = FormFocusHelper.useTabFocusChain(2, onSubmit: handleSave);
    final frontFocusNode = editFocusNodes[0];
    final backFocusNode = editFocusNodes[1];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.touchTargetMin,
                minHeight: AppDimensions.touchTargetMin,
              ),
              child: IconButton.ghost(
                icon: const Icon(
                  LucideIcons.chevronLeft,
                  size: AppIconSize.md,
                ),
                onPressed: onCancel,
              ),
            ),
            AppGaps.h4,
            Expanded(
              child: Text(
                l10n.editCardContent,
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
                icon: const Icon(LucideIcons.x, size: AppIconSize.sm),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
        AppGaps.v8,
        Divider(
          height: AppDimensions.hairline,
          thickness: AppDimensions.hairline,
          color: colors.borderHairline,
        ),
        AppGaps.v16,
        Text(l10n.frontSide, style: context.textStyles.xSmallSemiBold),
        AppGaps.v6,
        TextField(
          controller: frontController,
          focusNode: frontFocusNode,
          padding: AppEdgeInsets.h12v8,
          style: context.textStyles.small,
          minLines: 3,
          maxLines: 5,
        ),
        AppGaps.v16,
        Text(l10n.backSide, style: context.textStyles.xSmallSemiBold),
        AppGaps.v6,
        TextField(
          controller: backController,
          focusNode: backFocusNode,
          padding: AppEdgeInsets.h12v8,
          style: context.textStyles.small,
          minLines: 3,
          maxLines: 5,
        ),
        AppGaps.v20,
        SizedBox(
          height: AppDimensions.touchTargetMin,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: OutlineButton(
                  alignment: Alignment.center,
                  onPressed: onCancel,
                  child: Text(l10n.cancel),
                ),
              ),
              AppGaps.h12,
              Expanded(
                child: PrimaryButton(
                  alignment: Alignment.center,
                  onPressed: handleSave,
                  child: Text(l10n.saveChanges),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
