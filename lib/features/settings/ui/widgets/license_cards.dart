import 'package:flutter/services.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

class PackageLicense {
  final String package;
  final String text;

  const PackageLicense({required this.package, required this.text});
}

class LicenseCodeBlock extends StatelessWidget {
  final String licenseText;
  final VoidCallback onCopy;

  const LicenseCodeBlock({
    super.key,
    required this.licenseText,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: AppEdgeInsets.all12,
      decoration: BoxDecoration(
        color: theme.colorScheme.muted.withValues(alpha: 0.45),
        borderRadius: AppRadius.borderSm,
        border: Border.all(
          color: theme.colorScheme.border.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton.ghost(
                icon: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.copy, size: AppIconSize.xs),
                    AppGaps.h4,
                  ],
                ),
                onPressed: onCopy,
              ),
            ],
          ),
          AppGaps.v4,
          SelectableText(
            licenseText,
            style: context.textStyles.codeSmall.copyWith(
              height: 1.45,
              color: theme.colorScheme.foreground.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

class FlankiLicenseCard extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggle;
  final String licenseText;

  const FlankiLicenseCard({
    super.key,
    required this.isExpanded,
    required this.onToggle,
    required this.licenseText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            AppConfig.appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.bodySemiBold,
                          ),
                        ),
                        AppGaps.h8,
                        FlankiStatusPill(
                          label: 'v${AppConfig.version}',
                          tone: FlankiPillTone.neutral,
                          borderRadius: AppRadius.borderSm,
                          padding: AppEdgeInsets.h8v4,
                          fontSize: AppTypography.sub,
                        ),
                      ],
                    ),
                    AppGaps.v4,
                    Text(
                      'Copyright © 2026 ZoroNeo. MIT License.',
                      style: context.textStyles.xSmallMuted,
                    ),
                  ],
                ),
              ),
              IconButton.ghost(
                icon: Icon(
                  isExpanded
                      ? LucideIcons.chevronDown
                      : LucideIcons.chevronRight,
                  size: AppIconSize.md,
                  color: theme.colorScheme.mutedForeground,
                ),
                onPressed: onToggle,
              ),
            ],
          ),
          if (isExpanded) ...[
            AppGaps.v12,
            Divider(
              height: AppDimensions.hairline,
              thickness: AppDimensions.hairline,
              color: colors.borderHairline,
            ),
            AppGaps.v12,
            LicenseCodeBlock(
              licenseText: licenseText,
              onCopy: () {
                Clipboard.setData(ClipboardData(text: licenseText));
                showToast(
                  context: context,
                  builder: (ctx, overlay) => FlankiHairlineCard(
                    padding: AppEdgeInsets.h16v12,
                    child: Basic(
                      title: Text(l10n.licenseCopied),
                      trailing: IconButton.ghost(
                        icon: const Icon(LucideIcons.x, size: AppIconSize.xs),
                        onPressed: () => overlay.close(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class PackageLicenseCard extends StatelessWidget {
  final PackageLicense item;
  final bool isExpanded;
  final VoidCallback onToggle;

  const PackageLicenseCard({
    super.key,
    required this.item,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return FlankiHairlineCard(
      key: AppWidgetKeys.licensePkg(item.package),
      padding: AppEdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: AppEdgeInsets.h16v12,
              child: Row(
                children: [
                  Icon(
                    LucideIcons.package,
                    size: AppIconSize.sm,
                    color: theme.colorScheme.mutedForeground,
                  ),
                  AppGaps.h12,
                  Expanded(
                    child: Text(
                      item.package,
                      style: context.textStyles.small.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? LucideIcons.chevronDown
                        : LucideIcons.chevronRight,
                    size: AppIconSize.sm,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.none,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: LicenseCodeBlock(
                licenseText: item.text,
                onCopy: () {
                  Clipboard.setData(ClipboardData(text: item.text));
                  showToast(
                    context: context,
                    builder: (ctx, overlay) => FlankiHairlineCard(
                      padding: AppEdgeInsets.h16v12,
                      child: Basic(
                        title: Text(l10n.licenseCopied),
                        trailing: IconButton.ghost(
                          icon: const Icon(LucideIcons.x, size: AppIconSize.xs),
                          onPressed: () => overlay.close(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
