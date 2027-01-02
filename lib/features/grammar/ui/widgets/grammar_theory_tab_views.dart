import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';

class GrammarTabSectionHeader extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String title;

  const GrammarTabSectionHeader({
    super.key,
    this.icon,
    this.iconColor,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headingStyle = TextStyle(
      fontSize: AppTypography.base,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.foreground,
    );
    if (icon == null) {
      return Text(title, style: headingStyle);
    }
    return Row(
      children: [
        Icon(
          icon,
          size: AppIconSize.sm,
          color: iconColor ?? theme.colorScheme.mutedForeground,
        ),
        AppGaps.h8,
        Expanded(child: Text(title, style: headingStyle)),
      ],
    );
  }
}
