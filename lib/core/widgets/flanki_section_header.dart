import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Reusable section title row with optional trailing action (e.g., Sort, View All).
class FlankiSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const FlankiSectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.base.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (trailing != null) ...[AppGaps.h8, trailing!],
      ],
    );
  }
}
