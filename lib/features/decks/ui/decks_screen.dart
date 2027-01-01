import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/settings_notifier.dart';
import '../../../core/models/deck.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_section_header.dart';
import '../../../core/widgets/flanki_sort_button.dart';
import '../providers/deck_notifier.dart';
import '../../stats/providers/stats_notifier.dart';
import '../../sync/providers/sync_state_notifier.dart';
import '../../sync/ui/sync_flow_coordinator.dart';
import 'widgets/create_deck_modal.dart';
import 'widgets/custom_study_modal.dart';
import 'widgets/deck_app_bar.dart';
import 'widgets/deck_desktop_header.dart';
import 'widgets/deck_empty_state.dart';
import 'widgets/deck_import_helper.dart';
import 'widgets/deck_slivers.dart';
import 'widgets/deck_speed_dial.dart';
import 'widgets/deck_stats_bar.dart';
import 'widgets/deck_toolbar.dart';
import 'widgets/toeic_study_hub_banner.dart';
import 'widgets/vocab_library_modal.dart';

class DecksScreen extends HookConsumerWidget {
  const DecksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decks = ref.watch(sortedDeckListProvider);
    final sortOption = ref.watch(deckSortOptionProvider);
    final deckNotifier = ref.read(deckListProvider.notifier);
    final l10n = context.l10n;

    final searchQuery = useState('');
    final isSyncing = useState(false);
    final isDialOpen = useState(false);

    useEffect(() {
      Future.microtask(() {
        if (!context.mounted) return;
        deckNotifier.refresh();
        ref.read(statsNotifierProvider.notifier).refresh();
        ref.read(
          syncStateNotifierProvider,
        ); // Activates SyncStateNotifier & Realtime listener
        SyncFlowCoordinator.runAutoSync(context: context, ref: ref, l10n: l10n);
      });
      return null;
    }, const []);

    final (groupedEntries, standaloneDecks, filteredDecksCount) = useMemoized(
      () {
        final filtered = decks.where((d) {
          if (searchQuery.value.isEmpty) return true;
          return d.title.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ) ||
              d.description.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              );
        }).toList();

        // Filter unique decks by title to avoid duplicates in UI
        final Map<String, DeckModel> uniqueTitleDecks = {};
        for (final d in filtered) {
          final key = d.title.trim().toLowerCase();
          if (!uniqueTitleDecks.containsKey(key) ||
              (d.totalCount > (uniqueTitleDecks[key]?.totalCount ?? 0))) {
            uniqueTitleDecks[key] = d;
          }
        }
        final deduplicated = uniqueTitleDecks.values.toList();

        // Group hierarchical decks (e.g. "Parent::Child")
        final Map<String, List<DeckModel>> grouped = {};
        final List<DeckModel> standalone = [];

        for (final deck in deduplicated) {
          if (deck.title.contains(AppConfig.deckHierarchyDelimiter)) {
            final parts = deck.title.split(AppConfig.deckHierarchyDelimiter);
            final parentName = parts
                .sublist(0, parts.length - 1)
                .join(AppConfig.deckHierarchyBreadcrumbSeparator);
            grouped.putIfAbsent(parentName, () => []).add(deck);
          } else {
            standalone.add(deck);
          }
        }

        for (final parent in grouped.keys) {
          standalone.removeWhere((d) => d.title == parent);
        }

        return (
          grouped.entries.toList(growable: false),
          standalone,
          filtered.length,
        );
      },
      [decks, searchQuery.value],
    );

    Future<void> handleSyncTap() async {
      await SyncFlowCoordinator.runSyncFlow(
        context: context,
        ref: ref,
        l10n: l10n,
        isSyncing: isSyncing,
      );
    }

    Future<void> handleApkgImport() async {
      await DeckImportHelper.executeApkgImport(
        context: context,
        ref: ref,
        deckNotifier: deckNotifier,
        l10n: l10n,
      );
    }

    void openCramModal() => _showCramModal(context, deckNotifier, l10n);
    void openVocabLibrary() => VocabLibraryModal.show(context);
    void openCreateDeckModal() =>
        _showCreateDeckModal(context, decks, deckNotifier, l10n);

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isMobile = sizingInfo.deviceScreenType == DeviceScreenType.mobile;
        final isDesktop =
            sizingInfo.deviceScreenType == DeviceScreenType.desktop;
        final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
        final isKeyboardOpen = keyboardBottom > 0;

        return Scaffold(
          resizeToAvoidBottomInset: false,
          headers: [
            if (isDesktop)
              DeckDesktopHeader(
                deckCount: decks.length,
                searchQuery: searchQuery,
                onAddDeck: openCreateDeckModal,
                onImportApkg: handleApkgImport,
                onOpenVocabLibrary: openVocabLibrary,
                onCustomStudy: openCramModal,
                l10n: l10n,
              )
            else
              DeckAppBar(
                isSyncing: isSyncing,
                onSync: handleSyncTap,
                l10n: l10n,
              ),
          ],
          child: Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.deckGridMaxWidth,
                  ),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: isDesktop
                            ? AppEdgeInsets.all24
                            : AppEdgeInsets.all16,
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Consumer(
                                builder: (context, ref, _) {
                                  final streakDays = ref.watch(
                                    statsNotifierProvider.select(
                                      (s) => s.streakDays,
                                    ),
                                  );
                                  final desiredRetention = ref.watch(
                                    studySettingsProvider.select(
                                      (s) => s.desiredRetention,
                                    ),
                                  );
                                  final totalDue = ref.watch(
                                    totalDueCountProvider,
                                  );
                                  final totalNew = ref.watch(
                                    deckListProvider.select(
                                      (decks) => decks.fold<int>(
                                        0,
                                        (sum, d) => sum + d.newCount,
                                      ),
                                    ),
                                  );
                                  final dailyProgress = ref.watch(
                                    dailyStudyProgressProvider,
                                  );
                                  return DeckStatsBar(
                                    totalDue: totalDue,
                                    totalNew: totalNew,
                                    streakDays: streakDays,
                                    desiredRetention: desiredRetention,
                                    reviewedToday: dailyProgress.reviewedToday,
                                    dailyGoal: dailyProgress.totalGoal,
                                    isDesktop: isDesktop,
                                  );
                                },
                              ),
                              AppGaps.v12,
                              const ToeicStudyHubBanner(),
                              if (!isDesktop) ...[
                                AppGaps.v16,
                                DeckToolbar(
                                  isMobile: isMobile,
                                  searchQuery: searchQuery,
                                  onAddDeck: openCreateDeckModal,
                                  onImportApkg: handleApkgImport,
                                  onCustomStudy: openCramModal,
                                ),
                                AppGaps.v20,
                              ] else
                                AppGaps.v24,
                              FlankiSectionHeader(
                                title: l10n.navDecksWithCount(
                                  filteredDecksCount,
                                ),
                                trailing: FlankiSortButton<DeckSortOption>(
                                  label: l10n.sortLabel,
                                  modalTitle: l10n.sortLabel,
                                  currentValue: sortOption,
                                  options: [
                                    (
                                      value: DeckSortOption.defaultOrder,
                                      label: l10n.sortDefault,
                                    ),
                                    (
                                      value: DeckSortOption.dueDesc,
                                      label: l10n.sortDueDesc,
                                    ),
                                    (
                                      value: DeckSortOption.titleAsc,
                                      label: l10n.sortTitleAsc,
                                    ),
                                    (
                                      value: DeckSortOption.totalDesc,
                                      label: l10n.sortTotalDesc,
                                    ),
                                    (
                                      value: DeckSortOption.lastStudiedDesc,
                                      label: l10n.sortLastStudiedDesc,
                                    ),
                                  ],
                                  onSelected: (opt) => ref
                                      .read(deckSortOptionProvider.notifier)
                                      .setOption(opt),
                                ),
                              ),
                              AppGaps.v12,
                              if (filteredDecksCount == 0)
                                DeckEmptyState(
                                  l10n: l10n,
                                  onAddDeck: openCreateDeckModal,
                                  onOpenVocabLibrary: openVocabLibrary,
                                  showAddButton: !isMobile,
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (filteredDecksCount > 0)
                        ...DeckSlivers.buildList(
                          context: context,
                          groupedEntries: groupedEntries,
                          standaloneDecks: standaloneDecks,
                          searchQuery: searchQuery.value,
                          isDesktop: isDesktop,
                        ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: isDesktop
                              ? AppSpacing.xl
                              : AppDimensions.bottomNavClearanceWithFab +
                                    keyboardBottom,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isDialOpen.value && isMobile)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => isDialOpen.value = false,
                    child: Container(
                      color: AppColors.black.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              if (isMobile && !isKeyboardOpen)
                Positioned(
                  bottom: AppSpacing.xl,
                  right: AppSpacing.lg,
                  child: DeckSpeedDial(
                    isOpen: isDialOpen.value,
                    onToggle: () => isDialOpen.value = !isDialOpen.value,
                    onCreateDeck: () {
                      isDialOpen.value = false;
                      openCreateDeckModal();
                    },
                    onImportApkg: () {
                      isDialOpen.value = false;
                      handleApkgImport();
                    },
                    onOpenVocabLibrary: () {
                      isDialOpen.value = false;
                      openVocabLibrary();
                    },
                    onCram: () {
                      isDialOpen.value = false;
                      openCramModal();
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showCramModal(
    BuildContext context,
    DeckNotifier deckNotifier,
    dynamic l10n,
  ) {
    CustomStudyModal.show(
      context,
      onStartCram: (name, tag, limit, mode) {
        final customTitle = tag.isNotEmpty
            ? l10n.cramDeckTitleWithTag(name, tag)
            : l10n.cramDeckTitlePrefix(name);

        deckNotifier.createCramDeck(
          name: name,
          filterTag: tag,
          cardLimit: limit,
          mode: mode,
          title: customTitle,
          description: l10n.cramDeckDefaultDesc,
        );
        showToast(
          context: context,
          builder: (context, overlay) {
            return SurfaceCard(
              child: Basic(
                title: Text(l10n.cramDeckCreated),
                subtitle: Text(l10n.cramDeckCreatedDesc(limit, tag)),
                leading: const Icon(
                  LucideIcons.zap,
                  color: AppColors.cramAmber,
                ),
                trailing: IconButton.ghost(
                  icon: const Icon(LucideIcons.x),
                  onPressed: () => overlay.close(),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showCreateDeckModal(
    BuildContext context,
    List<DeckModel> decks,
    DeckNotifier deckNotifier,
    dynamic l10n,
  ) {
    CreateDeckModal.show(
      context,
      existingDeckNames: decks.map((d) => d.title).toList(),
      onCreateDeck: (name, description) {
        final newDeck = DeckModel(
          id: IdHelper.newDeckId(),
          title: name,
          description: description,
          dueCount: 0,
          newCount: 0,
          totalCount: 0,
          lastStudied: null,
        );
        deckNotifier.addDeck(newDeck);
        showToast(
          context: context,
          builder: (context, overlay) {
            return SurfaceCard(
              child: Basic(
                title: Text(l10n.deckCreatedSuccess),
                subtitle: Text(l10n.deckCreatedSuccessDesc(name)),
                leading: const Icon(
                  LucideIcons.circleCheck,
                  color: AppColors.success,
                ),
                trailing: IconButton.ghost(
                  icon: const Icon(LucideIcons.x),
                  onPressed: () => overlay.close(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
