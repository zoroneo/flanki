import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_icon_badge.dart';
import 'deck_footer_actions.dart';

class DeckCard extends StatelessWidget {
  final String deckId;
  final String title;
  final String description;
  final int dueCount;
  final int newCount;
  final int totalCount;
  final bool isPrimaryCta;
  final VoidCallback onStudy;

  const DeckCard({
    super.key,
    required this.deckId,
    required this.title,
    required this.description,
    required this.dueCount,
    required this.newCount,
    required this.totalCount,
    this.isPrimaryCta = true,
    required this.onStudy,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Parse Hierarchical deck title (Parent::Child)
    final parts = title.split(AppConfig.deckHierarchyDelimiter);
    final hasHierarchy = parts.length > 1;
    final parentPath = hasHierarchy
        ? parts
              .sublist(0, parts.length - 1)
              .join(AppConfig.deckHierarchyBreadcrumbSeparator)
        : null;
    final leafName = parts.last;
    final isCram =
        deckId.startsWith(IdHelper.prefixCram) ||
        title.startsWith('⚡') ||
        title.toLowerCase().contains(IdHelper.prefixCram);

    return FlankiHairlineCard(
      onTap: onStudy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, theme, isCram, parentPath, leafName),
          AppGaps.v16,
          DeckFooterActions(
            dueCount: dueCount,
            newCount: newCount,
            totalCount: totalCount,
            isPrimaryCta: isPrimaryCta,
            onStudy: onStudy,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    bool isCram,
    String? parentPath,
    String leafName,
  ) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlankiIconBadge(
          icon: isCram ? LucideIcons.zap : LucideIcons.folder,
          backgroundColor: isCram ? colors.cramAmberBg : colors.surfaceSubtle,
          iconColor: isCram ? colors.cramAmber : theme.colorScheme.foreground,
        ),
        AppGaps.h12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (parentPath != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                  child: Text(
                    parentPath,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.xSmallMedium.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ),
              Text(
                leafName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodySemiBold.copyWith(
                  height: AppTypography.lineHeightTight,
                ),
              ),
              if (description.isNotEmpty) ...[
                AppGaps.v4,
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.nav.copyWith(
                    fontWeight: FontWeight.w400,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
