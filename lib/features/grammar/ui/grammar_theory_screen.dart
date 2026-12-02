import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../data/grammar_repository.dart';
import '../data/grammar_service.dart';
import '../models/grammar_models.dart';
import 'widgets/grammar_theory_header.dart';
import 'widgets/grammar_theory_mobile_tabs.dart';

class GrammarTheoryScreen extends HookConsumerWidget {
  final String unitId;

  const GrammarTheoryScreen({super.key, required this.unitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unitAsync = ref.watch(grammarUnitProvider(unitId));
    final allUnits = ref.watch(grammarUnitsProvider).value;
    final repo = ref.watch(grammarRepositoryProvider);
    ref.watch(grammarProgressChangesProvider);
    final bookmarkedIds = ref.watch(grammarBookmarksProvider);
    final isBookmarked = bookmarkedIds.contains(unitId);

    final conceptKey = useMemoized(() => GlobalKey());
    final formulasKey = useMemoized(() => GlobalKey());
    final trapsKey = useMemoized(() => GlobalKey());
    final guidesKey = useMemoized(() => GlobalKey());
    final activeSection = useState<int>(0);

    void scrollTo(GlobalKey key, int sectionIndex) {
      activeSection.value = sectionIndex;
      if (key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: AppDurations.medium,
          curve: Curves.easeInOut,
        );
      }
    }

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isMobile = sizingInfo.deviceScreenType == DeviceScreenType.mobile;
        final loadedUnit = unitAsync.value;
        final cheatsheetUnits = (allUnits != null && allUnits.isNotEmpty)
            ? allUnits
            : (loadedUnit != null ? [loadedUnit] : const <GrammarUnit>[]);

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () {
              if (context.canPop()) context.pop();
            },
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              headers: [
                GrammarTheoryAppBar(
                  ref: ref,
                  unitId: unitId,
                  isMobile: isMobile,
                  unit: loadedUnit,
                  cheatsheetUnits: cheatsheetUnits,
                  isBookmarked: isBookmarked,
                ),
              ],
              child: switch (unitAsync) {
                AsyncLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                AsyncError(:final error) => Center(
                  child: Text(l10n.grammarErrorLoadUnit(error.toString())),
                ),
                AsyncData(:final value) => () {
                  final unit = value;

                  if (unit == null) {
                    return Center(child: Text(l10n.grammarUnitNotFound));
                  }

                  if (isMobile) {
                    return Column(
                      children: [
                        Expanded(child: GrammarTheoryMobileTabs(unit: unit)),
                        if (!unit.isReferenceOnly)
                          GrammarTheoryMobileFooter(
                            unitId: unitId,
                            repo: repo,
                            unit: unit,
                          ),
                      ],
                    );
                  }
                  return GrammarTheoryDesktopLayout(
                    repo: repo,
                    unit: unit,
                    activeSection: activeSection.value,
                    conceptKey: conceptKey,
                    formulasKey: formulasKey,
                    trapsKey: trapsKey,
                    guidesKey: guidesKey,
                    onScrollTo: scrollTo,
                  );
                }(),
              },
            ),
          ),
        );
      },
    );
  }
}
