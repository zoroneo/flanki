import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/config/settings_notifier.dart';
import 'package:flanki/core/theme/app_tokens.dart';
import 'package:flanki/core/widgets/flanki_status_pill.dart';

class SidebarBrandHeader extends ConsumerWidget {
  final AppLocalizations l10n;

  const SidebarBrandHeader({super.key, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fsrsEnabled = ref.watch(
      studySettingsProvider.select((s) => s.fsrsEnabled),
    );

    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Center(
                    child: Text(
                      'F',
                      style: theme.typography.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primaryForeground,
                      ),
                    ),
                  ),
                ),
                AppGaps.h8,
                Text(
                  'Flanki',
                  style: theme.typography.base.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            FlankiStatusPill(
              label: fsrsEnabled ? 'FSRS v5' : 'SM-2',
              tone: FlankiPillTone.brandSoft,
              padding: AppEdgeInsets.h8v2,
              fontSize: AppTypography.caption,
            ),
          ],
        ),
      ),
    );
  }
}
