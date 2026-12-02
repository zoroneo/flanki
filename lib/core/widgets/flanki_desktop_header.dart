import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Shared 56px hairline-bordered desktop workspace top bar.
class FlankiDesktopHeader extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry padding;

  const FlankiDesktopHeader({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    final content = Padding(padding: padding, child: child);

    return Container(
      height: AppDimensions.desktopHeaderHeight,
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(
          bottom: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: maxWidth != null
          ? Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth!),
                child: content,
              ),
            )
          : content,
    );
  }
}
