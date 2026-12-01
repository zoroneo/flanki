import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../router/app_router.dart';
import 'anki_web_auth_sheet.dart';

/// Full-screen AnkiWeb login view styled with a Stitch hairline AppBar.
class AnkiWebAuthScreen extends StatelessWidget {
  const AnkiWebAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Scaffold(
      headers: [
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
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.decks);
                    }
                  },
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
    );
  }
}
