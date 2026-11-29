import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/localization/locale_notifier.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_notifier.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';

class AppPreferencesCard extends ConsumerWidget {
  const AppPreferencesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final currentLocale = ref.watch(localeNotifierProvider);
    final localeNotifier = ref.read(localeNotifierProvider.notifier);
    final themeMode = ref.watch(themeNotifierProvider);
    final themeNotifier = ref.read(themeNotifierProvider.notifier);

    final localeKey = currentLocale?.languageCode ?? 'system';

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppEdgeInsets.all16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRowHeader(
                  context,
                  theme,
                  LucideIcons.languages,
                  l10n.language,
                  l10n.languageSubtitle,
                ),
                AppGaps.v12,
                FlankiSegmentedControl<String>(
                  currentValue: localeKey,
                  useBrandFillForSelected: true,
                  options: [
                    (value: 'vi', label: l10n.languageVietnamese),
                    (value: 'en', label: l10n.languageEnglish),
                    (value: 'system', label: l10n.languageSystem),
                  ],
                  onChanged: (val) {
                    if (val == 'vi') {
                      localeNotifier.setLocale(const Locale('vi'));
                    } else if (val == 'en') {
                      localeNotifier.setLocale(const Locale('en'));
                    } else {
                      localeNotifier.setLocale(null);
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: AppDimensions.hairline),
          Padding(
            padding: AppEdgeInsets.all16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRowHeader(
                  context,
                  theme,
                  LucideIcons.sunMoon,
                  l10n.appearance,
                  l10n.appearanceSubtitle,
                ),
                AppGaps.v12,
                FlankiSegmentedControl<ThemeMode>(
                  currentValue: themeMode,
                  useBrandFillForSelected: true,
                  options: [
                    (value: ThemeMode.light, label: l10n.themeLight),
                    (value: ThemeMode.dark, label: l10n.themeDark),
                    (value: ThemeMode.system, label: l10n.themeSystem),
                  ],
                  onChanged: themeNotifier.setThemeMode,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowHeader(
    BuildContext context,
    ThemeData theme,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.textStyles.smallSemiBold),
        AppGaps.v2,
        Text(subtitle, style: context.textStyles.xSmallMuted),
      ],
    );
  }
}
