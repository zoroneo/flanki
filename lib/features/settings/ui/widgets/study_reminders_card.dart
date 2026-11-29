import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/services/desktop_window_service.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';
import '../../../../router/app_router.dart';
import '../../providers/settings_notifier.dart';

class StudyRemindersCard extends ConsumerWidget {
  final bool showStatsEntry;

  const StudyRemindersCard({super.key, this.showStatsEntry = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final reminderEnabled = ref.watch(
      studySettingsProvider.select((s) => s.reminderEnabled),
    );
    final studySettingsNotifier = ref.read(studySettingsProvider.notifier);

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showStatsEntry) ...[
            _buildStatsEntryRow(context, theme, l10n),
            const Divider(height: AppDimensions.hairline),
          ],
          Padding(
            padding: AppEdgeInsets.all16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDailyReminderToggle(
                  context,
                  l10n,
                  reminderEnabled,
                  studySettingsNotifier,
                ),
                if (reminderEnabled) ...[
                  AppGaps.v16,
                  Consumer(
                    builder: (context, ref, _) {
                      final (hour, min) = ref.watch(
                        studySettingsProvider.select(
                          (s) => (s.reminderHour, s.reminderMinute),
                        ),
                      );
                      return _buildReminderTimes(
                        context,
                        l10n,
                        hour,
                        min,
                        studySettingsNotifier,
                      );
                    },
                  ),
                  AppGaps.v16,
                  const Divider(height: AppDimensions.hairline),
                  AppGaps.v12,
                  Consumer(
                    builder: (context, ref, _) {
                      final streakSaverEnabled = ref.watch(
                        studySettingsProvider.select(
                          (s) => s.streakSaverEnabled,
                        ),
                      );
                      return _buildStreakSaverToggle(
                        context,
                        l10n,
                        streakSaverEnabled,
                        studySettingsNotifier,
                      );
                    },
                  ),
                  if (DesktopWindowService.isDesktop) ...[
                    AppGaps.v16,
                    const Divider(height: AppDimensions.hairline),
                    AppGaps.v12,
                    Consumer(
                      builder: (context, ref, _) {
                        final minimizeToTray = ref.watch(
                          studySettingsProvider.select(
                            (s) => s.minimizeToTrayOnClose,
                          ),
                        );
                        return _buildMinimizeToTrayToggle(
                          context,
                          l10n,
                          minimizeToTray,
                          studySettingsNotifier,
                        );
                      },
                    ),
                    AppGaps.v16,
                    const Divider(height: AppDimensions.hairline),
                    AppGaps.v12,
                    Consumer(
                      builder: (context, ref, _) {
                        final launchAtStartup = ref.watch(
                          studySettingsProvider.select(
                            (s) => s.launchAtStartup,
                          ),
                        );
                        return _buildLaunchAtStartupToggle(
                          context,
                          l10n,
                          launchAtStartup,
                          studySettingsNotifier,
                        );
                      },
                    ),
                    AppGaps.v16,
                    const Divider(height: AppDimensions.hairline),
                    AppGaps.v12,
                    StatefulBuilder(
                      builder: (context, setState) {
                        final globalHotkey =
                            DesktopWindowService.instance.globalHotkeyEnabled;
                        return _buildGlobalHotkeyToggle(
                          context,
                          globalHotkey,
                          (val) async {
                            await studySettingsNotifier.toggleGlobalHotkey(val);
                            setState(() {});
                          },
                        );
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsEntryRow(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(AppRoutes.stats),
        child: Padding(
          padding: AppEdgeInsets.h16v12,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.navStats,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.smallSemiBold,
                ),
              ),
              AppGaps.h8,
              Icon(
                LucideIcons.chevronRight,
                size: AppIconSize.smPlus,
                color: theme.colorScheme.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyReminderToggle(
    BuildContext context,
    AppLocalizations l10n,
    bool reminderEnabled,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsDailyReminder,
                style: context.textStyles.smallSemiBold,
              ),
              AppGaps.v2,
              Text(
                l10n.settingsDailyReminderSubtitle,
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ),
        ),
        AppGaps.h12,
        Switch(
          value: reminderEnabled,
          onChanged: studySettingsNotifier.toggleReminder,
        ),
      ],
    );
  }

  Widget _buildReminderTimes(
    BuildContext context,
    AppLocalizations l10n,
    int selectedHour,
    int selectedMin,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    final activeHour = const [19, 20, 21, 22].contains(selectedHour)
        ? selectedHour
        : 20;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsReminderTime,
          style: context.textStyles.smallSemiBold,
        ),
        AppGaps.v8,
        FlankiSegmentedControl<int>(
          currentValue: activeHour,
          useBrandFillForSelected: true,
          options: const [
            (value: 19, label: '19:00'),
            (value: 20, label: '20:00'),
            (value: 21, label: '21:00'),
            (value: 22, label: '22:00'),
          ],
          onChanged: (hour) => studySettingsNotifier.setReminderTime(hour, 0),
        ),
      ],
    );
  }

  Widget _buildStreakSaverToggle(
    BuildContext context,
    AppLocalizations l10n,
    bool streakSaverEnabled,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.settingsStreakSaver,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.smallSemiBold,
                    ),
                  ),
                  AppGaps.h6,
                  Text('(22:30)', style: context.textStyles.xSmallMuted),
                ],
              ),
              AppGaps.v2,
              Text(
                l10n.settingsStreakSaverSubtitle,
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ),
        ),
        AppGaps.h12,
        Switch(
          value: streakSaverEnabled,
          onChanged: studySettingsNotifier.toggleStreakSaver,
        ),
      ],
    );
  }

  Widget _buildMinimizeToTrayToggle(
    BuildContext context,
    AppLocalizations l10n,
    bool minimizeToTray,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsMinimizeToTray,
                style: context.textStyles.smallSemiBold,
              ),
              AppGaps.v2,
              Text(
                l10n.settingsMinimizeToTraySubtitle,
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ),
        ),
        AppGaps.h12,
        Switch(
          value: minimizeToTray,
          onChanged: studySettingsNotifier.toggleMinimizeToTray,
        ),
      ],
    );
  }

  Widget _buildLaunchAtStartupToggle(
    BuildContext context,
    AppLocalizations l10n,
    bool launchAtStartup,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsLaunchAtStartup,
                style: context.textStyles.smallSemiBold,
              ),
              AppGaps.v2,
              Text(
                l10n.settingsLaunchAtStartupSubtitle,
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ),
        ),
        AppGaps.h12,
        Switch(
          value: launchAtStartup,
          onChanged: studySettingsNotifier.toggleLaunchAtStartup,
        ),
      ],
    );
  }

  Widget _buildGlobalHotkeyToggle(
    BuildContext context,
    bool globalHotkeyEnabled,
    ValueChanged<bool> onChanged,
  ) {
    final shortcutText = Platform.isMacOS
        ? 'Cmd + Opt + Space'
        : 'Ctrl + Alt + Space';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Phím tắt toàn cục ($shortcutText)',
                style: context.textStyles.smallSemiBold,
              ),
              AppGaps.v2,
              Text(
                'Bấm tổ hợp phím ở bất kỳ đâu để mở nhanh thẻ ôn tập.',
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ),
        ),
        AppGaps.h12,
        Switch(value: globalHotkeyEnabled, onChanged: onChanged),
      ],
    );
  }
}
