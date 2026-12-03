import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/theme/app_tokens.dart';
import 'package:flanki/core/widgets/adaptive_modal.dart';
import 'package:flanki/core/widgets/form_focus_helper.dart';

/// Adaptive modal for creating a deck: bottom sheet on mobile, dialog on desktop.
class CreateDeckModal extends HookWidget {
  final void Function(String name, String description) onCreateDeck;
  final List<String> existingDeckNames;
  final bool isDesktop;

  const CreateDeckModal({
    super.key,
    required this.onCreateDeck,
    this.existingDeckNames = const [],
    this.isDesktop = false,
  });

  static Future<void> show(
    BuildContext context, {
    required void Function(String name, String description) onCreateDeck,
    List<String> existingDeckNames = const [],
  }) {
    return AdaptiveModal.show(
      context: context,
      useRootNavigator: true,
      desktopMaxWidth: 460,
      builder: (ctx, isDesktop) => CreateDeckModal(
        onCreateDeck: onCreateDeck,
        existingDeckNames: existingDeckNames,
        isDesktop: isDesktop,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final nameController = useTextEditingController();
    final descController = useTextEditingController();
    final errorMessage = useState<String?>(null);
    final hPad = isDesktop ? AppSpacing.lg : AppSpacing.md;

    void handleCreate() {
      final name = nameController.text.trim();
      final desc = descController.text.trim();

      if (name.isEmpty) {
        errorMessage.value = l10n.deckNameRequired;
        return;
      }

      final isDuplicate = existingDeckNames.any(
        (existing) => existing.toLowerCase() == name.toLowerCase(),
      );
      if (isDuplicate) {
        errorMessage.value = l10n.deckAlreadyExists;
        return;
      }

      errorMessage.value = null;
      Navigator.of(context).pop();
      onCreateDeck(name, desc);
    }

    final focusNodes = FormFocusHelper.useTabFocusChain(2, onSubmit: handleCreate);
    final nameFocusNode = focusNodes[0];
    final descFocusNode = focusNodes[1];

    return AdaptiveModalFrame(
      isDesktop: isDesktop,
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      header: Column(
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
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.createDeckTitle,
                        style: context.textStyles.largeBold,
                      ),
                      AppGaps.v2,
                      Text(
                        l10n.createDeckDesc,
                        style: context.textStyles.xSmallMuted,
                      ),
                    ],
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
          ),
          Divider(
            height: AppDimensions.hairline,
            thickness: AppDimensions.hairline,
            color: colors.borderHairline,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.deckNameLabel, style: context.textStyles.xSmallSemiBold),
          AppGaps.v6,
          TextField(
            controller: nameController,
            focusNode: nameFocusNode,
            textInputAction: TextInputAction.next,
            onEditingComplete: () => descFocusNode.requestFocus(),
            padding: AppEdgeInsets.textField,
            style: context.textStyles.small,
            placeholder: Text(
              l10n.deckNamePlaceholder,
              style: context.textStyles.smallMuted,
            ),
            features: [
              InputFeature.leading(
                Icon(
                  LucideIcons.folder,
                  size: AppIconSize.sm,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
            onChanged: (_) {
              if (errorMessage.value != null) {
                errorMessage.value = null;
              }
            },
            onSubmitted: (_) => descFocusNode.requestFocus(),
          ),
          AppGaps.v4,
          Text(l10n.deckHierarchyTip, style: context.textStyles.subMuted),
          if (errorMessage.value != null) ...[
            AppGaps.v8,
            Row(
              children: [
                Icon(
                  LucideIcons.circleAlert,
                  size: AppIconSize.sm,
                  color: colors.error,
                ),
                AppGaps.h8,
                Expanded(
                  child: Text(
                    errorMessage.value!,
                    style: context.textStyles.xSmall.copyWith(
                      color: colors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          AppGaps.v16,
          Text(l10n.deckDescLabel, style: context.textStyles.xSmallSemiBold),
          AppGaps.v6,
          TextField(
            controller: descController,
            focusNode: descFocusNode,
            padding: AppEdgeInsets.h12v8,
            style: context.textStyles.small,
            placeholder: Text(
              l10n.deckDescPlaceholder,
              style: context.textStyles.smallMuted,
            ),
            minLines: 2,
            maxLines: 3,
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
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                AppGaps.h12,
                Expanded(
                  child: PrimaryButton(
                    alignment: Alignment.center,
                    onPressed: handleCreate,
                    leading: const Icon(LucideIcons.plus, size: AppIconSize.sm),
                    child: Text(l10n.createDeckTitle),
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
