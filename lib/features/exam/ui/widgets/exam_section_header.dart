import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';

/// Flat metadata header showing exam paper · section title and tabular progress.
class ExamSectionHeader extends StatelessWidget {
  final String? paperTitle;
  final String sectionTitle;
  final int currentIndex;
  final int totalQuestions;

  const ExamSectionHeader({
    super.key,
    this.paperTitle,
    required this.sectionTitle,
    required this.currentIndex,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasPaper = paperTitle != null && paperTitle!.isNotEmpty;
    final hasSection = sectionTitle.isNotEmpty;
    final metaLine = [
      if (hasPaper) paperTitle!,
      if (hasSection) sectionTitle,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (metaLine.isNotEmpty) ...[
          Text(
            metaLine,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.xSmallMuted.copyWith(
              fontWeight: FontWeight.w500,
              height: AppTypography.lineHeightNormal,
            ),
          ),
          AppGaps.v4,
        ],
        Text(
          l10n.questionProgress(currentIndex + 1, totalQuestions),
          style: context.textStyles.code.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
