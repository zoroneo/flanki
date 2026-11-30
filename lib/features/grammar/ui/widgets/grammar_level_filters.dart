import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../models/grammar_models.dart';

class GrammarLevelFilters extends StatelessWidget {
  final ValueNotifier<GrammarLevel?> selectedLevel;
  final bool isMobile;
  final double horizontalPadding;
  final int? totalCount;
  final Map<GrammarLevel, int> levelCounts;

  const GrammarLevelFilters({
    super.key,
    required this.selectedLevel,
    required this.isMobile,
    this.horizontalPadding = AppSpacing.pageMobile,
    this.totalCount,
    this.levelCounts = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allCount = totalCount ?? GrammarConstants.defaultUnitCountFallback;

    final chips = [
      FlankiFilterChip(
        label: l10n.filterAll,
        count: allCount,
        isSelected: selectedLevel.value == null,
        onTap: () => selectedLevel.value = null,
      ),
      ...GrammarLevel.values.map((lvl) {
        return FlankiFilterChip(
          label: lvl.getLocalizedName(l10n),
          count: levelCounts[lvl],
          isSelected: selectedLevel.value == lvl,
          onTap: () => selectedLevel.value = lvl,
        );
      }),
    ];

    if (isMobile) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Row(
          children: [
            for (int i = 0; i < chips.length; i++) ...[
              if (i > 0) AppGaps.h8,
              chips[i],
            ],
          ],
        ),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: chips,
    );
  }
}
