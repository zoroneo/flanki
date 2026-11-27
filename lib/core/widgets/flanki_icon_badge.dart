import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Reusable 40x40 rounded icon container used in list/catalog cards.
class FlankiIconBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;

  const FlankiIconBadge({
    super.key,
    required this.icon,
    this.size = AppDimensions.iconBadgeSize,
    this.iconSize = AppIconSize.md,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceSubtle,
        borderRadius: AppRadius.borderMd,
      ),
      child: Center(
        child: Icon(
          icon,
          size: iconSize,
          color: iconColor ?? theme.colorScheme.foreground,
        ),
      ),
    );
  }
}
