import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/extensions/responsive_extensions.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_desktop_header.dart';
import '../../../router/app_router.dart';
import 'anki_web_auth_sheet.dart';

/// Full-screen AnkiWeb login view styled with a Stitch hairline AppBar.
class AnkiWebAuthScreen extends StatelessWidget {
  const AnkiWebAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isDesktop = context.isDesktop;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            _handleBack(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          headers: [
            if (isDesktop)
              FlankiDesktopHeader(
                maxWidth: AppDimensions.wideContentMaxWidth,
                child: Row(
                  children: [
                    SizedBox(
                      height: AppDimensions.buttonHeightStandard,
                      child: GhostButton(
                        size: ButtonSize.small,
                        alignment: Alignment.center,
                        leading: const Icon(
                          LucideIcons.arrowLeft,
                          size: AppIconSize.md,
                        ),
                        onPressed: () => _handleBack(context),
                        child: Text(l10n.navSettings),
                      ),
                    ),
                    AppGaps.h8,
                    Text('/', style: context.textStyles.smallMuted),
                    AppGaps.h8,
                    Expanded(
                      child: Text(
                        l10n.authScreenTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySemiBold.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: colors.borderHairline,
                      width: AppDimensions.hairline,
                    ),
                  ),
                ),
                child: AppBar(
                  leading: [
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
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                  ],
                  title: Text(
                    l10n.authScreenTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.largeBold,
                  ),
                ),
              ),
          ],
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.authFormMaxWidth,
                ),
                child: const AnkiWebAuthSheet(isDesktop: true),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.decks);
    }
  }
}
