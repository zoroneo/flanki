import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/extensions/responsive_extensions.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_desktop_header.dart';
import '../../../core/widgets/flanki_hairline_card.dart';
import '../../../router/app_router.dart';

/// Displays Flanki's privacy policy using unified Stitch hairline cards.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final sections = [
      (
        icon: LucideIcons.hardDrive,
        title: l10n.privacySection1Title,
        content: l10n.privacySection1Content,
      ),
      (
        icon: LucideIcons.ban,
        title: l10n.privacySection2Title,
        content: l10n.privacySection2Content,
      ),
      (
        icon: LucideIcons.cloud,
        title: l10n.privacySection3Title,
        content: l10n.privacySection3Content,
      ),
      (
        icon: LucideIcons.refreshCw,
        title: l10n.privacySection4Title,
        content: l10n.privacySection4Content,
      ),
      (
        icon: LucideIcons.bell,
        title: l10n.privacySection5Title,
        content: l10n.privacySection5Content,
      ),
      (
        icon: LucideIcons.trash2,
        title: l10n.privacySection6Title,
        content: l10n.privacySection6Content,
      ),
      (
        icon: LucideIcons.globe,
        title: l10n.privacySection7Title,
        content: l10n.privacySection7Content,
      ),
    ];

    final hairline = Divider(
      height: AppDimensions.hairline,
      thickness: AppDimensions.hairline,
      color: colors.borderHairline,
    );

    final isDesktop = context.isDesktop;
    final cardPadding = isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16;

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
                        l10n.privacyPolicy,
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
                          LucideIcons.arrowLeft,
                          size: AppIconSize.md,
                        ),
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                  ],
                  title: Text(
                    l10n.privacyPolicy,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.largeBold,
                  ),
                ),
              ),
          ],
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.contentMaxWidth,
              ),
              child: ListView(
                padding: isDesktop
                    ? const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.xxl,
                      )
                    : AppEdgeInsets.all16,
                children: [
                  FlankiHairlineCard(
                    padding: cardPadding,
                    child: Row(
                      children: [
                        Container(
                          width: AppDimensions.iconBadgeSize,
                          height: AppDimensions.iconBadgeSize,
                          decoration: BoxDecoration(
                            color: colors.surfaceSubtle,
                            borderRadius: AppRadius.borderMd,
                          ),
                          child: Icon(
                            LucideIcons.shieldCheck,
                            size: AppIconSize.md,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                        AppGaps.h12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.privacyPolicy,
                                style: context.textStyles.bodySemiBold,
                              ),
                              AppGaps.v2,
                              Text(
                                l10n.privacyPolicyTagline,
                                style: context.textStyles.xSmallMuted,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppGaps.v16,
                  FlankiHairlineCard(
                    padding: AppEdgeInsets.zero,
                    clipAntiAlias: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < sections.length; i++) ...[
                          Padding(
                            padding: cardPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      sections[i].icon,
                                      size: AppIconSize.sm,
                                      color: theme.colorScheme.mutedForeground,
                                    ),
                                    AppGaps.h8,
                                    Expanded(
                                      child: Text(
                                        sections[i].title,
                                        style: context.textStyles.smallSemiBold,
                                      ),
                                    ),
                                  ],
                                ),
                                AppGaps.v8,
                                Text(
                                  sections[i].content,
                                  style: context.textStyles.small.copyWith(
                                    color: theme.colorScheme.mutedForeground,
                                    height: AppTypography.lineHeightBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i < sections.length - 1) hairline,
                        ],
                      ],
                    ),
                  ),
                  AppGaps.v32,
                ],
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
      context.go(AppRoutes.settings);
    }
  }
}
