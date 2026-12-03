import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';

/// Displays partitioned matrix of 21 FSRS parameters comparing baseline vs optimized.
class FsrsParameterMatrixView extends StatelessWidget {
  /// Labels for the 21 FSRS v5 parameters.
  static const List<String> _parameterNames = [
    'w[0] - S_again',
    'w[1] - S_hard',
    'w[2] - S_good',
    'w[3] - S_easy',
    'w[4] - D_init',
    'w[5] - D_slope',
    'w[6] - D_delta',
    'w[7] - D_reversion',
    'w[8] - S_recall_base',
    'w[9] - S_recall_pow',
    'w[10] - S_recall_exp',
    'w[11] - S_forget_base',
    'w[12] - S_forget_diff',
    'w[13] - S_forget_stab',
    'w[14] - S_forget_ret',
    'w[15] - Hard_penalty',
    'w[16] - Easy_bonus',
    'w[17] - Short_mult',
    'w[18] - Short_offset',
    'w[19] - Short_stab_pow',
    'w[20] - Memory_decay',
  ];

  final List<double> baseline;
  final List<double> candidate;

  const FsrsParameterMatrixView({
    super.key,
    required this.baseline,
    required this.candidate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGroup(
          theme,
          colors,
          title: l10n.fsrsGroupInitialStability,
          startIndex: 0,
          endIndex: 4,
        ),
        AppGaps.v12,
        _buildGroup(
          theme,
          colors,
          title: l10n.fsrsGroupDifficulty,
          startIndex: 4,
          endIndex: 8,
        ),
        AppGaps.v12,
        _buildGroup(
          theme,
          colors,
          title: l10n.fsrsGroupRecall,
          startIndex: 8,
          endIndex: 11,
        ),
        AppGaps.v12,
        _buildGroup(
          theme,
          colors,
          title: l10n.fsrsGroupForget,
          startIndex: 11,
          endIndex: 15,
        ),
        AppGaps.v12,
        _buildGroup(
          theme,
          colors,
          title: l10n.fsrsGroupDecay,
          startIndex: 15,
          endIndex: 21,
        ),
      ],
    );
  }

  Widget _buildGroup(
    ThemeData theme,
    AppColorsExtension colors, {
    required String title,
    required int startIndex,
    required int endIndex,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            title,
            style: TextStyle(
              fontSize: AppTypography.xSmall,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.mutedForeground,
            ),
          ),
        ),
        Container(
          padding: AppEdgeInsets.h12v8,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadius.borderLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = startIndex; i < endIndex; i++) ...[
                _buildParamRow(theme, i),
                if (i < endIndex - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.borderHairline,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildParamRow(ThemeData theme, int index) {
    final oldVal = baseline[index];
    final newVal = candidate[index];
    final diff = newVal - oldVal;
    final isModified = diff.abs() > 1e-4;

    return Padding(
      padding: AppEdgeInsets.v6,
      child: Row(
        children: [
          Expanded(
            child: Text(
              _parameterNames[index],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppTypography.xSmall,
                fontFamily: 'monospace',
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
          AppGaps.h8,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                oldVal.toStringAsFixed(4),
                style: TextStyle(
                  fontSize: AppTypography.xSmall,
                  fontFamily: 'monospace',
                  color: theme.colorScheme.mutedForeground,
                  decoration: isModified ? TextDecoration.lineThrough : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (isModified) ...[
                AppGaps.h4,
                Icon(
                  LucideIcons.arrowRight,
                  size: AppIconSize.xs,
                  color: theme.colorScheme.mutedForeground,
                ),
                AppGaps.h4,
                Text(
                  newVal.toStringAsFixed(4),
                  style: TextStyle(
                    fontSize: AppTypography.xSmall,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: diff > 0
                        ? theme.colorScheme.primary
                        : theme.colorScheme.destructive,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
