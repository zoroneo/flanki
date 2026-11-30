import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../models/grammar_models.dart';
import 'grammar_key_beautifier.dart';

class GrammarCheatsheetModal extends HookWidget {
  final List<GrammarUnit> units;
  final String? initialUnitId;

  const GrammarCheatsheetModal({
    super.key,
    required this.units,
    this.initialUnitId,
  });

  static Future<void> show(
    BuildContext context, {
    required List<GrammarUnit> units,
    String? initialUnitId,
  }) {
    return showAdaptiveModal<void>(
      context: context,
      useRootNavigator: true,
      desktopMaxWidth: 880,
      builder: (_, _) =>
          GrammarCheatsheetModal(units: units, initialUnitId: initialUnitId),
    );
  }

  static const Map<String, String> _shortGuideLabels = {
    'irregularVerbsGuide': 'Bất quy tắc',
    'gerundsInfinitivesGuide': 'V-ing / To-V',
    'nounVerbDualListGuide': 'Danh · Động từ',
    'adjAdvDualListGuide': 'Tính · Trạng từ',
  };

  static String _shortGuideLabel(String key, String fallback) =>
      _shortGuideLabels[key] ?? fallback;

  static final RegExp _tableRegex = RegExp(
    r'(?:<b>[^<]*</b>(?:<br\s*/?>)*)?<table[^>]*>.*?</table>',
    caseSensitive: false,
    dotAll: true,
  );
  static final RegExp _trRegex = RegExp(
    r'<tr[^>]*>.*?</tr>',
    caseSensitive: false,
    dotAll: true,
  );
  static final RegExp _theadRegex = RegExp(
    r'<thead[^>]*>.*?</thead>',
    caseSensitive: false,
    dotAll: true,
  );
  static final RegExp _tagRegex = RegExp(r'<[^>]*>');

  /// Filters rows inside HTML reference tables to those matching [query], preserving headers.
  static String filterHtmlTablesByQuery(String html, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return html;

    final matches = _tableRegex.allMatches(html).toList();
    if (matches.isEmpty) {
      return html.replaceAll(_tagRegex, ' ').toLowerCase().contains(q)
          ? html
          : '';
    }

    final keptBlocks = <String>[];
    for (final m in matches) {
      final block = m.group(0)!;
      final tableStart = block.indexOf('<table');
      final heading = tableStart > 0 ? block.substring(0, tableStart) : '';
      final tableHtml = block.substring(tableStart);

      final thead = _theadRegex.firstMatch(tableHtml)?.group(0) ?? '';
      final rows = _trRegex
          .allMatches(tableHtml)
          .map((r) => r.group(0)!)
          .toList();
      if (rows.isEmpty) continue;

      final headerRow = thead.isEmpty ? rows.first : '';
      final bodyRows = thead.isEmpty
          ? rows.skip(1)
          : rows.where((r) => !thead.contains(r));
      final matchedRows = bodyRows.where((row) {
        final plain = row
            .replaceAll(_tagRegex, ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .toLowerCase();
        return plain.contains(q);
      }).toList();

      if (matchedRows.isNotEmpty) {
        final headHtml = thead.isNotEmpty ? thead : '<thead>$headerRow</thead>';
        keptBlocks.add(
          '$heading<table class="grammar-table">$headHtml<tbody>${matchedRows.join()}</tbody></table>',
        );
      }
    }
    return keptBlocks.join('<br/><br/>');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final isDesktop = MediaQuery.sizeOf(context).width >= 600;

    final activeTab = useState<int>(0);
    final searchQuery = useState<String>('');
    final guides = useMemoized(() {
      final list = <({String key, String label, String html})>[];
      for (final unit in units) {
        for (final e in unit.extraGuides.entries) {
          list.add((
            key: e.key,
            label: GrammarKeyBeautifier.format(e.key),
            html: e.value,
          ));
        }
      }
      return list;
    }, [units]);

    final selectedGuideKey = useState<String?>(
      guides.isNotEmpty ? guides.first.key : null,
    );
    final selectedUnitFilter = useState<String?>(
      initialUnitId ?? (units.isNotEmpty ? units.first.unitId : null),
    );

    return AdaptiveModalFrame(
      isDesktop: isDesktop,
      padding: AppEdgeInsets.all16,
      header: _buildHeader(
        context,
        theme,
        colors,
        l10n,
        activeTab: activeTab,
        searchQuery: searchQuery,
        hasGuides: guides.isNotEmpty,
      ),
      child: activeTab.value == 0 && guides.isNotEmpty
          ? _buildTablesTab(
              theme,
              colors,
              l10n,
              guides: guides,
              selectedGuideKey: selectedGuideKey,
              query: searchQuery.value,
            )
          : _buildFormulasTab(
              theme,
              colors,
              l10n,
              selectedUnitFilter: selectedUnitFilter,
              query: searchQuery.value,
            ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n, {
    required ValueNotifier<int> activeTab,
    required ValueNotifier<String> searchQuery,
    required bool hasGuides,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.smPlus,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.bookMarked,
                size: AppIconSize.md,
                color: theme.colorScheme.foreground,
              ),
              AppGaps.h8,
              Expanded(
                child: Text(
                  l10n.grammarCheatsheetTitle,
                  style: TextStyle(
                    fontSize: AppTypography.large,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
              IconButton.ghost(
                density: ButtonDensity.icon,
                icon: const Icon(LucideIcons.x, size: AppIconSize.md),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          AppGaps.v10,
          TextField(
            features: const [
              InputFeature.leading(
                Icon(LucideIcons.search, size: AppIconSize.sm),
              ),
            ],
            placeholder: Text(l10n.grammarCheatsheetSearchHint),
            onChanged: (v) => searchQuery.value = v,
          ),
          if (hasGuides) ...[
            AppGaps.v10,
            Container(
              padding: AppEdgeInsets.all4,
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: AppRadius.borderLg,
              ),
              child: Row(
                children: [
                  _buildSegmentTab(
                    theme,
                    l10n.grammarCheatsheetTabTables,
                    activeTab.value == 0,
                    () => activeTab.value = 0,
                  ),
                  _buildSegmentTab(
                    theme,
                    l10n.grammarCheatsheetTabFormulas,
                    activeTab.value == 1,
                    () => activeTab.value = 1,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSegmentTab(
    ThemeData theme,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: AppEdgeInsets.chip,
          decoration: BoxDecoration(
            color: isActive ? theme.colorScheme.card : AppColors.transparent,
            borderRadius: AppRadius.borderMd,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppTypography.nav,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive
                  ? theme.colorScheme.foreground
                  : theme.colorScheme.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    ThemeData theme,
    AppColorsExtension colors,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppEdgeInsets.h12v8,
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : theme.colorScheme.card,
          borderRadius: AppRadius.borderFull,
          border: Border.all(
            color: selected ? theme.colorScheme.primary : colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppTypography.nav,
            fontWeight: FontWeight.w600,
            color: selected
                ? theme.colorScheme.primaryForeground
                : theme.colorScheme.mutedForeground,
          ),
        ),
      ),
    );
  }

  Widget _buildTablesTab(
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n, {
    required List<({String key, String label, String html})> guides,
    required ValueNotifier<String?> selectedGuideKey,
    required String query,
  }) {
    final active = guides.firstWhere(
      (g) => g.key == selectedGuideKey.value,
      orElse: () => guides.first,
    );
    final filteredHtml = filterHtmlTablesByQuery(active.html, query);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: guides
                .map(
                  (g) => Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: _buildFilterChip(
                      theme,
                      colors,
                      _shortGuideLabel(g.key, g.label),
                      g.key == active.key,
                      () => selectedGuideKey.value = g.key,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        AppGaps.v12,
        Text(
          active.label,
          style: TextStyle(
            fontSize: AppTypography.small,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        AppGaps.v8,
        if (filteredHtml.isEmpty)
          _buildNoMatches(theme, l10n)
        else
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            padding: AppEdgeInsets.all12,
            decoration: BoxDecoration(
              color: theme.colorScheme.card,
              borderRadius: AppRadius.borderLg,
              border: Border.all(
                color: colors.borderHairline,
                width: AppDimensions.hairline,
              ),
            ),
            child: RichCardContent(
              content: filteredHtml,
              crossAxisAlignment: CrossAxisAlignment.start,
              textAlign: TextAlign.start,
              textStyle: TextStyle(
                fontSize: AppTypography.small,
                height: 1.45,
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFormulasTab(
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n, {
    required ValueNotifier<String?> selectedUnitFilter,
    required String query,
  }) {
    final q = query.trim().toLowerCase();
    final matched = <({String unitTitle, String label, String body})>[];

    for (final unit in units) {
      if (q.isEmpty &&
          selectedUnitFilter.value != null &&
          unit.unitId != selectedUnitFilter.value) {
        continue;
      }
      for (final f in unit.formulas.entries) {
        final label = GrammarKeyBeautifier.format(f.key);
        if (q.isEmpty ||
            '${unit.title} $label ${f.value}'.toLowerCase().contains(q)) {
          matched.add((unitTitle: unit.title, label: label, body: f.value));
        }
      }
      if (q.isNotEmpty) {
        for (final t in unit.commonTraps) {
          if ('${unit.title} ${t.trap} ${t.note}'.toLowerCase().contains(q)) {
            matched.add((
              unitTitle: unit.title,
              label: t.trap,
              body: '${t.exampleRight}<br/><i>${t.note}</i>',
            ));
          }
        }
      }
    }

    final displayItems = matched.take(30).toList();
    final selectedUnitTitle = (q.isEmpty && units.isNotEmpty)
        ? units
              .firstWhere(
                (u) => u.unitId == selectedUnitFilter.value,
                orElse: () => units.first,
              )
              .title
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (q.isEmpty && units.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: units.map((u) {
                final shortName = u.title.split(':').first.trim();
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: _buildFilterChip(
                    theme,
                    colors,
                    shortName,
                    selectedUnitFilter.value == u.unitId,
                    () => selectedUnitFilter.value = u.unitId,
                  ),
                );
              }).toList(),
            ),
          ),
          AppGaps.v12,
          if (selectedUnitTitle != null) ...[
            Text(
              selectedUnitTitle,
              style: TextStyle(
                fontSize: AppTypography.small,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.mutedForeground,
              ),
            ),
            AppGaps.v8,
          ],
        ],
        if (displayItems.isEmpty)
          _buildNoMatches(theme, l10n)
        else
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.card,
              borderRadius: AppRadius.borderLg,
              border: Border.all(
                color: colors.borderHairline,
                width: AppDimensions.hairline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < displayItems.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: colors.borderHairline,
                    ),
                  Padding(
                    padding: AppEdgeInsets.all16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (q.isNotEmpty) ...[
                          Text(
                            displayItems[i].unitTitle,
                            style: TextStyle(
                              fontSize: AppTypography.xSmall,
                              color: theme.colorScheme.mutedForeground,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          AppGaps.v4,
                        ],
                        Text(
                          displayItems[i].label,
                          style: TextStyle(
                            fontSize: AppTypography.small,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                        AppGaps.v6,
                        RichCardContent(
                          content: displayItems[i].body,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          textAlign: TextAlign.start,
                          textStyle: TextStyle(
                            fontSize: AppTypography.small,
                            height: 1.5,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildNoMatches(ThemeData theme, AppLocalizations l10n) {
    return Padding(
      padding: AppEdgeInsets.all24,
      child: Center(
        child: Text(
          l10n.grammarCheatsheetNoMatches,
          style: TextStyle(color: theme.colorScheme.mutedForeground),
        ),
      ),
    );
  }
}
