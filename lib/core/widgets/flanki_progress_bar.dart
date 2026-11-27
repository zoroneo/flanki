import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Reusable slim horizontal progress bar (`6px` pill track) matching Stitch specs.
class FlankiProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? trackColor;
  final Color? fillColor;
  final String? semanticLabel;

  const FlankiProgressBar({
    super.key,
    required this.value,
    this.height = AppSpacing.s6,
    this.trackColor,
    this.fillColor,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final clamped = value.clamp(0.0, 1.0);

    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: ClipRRect(
        borderRadius: AppRadius.borderFull,
        child: Container(
          width: double.infinity,
          height: height,
          color: trackColor ?? colors.surfaceSubtle,
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: AppDurations.normal,
            curve: Curves.easeOutCubic,
            widthFactor: clamped,
            heightFactor: 1.0,
            child: Container(
              decoration: BoxDecoration(
                color: fillColor ?? theme.colorScheme.primary,
                borderRadius: AppRadius.borderFull,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
