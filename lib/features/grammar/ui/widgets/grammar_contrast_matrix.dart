import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../models/grammar_models.dart';
import 'grammar_example_audio_button.dart';

class ContrastAspect {
  final String title;
  final String subtitle;
  final String nature;
  final String example;
  final String? exampleAudioUrl;
  final String meaning;
  final Color color;
  final IconData icon;

  const ContrastAspect({
    required this.title,
    required this.subtitle,
    required this.nature,
    required this.example,
    this.exampleAudioUrl,
    required this.meaning,
    required this.color,
    required this.icon,
  });
}

/// Adaptive side-by-side comparison matrix contrasting grammatical concepts.
/// Supports multiple switchable pairs via a horizontal pill selector.
class GrammarContrastMatrix extends HookWidget {
  final String unitId;
  final GrammarContrastData? contrastData;
  final bool isMobile;

  const GrammarContrastMatrix({
    super.key,
    this.unitId = 'unit-01-present-simple-vs-continuous',
    this.contrastData,
    this.isMobile = true,
  });

  static bool hasContrastData(String unitId, [GrammarContrastData? data]) {
    return data != null || unitId == 'test_structured_concept';
  }

  List<({String label, ContrastAspect left, ContrastAspect right})>
  _resolvePairs(AppColorsExtension colors, AppLocalizations l10n) {
    if (contrastData != null) {
      return contrastData!.resolvedPairs
          .map(
            (p) => (
              label: p.label.isNotEmpty
                  ? p.label
                  : '${p.left.title} vs ${p.right.title}',
              left: ContrastAspect(
                title: p.left.title,
                subtitle: p.left.subtitle,
                nature: p.left.nature,
                example: p.left.example,
                exampleAudioUrl: p.left.exampleAudioUrl,
                meaning: p.left.meaning,
                color: colors.success,
                icon: LucideIcons.circleCheck,
              ),
              right: ContrastAspect(
                title: p.right.title,
                subtitle: p.right.subtitle,
                nature: p.right.nature,
                example: p.right.example,
                exampleAudioUrl: p.right.exampleAudioUrl,
                meaning: p.right.meaning,
                color: colors.info,
                icon: LucideIcons.arrowLeftRight,
              ),
            ),
          )
          .toList(growable: false);
    }

    if (unitId == 'test_structured_concept') {
      return [
        (
          label: '',
          left: ContrastAspect(
            title: l10n.grammarPresentSimple,
            subtitle: 'Fact / Permanent',
            nature: l10n.grammarPresentSimpleNature,
            example: "'I live in Hanoi'",
            meaning: l10n.grammarPresentSimpleMeaning,
            color: colors.success,
            icon: LucideIcons.shieldCheck,
          ),
          right: ContrastAspect(
            title: l10n.grammarPresentContinuous,
            subtitle: 'Temporary / Trend',
            nature: l10n.grammarPresentContinuousNature,
            example: "'I am living in Hanoi'",
            meaning: l10n.grammarPresentContinuousMeaning,
            color: colors.info,
            icon: LucideIcons.activity,
          ),
        ),
      ];
    }

    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final isDark = theme.brightness == Brightness.dark;

    final selectedIndex = useState<int>(0);
    useEffect(() {
      selectedIndex.value = 0;
      return null;
    }, [unitId, contrastData]);

    final pairs = _resolvePairs(colors, l10n);
    if (pairs.isEmpty) {
      return const SizedBox.shrink();
    }

    final safeIndex = selectedIndex.value.clamp(0, pairs.length - 1);
    final current = pairs[safeIndex];
    final hPad = isMobile ? AppSpacing.md : 0.0;
    final horizontalInsets = EdgeInsets.symmetric(horizontal: hPad);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: horizontalInsets,
          child: Text(
            l10n.grammarQuickContrastTitle,
            style: TextStyle(
              fontSize: isMobile ? AppTypography.base : AppTypography.large,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.foreground,
            ),
          ),
        ),
        if (pairs.length > 1) ...[
          AppGaps.v10,
          _PairSelectorBar(
            labels: pairs.map((p) => p.label).toList(growable: false),
            selectedIndex: safeIndex,
            horizontalPadding: hPad,
            onSelect: (idx) => selectedIndex.value = idx,
          ),
        ],
        AppGaps.v12,
        if (isMobile) ...[
          Padding(
            padding: horizontalInsets,
            child: _buildWell(
              aspect: current.left,
              theme: theme,
              colors: colors,
            ),
          ),
          AppGaps.v10,
          Padding(
            padding: horizontalInsets,
            child: _buildWell(
              aspect: current.right,
              theme: theme,
              colors: colors,
            ),
          ),
        ] else
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.card,
              borderRadius: AppRadius.borderLg,
              border: Border.all(
                color: isDark
                    ? theme.colorScheme.border
                    : colors.borderHairline,
                width: AppDimensions.hairline,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildDesktopCell(
                      aspect: current.left,
                      theme: theme,
                      colors: colors,
                    ),
                  ),
                  Container(
                    width: AppDimensions.hairline,
                    color: colors.borderHairline,
                  ),
                  Expanded(
                    child: _buildDesktopCell(
                      aspect: current.right,
                      theme: theme,
                      colors: colors,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWell({
    required ContrastAspect aspect,
    required ThemeData theme,
    required AppColorsExtension colors,
  }) {
    return Container(
      padding: AppEdgeInsets.all16,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: _buildAspectContent(aspect: aspect, theme: theme, colors: colors),
    );
  }

  Widget _buildDesktopCell({
    required ContrastAspect aspect,
    required ThemeData theme,
    required AppColorsExtension colors,
  }) {
    return Padding(
      padding: AppEdgeInsets.all20,
      child: _buildAspectContent(aspect: aspect, theme: theme, colors: colors),
    );
  }

  Widget _buildAspectContent({
    required ContrastAspect aspect,
    required ThemeData theme,
    required AppColorsExtension colors,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                aspect.title,
                style: TextStyle(
                  fontSize: AppTypography.medium,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.foreground,
                ),
              ),
            ),
            if (aspect.subtitle.isNotEmpty) ...[
              AppGaps.h8,
              Text(
                aspect.subtitle,
                style: TextStyle(
                  fontSize: AppTypography.xSmall,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ],
        ),
        AppGaps.v8,
        _buildRichOrPlainText(
          aspect.nature,
          TextStyle(
            fontSize: AppTypography.small,
            height: AppTypography.lineHeightBody,
            color: theme.colorScheme.foreground,
          ),
        ),
        AppGaps.v10,
        Container(
          padding: const EdgeInsets.only(left: AppSpacing.smPlus),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: colors.borderHairline, width: 2.0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildRichOrPlainText(
                      aspect.example,
                      TextStyle(
                        fontSize: AppTypography.navPlus,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.foreground,
                      ),
                    ),
                  ),
                  if (aspect.exampleAudioUrl != null &&
                      aspect.exampleAudioUrl!.isNotEmpty) ...[
                    AppGaps.h4,
                    GrammarExampleAudioButton(
                      audioUrl: aspect.exampleAudioUrl!,
                    ),
                  ],
                ],
              ),
              if (aspect.meaning.isNotEmpty) ...[
                AppGaps.v2,
                _buildRichOrPlainText(
                  aspect.meaning,
                  TextStyle(
                    fontSize: AppTypography.nav,
                    height: AppTypography.lineHeightNormal,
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

  Widget _buildRichOrPlainText(String content, TextStyle style) {
    if (content.contains('<')) {
      return RichCardContent(
        content: content,
        textStyle: style,
        textAlign: TextAlign.start,
        crossAxisAlignment: CrossAxisAlignment.start,
      );
    }
    return Text(content, style: style);
  }
}

class _PairSelectorBar extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final double horizontalPadding;
  final ValueChanged<int> onSelect;

  const _PairSelectorBar({
    required this.labels,
    required this.selectedIndex,
    required this.horizontalPadding,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.filterChipHeight,
                  ),
                  padding: AppEdgeInsets.h12v6,
                  decoration: BoxDecoration(
                    color: i == selectedIndex
                        ? theme.colorScheme.primary
                        : colors.surfaceSubtle,
                    borderRadius: AppRadius.borderFull,
                    border: i == selectedIndex
                        ? null
                        : Border.all(
                            color: colors.borderHairline,
                            width: AppDimensions.hairline,
                          ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        labels[i],
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: AppTypography.nav,
                          fontWeight: FontWeight.w600,
                          color: i == selectedIndex
                              ? theme.colorScheme.primaryForeground
                              : theme.colorScheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (i < labels.length - 1) AppGaps.h8,
          ],
        ],
      ),
    );
  }
}
