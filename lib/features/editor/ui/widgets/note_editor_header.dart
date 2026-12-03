import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_desktop_header.dart';

/// Top bar (desktop workspace or mobile AppBar) for [NoteEditorScreen].
class NoteEditorAppBar extends StatelessWidget {
  final bool isDesktop;
  final VoidCallback onSave;
  final VoidCallback onSaveAndNext;

  const NoteEditorAppBar({
    super.key,
    required this.isDesktop,
    required this.onSave,
    required this.onSaveAndNext,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    if (isDesktop) {
      return FlankiDesktopHeader(
        maxWidth: 1120.0,
        child: Row(
          children: [
            Semantics(
              button: true,
              label: l10n.editorCloseTooltip,
              child: SizedBox(
                width: AppDimensions.buttonHeightStandard,
                height: AppDimensions.buttonHeightStandard,
                child: IconButton.ghost(
                  size: ButtonSize.small,
                  icon: const Icon(LucideIcons.x, size: AppIconSize.md),
                  onPressed: () {
                    if (context.canPop()) context.pop();
                  },
                ),
              ),
            ),
            AppGaps.h8,
            Expanded(
              child: Text(
                l10n.addCardTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.largeBold.copyWith(
                  fontSize: AppTypography.large,
                  letterSpacing: -0.34,
                ),
              ),
            ),
            AppGaps.h12,
            SizedBox(
              height: AppDimensions.buttonHeightStandard,
              child: OutlineButton(
                size: ButtonSize.small,
                alignment: Alignment.center,
                onPressed: onSaveAndNext,
                child: Text(
                  l10n.editorSaveAndAddAnother,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
            AppGaps.h8,
            SizedBox(
              height: AppDimensions.buttonHeightStandard,
              child: PrimaryButton(
                size: ButtonSize.small,
                alignment: Alignment.center,
                onPressed: onSave,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.saveCard, maxLines: 1, softWrap: false),
                    AppGaps.h8,
                    Text(
                      AppKeyboardShortcuts.saveNote,
                      style: context.textStyles.codeSmall.copyWith(
                        fontSize: 11,
                        color: theme.colorScheme.primaryForeground.withValues(
                          alpha: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(
          bottom: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: AppBar(
        leading: [
          Semantics(
            button: true,
            label: l10n.editorCloseTooltip,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.touchTargetMin,
                minHeight: AppDimensions.touchTargetMin,
              ),
              child: Center(
                child: IconButton.ghost(
                  icon: const Icon(LucideIcons.x),
                  onPressed: () {
                    if (context.canPop()) context.pop();
                  },
                ),
              ),
            ),
          ),
        ],
        title: Text(
          l10n.addCardTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.largeBold.copyWith(
            fontSize: AppTypography.large - 1,
            letterSpacing: -0.34,
          ),
        ),
        trailing: [
          PrimaryButton(
            size: ButtonSize.small,
            alignment: Alignment.center,
            onPressed: onSave,
            child: Text(l10n.saveCard, maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );
  }
}
