import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/config/app_config.dart';
import 'package:flanki/core/models/custom_study_mode.dart';
import 'package:flanki/core/theme/app_tokens.dart';
import 'package:flanki/core/widgets/adaptive_modal.dart';
import 'package:flanki/core/widgets/flanki_segmented_control.dart';
import 'package:flanki/core/widgets/form_focus_helper.dart';

/// Adaptive modal for configuring an ad-hoc custom study (cram) session.
class CustomStudyModal extends HookWidget {
  final void Function(String name, String tag, int limit, CustomStudyMode mode)
  onStartCram;
  final bool isDesktop;

  const CustomStudyModal({
    super.key,
    required this.onStartCram,
    this.isDesktop = false,
  });

  static Future<void> show(
    BuildContext context, {
    required void Function(
      String name,
      String tag,
      int limit,
      CustomStudyMode mode,
    )
    onStartCram,
  }) {
    return AdaptiveModal.show(
      context: context,
      useRootNavigator: true,
      desktopMaxWidth: 500,
      builder: (ctx, isDesktop) =>
          CustomStudyModal(onStartCram: onStartCram, isDesktop: isDesktop),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final mode = useState<CustomStudyMode>(CustomStudyMode.byTag);
    final tagController = useTextEditingController();
    final limit = useState<int>(20);
    final hPad = isDesktop ? AppSpacing.lg : AppSpacing.md;

    void handleStartCram() {
      final tagName = switch (mode.value) {
        CustomStudyMode.byTag => tagController.text.trim(),
        CustomStudyMode.flagged => CustomStudyMode.tagFlagged,
        CustomStudyMode.reviewAhead => CustomStudyMode.tagReviewAhead,
      };
      final displayName = switch (mode.value) {
        CustomStudyMode.byTag => tagName,
        CustomStudyMode.flagged => l10n.flaggedCards,
        CustomStudyMode.reviewAhead => l10n.reviewAhead,
      };
      onStartCram(displayName, tagName, limit.value, mode.value);
      Navigator.of(context).pop();
    }

    final cramFocusNodes = FormFocusHelper.useTabFocusChain(1, onSubmit: handleStartCram);
    final tagFocusNode = cramFocusNodes[0];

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
                        l10n.cramModeTitle,
                        style: context.textStyles.largeBold,
                      ),
                      AppGaps.v2,
                      Text(
                        l10n.cramModeDesc,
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
          Text(l10n.filterMode, style: context.textStyles.xSmallSemiBold),
          AppGaps.v8,
          FlankiSegmentedControl<CustomStudyMode>(
            currentValue: mode.value,
            options: [
              (value: CustomStudyMode.byTag, label: l10n.byTag),
              (value: CustomStudyMode.flagged, label: l10n.flaggedCards),
              (value: CustomStudyMode.reviewAhead, label: l10n.reviewAhead),
            ],
            onChanged: (selected) => mode.value = selected,
          ),
          AppGaps.v16,
          if (mode.value == CustomStudyMode.byTag) ...[
            Text(
              l10n.cramTagInputLabel,
              style: context.textStyles.xSmallSemiBold,
            ),
            AppGaps.v6,
            TextField(
              controller: tagController,
              focusNode: tagFocusNode,
              padding: AppEdgeInsets.textField,
              style: context.textStyles.small,
              placeholder: Text(
                l10n.addTagPlaceholder,
                style: context.textStyles.smallMuted,
              ),
              onSubmitted: (_) => handleStartCram(),
            ),
            AppGaps.v16,
          ],
          Text(l10n.cardLimit, style: context.textStyles.xSmallSemiBold),
          AppGaps.v8,
          FlankiSegmentedControl<int>(
            currentValue: limit.value,
            options: [
              for (final count in AppConfig.cramLimitOptions)
                (value: count, label: l10n.cardsCountUnit(count)),
            ],
            onChanged: (selected) => limit.value = selected,
          ),
          AppGaps.v20,
          SizedBox(
            height: AppDimensions.touchTargetMin,
            child: PrimaryButton(
              onPressed: handleStartCram,
              alignment: Alignment.center,
              leading: const Icon(LucideIcons.play, size: AppIconSize.sm),
              child: Text(l10n.startCram),
            ),
          ),
        ],
      ),
    );
  }
}
