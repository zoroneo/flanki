import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/rich_card_content.dart';

class ExplanationHighlightBox extends StatelessWidget {
  final String title;
  final String content;

  const ExplanationHighlightBox({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.smPlus),
      padding: AppEdgeInsets.all12,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppTypography.nav,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.mutedForeground,
            ),
          ),
          AppGaps.v4,
          RichCardContent(
            content: content,
            crossAxisAlignment: CrossAxisAlignment.start,
            textAlign: TextAlign.start,
            textStyle: TextStyle(
              fontSize: AppTypography.small,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: theme.colorScheme.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class ExplanationSection extends StatelessWidget {
  final String title;
  final String content;
  final m.Color? accentColor;

  const ExplanationSection({
    super.key,
    required this.title,
    required this.content,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.smPlus),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppTypography.nav,
              fontWeight: FontWeight.w600,
              color: accentColor ?? theme.colorScheme.mutedForeground,
            ),
          ),
          AppGaps.v4,
          RichCardContent(
            content: content,
            crossAxisAlignment: CrossAxisAlignment.start,
            textAlign: TextAlign.start,
            textStyle: TextStyle(
              fontSize: AppTypography.small,
              height: 1.45,
              color: theme.colorScheme.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class DistractorItemCard extends StatelessWidget {
  final String rawKey;
  final String explanation;

  const DistractorItemCard({
    super.key,
    required this.rawKey,
    required this.explanation,
  });

  (String badgeText, String? detailText) _parseDistractorKey(
    String rawKey,
    AppLocalizations l10n,
  ) {
    final match = RegExp(
      r'^(?:option\s*)?([A-D])(?:\s*[:(]\s*(.*?)[)]?)?$',
      caseSensitive: false,
    ).firstMatch(rawKey.trim());
    if (match != null) {
      final letter = match.group(1)!.toUpperCase();
      final detail = match.group(2)?.trim();
      return (
        l10n.grammarOptionBadge(letter),
        detail != null && detail.isNotEmpty ? detail : null,
      );
    }
    return (rawKey, null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = context.colors;
    final (badgeText, detailText) = _parseDistractorKey(rawKey, l10n);

    return Padding(
      padding: AppEdgeInsets.all12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.x,
                size: AppIconSize.xsPlus,
                color: colors.error,
              ),
              AppGaps.h6,
              Text(
                badgeText,
                style: TextStyle(
                  fontSize: AppTypography.navPlus,
                  fontWeight: FontWeight.w700,
                  color: colors.error,
                ),
              ),
              if (detailText != null) ...[
                AppGaps.h8,
                Expanded(
                  child: Text(
                    detailText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppTypography.nav,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ),
              ],
            ],
          ),
          AppGaps.v4,
          RichCardContent(
            content: explanation,
            crossAxisAlignment: CrossAxisAlignment.start,
            textAlign: TextAlign.start,
            textStyle: TextStyle(
              fontSize: AppTypography.small,
              height: 1.45,
              color: theme.colorScheme.foreground.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
