import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

enum FlankiPillTone { neutral, due, warning, info, success, brandSoft }

/// Reusable compact status pill/badge aligned with Stitch `DESIGN.md` tokens.
class FlankiStatusPill extends StatelessWidget {
  final String label;
  final FlankiPillTone tone;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry padding;
  final BorderRadiusGeometry borderRadius;
  final FontWeight fontWeight;
  final double fontSize;

  const FlankiStatusPill({
    super.key,
    required this.label,
    this.tone = FlankiPillTone.neutral,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.padding = AppEdgeInsets.h12v6,
    this.borderRadius = AppRadius.borderMd,
    this.fontWeight = FontWeight.w600,
    this.fontSize = AppTypography.xSmall,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    final (Color defaultBg, Color defaultFg) = switch (tone) {
      FlankiPillTone.neutral => (
        colors.surfaceSubtle,
        theme.colorScheme.foreground,
      ),
      FlankiPillTone.due => (colors.ratingAgainSoft, colors.ratingAgainInk),
      FlankiPillTone.warning => (colors.ratingHardSoft, colors.ratingHardInk),
      FlankiPillTone.info => (colors.ratingGoodSoft, colors.ratingGoodInk),
      FlankiPillTone.success => (colors.ratingEasySoft, colors.ratingEasyInk),
      FlankiPillTone.brandSoft => (
        colors.brandSoft,
        theme.colorScheme.mutedForeground,
      ),
    };

    final bg = backgroundColor ?? defaultBg;
    final fg = foregroundColor ?? defaultFg;

    return Container(
      padding: padding,
      decoration: BoxDecoration(color: bg, borderRadius: borderRadius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppIconSize.xsPlus, color: fg),
            AppGaps.h4,
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTypography.fontFamilySans,
                fontSize: fontSize,
                fontWeight: fontWeight,
                height: AppTypography.lineHeightTight,
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
