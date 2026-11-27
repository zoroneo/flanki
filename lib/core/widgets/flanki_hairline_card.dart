import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Standardized Stitch hairline card (`1px` border, `12px` radius, subtle light shadow).
class FlankiHairlineCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final BorderRadiusGeometry borderRadius;
  final bool clipAntiAlias;
  final VoidCallback? onTap;

  const FlankiHairlineCard({
    super.key,
    required this.child,
    this.padding = AppEdgeInsets.all16,
    this.backgroundColor,
    this.borderRadius = AppRadius.borderLg,
    this.clipAntiAlias = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget card = Container(
      clipBehavior: clipAntiAlias ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.card,
        borderRadius: borderRadius,
        border: Border.all(
          color: theme.colorScheme.border,
          width: AppDimensions.hairline,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.lightInkPrimary.withValues(alpha: 0.05),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: padding == EdgeInsets.zero
          ? child
          : Padding(padding: padding, child: child),
    );

    if (onTap != null) {
      card = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: card,
        ),
      );
    }

    return card;
  }
}
