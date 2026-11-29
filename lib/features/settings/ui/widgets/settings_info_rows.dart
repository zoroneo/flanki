import 'package:animated_emoji/animated_emoji.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_animated_emoji.dart';
import '../../providers/update_notifier.dart';
import '../../data/desktop_update_service.dart';

class LanguageOptionButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const LanguageOptionButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.short,
        alignment: Alignment.center,
        constraints: const BoxConstraints(minHeight: 38.0),
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s10,
          horizontal: AppSpacing.s6,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.muted.withValues(alpha: 0.4),
          borderRadius: AppRadius.borderSm,
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.border,
            width: AppDimensions.hairline,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          overflow: TextOverflow.visible,
          style:
              (isSelected
                      ? context.textStyles.xSmallSemiBold
                      : context.textStyles.xSmall)
                  .copyWith(
                    height: 1.2,
                    leadingDistribution: TextLeadingDistribution.even,
                    color: isSelected
                        ? theme.colorScheme.primaryForeground
                        : theme.colorScheme.foreground,
                  ),
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppEdgeInsets.h16v12,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.small.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          AppGaps.h12,
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.nav.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VersionInfoRow extends StatelessWidget {
  final String label;
  final String version;
  final UpdateState updateState;
  final VoidCallback onCheckUpdate;
  final VoidCallback onShowDialog;

  const VersionInfoRow({
    super.key,
    required this.label,
    required this.version,
    required this.updateState,
    required this.onCheckUpdate,
    required this.onShowDialog,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isSupported = DesktopUpdateService.isSupported;

    return Padding(
      padding: AppEdgeInsets.h16v12,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.small.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          AppGaps.h8,
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const FlankiAnimatedEmoji(
                emoji: AnimatedEmojis.rocket,
                size: AppIconSize.sm,
                interactive: true,
              ),
              AppGaps.h6,
              Text(
                version,
                style: context.textStyles.nav.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.mutedForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (isSupported) ...[
                AppGaps.h8,
                _buildUpdateStatusWidget(theme, l10n),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateStatusWidget(ThemeData theme, dynamic l10n) {
    return switch (updateState.status) {
      UpdateStatus.checking => Text(
        l10n.checkingForUpdates,
        style: theme.typography.xSmall.copyWith(
          color: theme.colorScheme.mutedForeground,
        ),
      ),
      UpdateStatus.available => GestureDetector(
        onTap: onShowDialog,
        child: Container(
          padding: AppEdgeInsets.h8v4,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: AppRadius.borderSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.circleArrowUp, size: AppIconSize.xs),
              AppGaps.h4,
              Text(
                l10n.newVersionBadge(
                  updateState.updateInfo?.latestVersion ?? '',
                ),
                style: theme.typography.xSmall.copyWith(
                  color: theme.colorScheme.primaryForeground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
      UpdateStatus.downloading => () {
        final pct = (updateState.downloadProgress * 100).toInt().clamp(0, 100);
        return GestureDetector(
          onTap: onShowDialog,
          child: Container(
            padding: AppEdgeInsets.h8v4,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: AppRadius.borderSm,
              border: Border.all(color: theme.colorScheme.primary),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: AppDimensions.legendColorDotSize,
                  height: AppDimensions.legendColorDotSize,
                  child: CircularProgressIndicator(
                    strokeWidth: AppDimensions.spinnerStrokeThin,
                    value: updateState.downloadProgress > 0
                        ? updateState.downloadProgress
                        : null,
                  ),
                ),
                AppGaps.h4,
                Text(
                  '$pct%',
                  style: theme.typography.xSmall.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }(),
      UpdateStatus.readyToInstall => GestureDetector(
        onTap: onShowDialog,
        child: Container(
          padding: AppEdgeInsets.h8v4,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: AppRadius.borderSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.circleCheck, size: AppIconSize.xs),
              AppGaps.h4,
              Text(
                l10n.restartAndInstall,
                style: theme.typography.xSmall.copyWith(
                  color: theme.colorScheme.primaryForeground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
      UpdateStatus.upToDate => GestureDetector(
        onTap: onCheckUpdate,
        child: Text(
          l10n.latestVersionStatus,
          style: theme.typography.xSmall.copyWith(
            color: theme.colorScheme.mutedForeground,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
      _ => GestureDetector(
        onTap: onCheckUpdate,
        child: Text(
          l10n.checkForUpdates,
          style: theme.typography.xSmall.copyWith(
            color: theme.colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    };
  }
}

class ClickableInfoRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const ClickableInfoRow({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: AppEdgeInsets.h16v12,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.small.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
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
}
