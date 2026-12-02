import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_icon_badge.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import 'deck_footer_actions.dart';

class DeckCard extends StatelessWidget {
  final String deckId;
  final String title;
  final String description;
  final int dueCount;
  final int newCount;
  final int totalCount;
  final bool isPrimaryCta;
  final bool isDesktop;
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
    this.isDesktop = false,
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

    if (isDesktop) {
      return _buildDesktopCard(context, theme, parentPath, leafName);
    }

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

  Widget _buildDesktopCard(
    BuildContext context,
    ThemeData theme,
    String? parentPath,
    String leafName,
  ) {
    final colors = context.colors;
    final l10n = context.l10n;
    final subtitle = description.isNotEmpty
        ? '$description · ${l10n.cardsCount(totalCount)}'
        : l10n.cardsCount(totalCount);
    final footerMeta = newCount > 0
        ? l10n.newCardsCount(newCount)
        : l10n.cardsCount(totalCount);
    final hasDue = dueCount > 0;

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all20,
      onTap: onStudy,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                          style: context.textStyles.captionMuted,
                        ),
                      ),
                    Text(
                      leafName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodySemiBold.copyWith(
                        height: AppTypography.lineHeightTight,
                      ),
                    ),
                    AppGaps.v4,
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.nav.copyWith(
                        fontWeight: FontWeight.w400,
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              AppGaps.h12,
              FlankiStatusPill(
                label: l10n.badgeDue(dueCount),
                tone: hasDue ? FlankiPillTone.info : FlankiPillTone.neutral,
                padding: AppEdgeInsets.h8v2,
                fontSize: AppTypography.xSmall,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Divider(height: AppDimensions.hairline),
              AppGaps.v12,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      footerMeta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.xSmallMedium.copyWith(
                        color: theme.colorScheme.mutedForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  AppGaps.h8,
                  Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding: AppEdgeInsets.h12v8,
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      borderRadius: AppRadius.borderMd,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          hasDue ? l10n.studyNow : l10n.reviewDeckAction,
                          maxLines: 1,
                          softWrap: false,
                          style: context.textStyles.nav.copyWith(
                            color: hasDue
                                ? theme.colorScheme.foreground
                                : theme.colorScheme.mutedForeground,
                          ),
                        ),
                        AppGaps.h4,
                        Icon(
                          hasDue
                              ? LucideIcons.arrowRight
                              : LucideIcons.chevronRight,
                          size: AppIconSize.sm,
                          color: hasDue
                              ? theme.colorScheme.foreground
                              : theme.colorScheme.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
