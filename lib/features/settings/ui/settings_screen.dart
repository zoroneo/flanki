import 'package:responsive_builder/responsive_builder.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_desktop_header.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import 'widgets/about_info_card.dart';
import 'widgets/account_sync_card.dart';
import 'widgets/app_preferences_card.dart';
import 'widgets/settings_section.dart';
import 'widgets/spaced_repetition_card.dart';
import 'widgets/study_reminders_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isMobile = sizingInfo.deviceScreenType == DeviceScreenType.mobile;
        final theme = Theme.of(context);
        final colors = context.colors;
        final horizontalPadding = isMobile
            ? AppSpacing.pageMobile
            : AppSpacing.pageDesktop;

        // 1. Đồng bộ & Sao lưu
        final syncSection = SettingsSection(
          title: l10n.accountAndSync,
          children: const [AccountSyncCard()],
        );

        // 2. Thuật toán FSRS & Lịch học
        final fsrsSection = SettingsSection(
          title: l10n.spacedRepetitionAlgorithm,
          children: const [SpacedRepetitionCard()],
        );

        // 3. Thống kê & Nhắc nhở
        final statsAndRemindersSection = SettingsSection(
          title: l10n.settingsDailyReminder,
          children: [
            StudyRemindersCard(showStatsEntry: isMobile),
            if (!isMobile) ...const [AppGaps.v16, AboutInfoCard()],
          ],
        );

        // 4. Giao diện & Hệ thống
        final preferencesAndAboutSection = SettingsSection(
          title: l10n.appPreferences,
          children: [
            const AppPreferencesCard(),
            if (isMobile) ...const [AppGaps.v16, AboutInfoCard()],
          ],
        );

        return Scaffold(
          headers: [
            if (!isMobile)
              FlankiDesktopHeader(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.navSettings,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.h4.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.36,
                        ),
                      ),
                    ),
                    AppGaps.h8,
                    FlankiStatusPill(
                      label: 'v${AppConfig.version}',
                      tone: FlankiPillTone.neutral,
                      foregroundColor: theme.colorScheme.mutedForeground,
                      borderRadius: AppRadius.borderMd,
                      padding: AppEdgeInsets.h8v4,
                      fontSize: AppTypography.xSmall,
                    ),
                  ],
                ),
              )
            else
              Container(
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
                  title: Text(
                    l10n.navSettings,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.largeBold.copyWith(
                      letterSpacing: -0.36,
                    ),
                  ),
                  trailing: [
                    FlankiStatusPill(
                      label: 'v${AppConfig.version}',
                      tone: FlankiPillTone.neutral,
                      foregroundColor: theme.colorScheme.mutedForeground,
                      padding: AppEdgeInsets.countBadge,
                    ),
                  ],
                ),
              ),
          ],
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.wideContentMaxWidth - 160,
              ),
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: isMobile ? AppSpacing.md : AppSpacing.xl,
                ),
                children: [
                  if (isMobile) ...[
                    syncSection,
                    AppGaps.v20,
                    fsrsSection,
                    AppGaps.v20,
                    statsAndRemindersSection,
                    AppGaps.v20,
                    preferencesAndAboutSection,
                  ] else ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              syncSection,
                              AppGaps.v24,
                              preferencesAndAboutSection,
                            ],
                          ),
                        ),
                        AppGaps.h24,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              fsrsSection,
                              AppGaps.v24,
                              statsAndRemindersSection,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(
                    height: isMobile
                        ? AppDimensions.bottomNavClearance
                        : AppSpacing.xxxl,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
