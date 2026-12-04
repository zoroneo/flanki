import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../extensions/responsive_extensions.dart';
import '../theme/app_tokens.dart';

/// Adaptive modal launcher:
/// - Bottom sheet on mobile (< 600dp)
/// - Centered dialog on desktop/tablet (>= 600dp)
abstract final class AdaptiveModal {
  const AdaptiveModal._();

  /// Synchronizes [m.Theme] and [m.Material] default text color with the active
  /// `shadcn_flutter` [Theme] inside Material routes (`showDialog`,
  /// `showModalBottomSheet`) so untinted `theme.typography.*` styles remain
  /// legible in dark mode.
  static Widget wrapMaterialTheme(BuildContext ctx, Widget child) {
    final shadcnTheme = Theme.of(ctx);
    final baseStyle = DefaultTextStyle.of(ctx).style;
    final foreground = shadcnTheme.colorScheme.foreground;
    final baseMaterial = shadcnTheme.brightness == Brightness.dark
        ? m.ThemeData.dark()
        : m.ThemeData.light();

    return m.Theme(
      data: baseMaterial.copyWith(
        textTheme: baseMaterial.textTheme.apply(
          bodyColor: foreground,
          displayColor: foreground,
        ),
      ),
      child: m.Material(
        type: m.MaterialType.transparency,
        textStyle: baseStyle.copyWith(color: foreground),
        child: child,
      ),
    );
  }

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget Function(BuildContext context, bool isDesktop) builder,
    double desktopMaxWidth = AppDimensions.modalDesktopMaxWidth,
    double desktopMaxHeightFactor = AppDimensions.modalDesktopMaxHeightFactor,
    bool isDismissible = true,
    bool useRootNavigator = false,
  }) {
    final isDesktop = !context.isMobile;

    if (!isDesktop) {
      return m.showModalBottomSheet<T>(
        context: context,
        useRootNavigator: useRootNavigator,
        backgroundColor: AppColors.transparent,
        isScrollControlled: true,
        isDismissible: isDismissible,
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height *
              AppDimensions.modalMobileMaxHeightFactor,
        ),
        builder: (ctx) => wrapMaterialTheme(ctx, builder(ctx, false)),
      );
    }

    return m.showDialog<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      barrierDismissible: isDismissible,
      builder: (ctx) => m.Dialog(
        backgroundColor: AppColors.transparent,
        insetPadding: AppEdgeInsets.all24,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: desktopMaxWidth,
            maxHeight: MediaQuery.sizeOf(ctx).height * desktopMaxHeightFactor,
          ),
          child: wrapMaterialTheme(ctx, builder(ctx, true)),
        ),
      ),
    );
  }
}

/// Adaptive container styling for sheets (mobile) and dialogs (desktop).
class AdaptiveModalFrame extends StatelessWidget {
  final Widget child;
  final Widget? header;
  final bool isDesktop;
  final EdgeInsetsGeometry? padding;
  final bool showGrabHandle;

  const AdaptiveModalFrame({
    super.key,
    required this.child,
    this.header,
    this.isDesktop = false,
    this.padding,
    this.showGrabHandle = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets;

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      duration: AppDurations.short,
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.background,
          borderRadius: isDesktop
              ? AppRadius.borderXl
              : const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.lg),
                ),
          border: isDesktop
              ? Border.all(
                  color: context.colors.borderHairline,
                  width: AppDimensions.hairline,
                )
              : Border(
                  top: BorderSide(
                    color: context.colors.borderHairline,
                    width: AppDimensions.hairline,
                  ),
                  left: BorderSide(
                    color: context.colors.borderHairline,
                    width: AppDimensions.hairline,
                  ),
                  right: BorderSide(
                    color: context.colors.borderHairline,
                    width: AppDimensions.hairline,
                  ),
                ),
        ),
        child: ClipRRect(
          borderRadius: isDesktop
              ? AppRadius.borderXl
              : const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.lg),
                ),
          child: SafeArea(
            top: false,
            bottom: !isDesktop,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isDesktop && showGrabHandle)
                  Center(
                    child: Container(
                      width: AppDimensions.modalGrabHandleWidth,
                      height: AppDimensions.modalGrabHandleHeight,
                      margin: const EdgeInsets.only(
                        top: AppSpacing.sm,
                        bottom: AppSpacing.smPlus,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.mutedForeground.withValues(
                          alpha: 0.25,
                        ),
                        borderRadius: AppRadius.borderXs,
                      ),
                    ),
                  ),
                ?header,
                Flexible(
                  child: SingleChildScrollView(padding: padding, child: child),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
