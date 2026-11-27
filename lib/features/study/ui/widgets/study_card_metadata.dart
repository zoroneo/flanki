import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';

class StudyCardSideHeader extends StatelessWidget {
  final String sideLabel;
  final String? deckTitle;

  const StudyCardSideHeader({
    super.key,
    required this.sideLabel,
    this.deckTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          sideLabel,
          style: context.textStyles.xSmallMedium.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        if (deckTitle != null && deckTitle!.isNotEmpty) ...[
          AppGaps.h8,
          Flexible(
            child: Text(
              deckTitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.textStyles.xSmall.copyWith(
                color: theme.colorScheme.mutedForeground,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class StudyCardHintStrip extends StatelessWidget {
  final String hint;

  const StudyCardHintStrip({super.key, required this.hint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          LucideIcons.lightbulb,
          size: AppIconSize.sm,
          color: theme.colorScheme.mutedForeground,
        ),
        AppGaps.h6,
        Flexible(
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: context.textStyles.nav.copyWith(
              fontWeight: FontWeight.w400,
              color: theme.colorScheme.mutedForeground,
            ),
          ),
        ),
      ],
    );
  }
}

class StudyCardFsrsFooter extends StatelessWidget {
  final CardModel card;

  const StudyCardFsrsFooter({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lastStudied = card.lastStudied;
    final String lastStudiedText;
    if (lastStudied == null) {
      lastStudiedText = l10n.studyLastStudiedNever;
    } else {
      final daysAgo = DateTime.now().difference(lastStudied).inDays;
      lastStudiedText = daysAgo <= 0
          ? l10n.studyLastStudiedToday
          : l10n.studyLastStudiedDaysAgo(daysAgo);
    }

    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.smPlus),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.border,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.smPlus,
        runSpacing: AppSpacing.xs,
        children: [
          _MetricInline(
            label: l10n.studyStabilityShort,
            value: '${card.stability.toStringAsFixed(1)}d',
          ),
          _MetricInline(
            label: l10n.studyDifficultyShort,
            value: '${card.difficulty.toStringAsFixed(1)}/10',
          ),
          Text(
            lastStudiedText,
            style: context.textStyles.xSmall.copyWith(
              color: theme.colorScheme.mutedForeground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricInline extends StatelessWidget {
  final String label;
  final String value;

  const _MetricInline({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: context.textStyles.xSmall.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        Text(
          value,
          style: context.textStyles.monoMetric.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.foreground,
          ),
        ),
      ],
    );
  }
}
