import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../data/public_vocab_repository.dart';
import '../../models/public_deck_models.dart';
import '../../providers/deck_notifier.dart';
import '../../providers/public_vocab_provider.dart';

/// Adaptive modal/sheet browsing published public vocabulary decks by TOEIC band.
class VocabLibraryModal extends HookConsumerWidget {
  final bool isDesktop;
  final String initialBand;

  const VocabLibraryModal({
    super.key,
    this.isDesktop = false,
    this.initialBand = 'all',
  });

  static Future<void> show(
    BuildContext context, {
    String initialBand = 'all',
  }) {
    return AdaptiveModal.show<void>(
      context: context,
      useRootNavigator: true,
      desktopMaxWidth: 720,
      builder: (_, isDesktop) => VocabLibraryModal(
        isDesktop: isDesktop,
        initialBand: initialBand,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final hPad = isDesktop ? AppSpacing.lg : AppSpacing.md;

    final selectedBand = useState<String>(initialBand);
    final decksAsync = ref.watch(publicVocabDecksProvider);
    final localDecks = ref.watch(deckListProvider);
    final importingIds = ref.watch(importingPublicDeckIdsProvider);

    Future<void> handleImport(PublicDeckModel deck) async {
      final importingNotifier = ref.read(
        importingPublicDeckIdsProvider.notifier,
      );
      importingNotifier.setImporting(deck.id, true);
      try {
        final repo = ref.read(publicVocabRepositoryProvider);
        final res = await repo.importPublicDeck(deck);
        await ref.read(deckListProvider.notifier).refresh();
        if (!context.mounted) return;
        final msg = res.addedCount > 0
            ? l10n.vocabImportSuccess(res.addedCount, deck.shortTitle)
            : l10n.vocabImportAlreadyUpToDate(deck.shortTitle);
        _showFeedbackToast(context, title: msg, isError: false);
      } catch (e) {
        if (!context.mounted) return;
        _showFeedbackToast(
          context,
          title: l10n.vocabImportError(e.toString()),
          isError: true,
        );
      } finally {
        importingNotifier.setImporting(deck.id, false);
      }
    }

    return AdaptiveModalFrame(
      isDesktop: isDesktop,
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              isDesktop ? AppSpacing.md : AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.vocabLibrary,
                        style: context.textStyles.largeBold,
                      ),
                      AppGaps.v2,
                      Text(
                        l10n.vocabLibrarySubtitle,
                        style: context.textStyles.xSmallMuted,
                      ),
                    ],
                  ),
                ),
                AppGaps.h8,
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppDimensions.touchTargetMin,
                    minHeight: AppDimensions.touchTargetMin,
                  ),
                  child: IconButton.ghost(
                    icon: const Icon(LucideIcons.x, size: AppIconSize.sm),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
          _BandFilterBar(
            selectedBand: selectedBand.value,
            onSelected: (band) => selectedBand.value = band,
            horizontalPadding: hPad,
            l10n: l10n,
          ),
          AppGaps.v12,
          Divider(
            height: AppDimensions.hairline,
            thickness: AppDimensions.hairline,
            color: colors.borderHairline,
          ),
        ],
      ),
      child: decksAsync.when(
        loading: () => const Padding(
          padding: AppEdgeInsets.v48,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (_, _) => Padding(
          padding: AppEdgeInsets.v48,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.vocabLibraryLoadError,
                  style: context.textStyles.smallMuted,
                ),
                AppGaps.v12,
                OutlineButton(
                  onPressed: () => ref.invalidate(publicVocabDecksProvider),
                  child: Text(l10n.vocabLibraryRetry),
                ),
              ],
            ),
          ),
        ),
        data: (decks) {
          final filtered = selectedBand.value == 'all'
              ? decks
              : decks.where((d) => d.band == selectedBand.value).toList();
          if (filtered.isEmpty) {
            return Padding(
              padding: AppEdgeInsets.v48,
              child: Center(
                child: Text(
                  l10n.vocabLibraryEmpty,
                  style: context.textStyles.smallMuted,
                ),
              ),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < filtered.length; i++) ...[
                _PublicDeckRow(
                  deck: filtered[i],
                  isImported: PublicVocabRepository.isDeckImported(
                    filtered[i].id,
                    localDecks,
                  ),
                  isBusy: importingIds.contains(filtered[i].id),
                  onImport: () => handleImport(filtered[i]),
                  l10n: l10n,
                ),
                if (i < filtered.length - 1) AppGaps.v10,
              ],
            ],
          );
        },
      ),
    );
  }

  void _showFeedbackToast(
    BuildContext context, {
    required String title,
    required bool isError,
  }) {
    final colors = context.colors;
    showToast(
      context: context,
      builder: (ctx, overlay) => FlankiHairlineCard(
        padding: AppEdgeInsets.h16v12,
        child: Basic(
          title: Text(title),
          leading: Icon(
            isError ? LucideIcons.circleAlert : LucideIcons.circleCheck,
            color: isError ? colors.error : colors.success,
          ),
          trailing: IconButton.ghost(
            icon: const Icon(LucideIcons.x),
            onPressed: overlay.close,
          ),
        ),
      ),
    );
  }
}

class _BandFilterBar extends StatelessWidget {
  final String selectedBand;
  final ValueChanged<String> onSelected;
  final double horizontalPadding;
  final AppLocalizations l10n;

  const _BandFilterBar({
    required this.selectedBand,
    required this.onSelected,
    required this.horizontalPadding,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final options = <(String, String)>[
      ('all', l10n.vocabBandAll),
      ('500+', l10n.vocabBand500),
      ('650+', l10n.vocabBand650),
      ('800+', l10n.vocabBand800),
      ('Dictation', l10n.vocabBandDictation),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        children: [
          for (int i = 0; i < options.length; i++) ...[
            FlankiFilterChip(
              label: options[i].$2,
              isSelected: options[i].$1 == selectedBand,
              onTap: () => onSelected(options[i].$1),
            ),
            if (i < options.length - 1) AppGaps.h8,
          ],
        ],
      ),
    );
  }
}

class _PublicDeckRow extends StatelessWidget {
  final PublicDeckModel deck;
  final bool isImported;
  final bool isBusy;
  final VoidCallback onImport;
  final AppLocalizations l10n;

  const _PublicDeckRow({
    required this.deck,
    required this.isImported,
    required this.isBusy,
    required this.onImport,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bandTone = switch (deck.band) {
      '500+' => FlankiPillTone.brandSoft,
      '650+' => FlankiPillTone.info,
      'Dictation' => FlankiPillTone.success,
      _ => FlankiPillTone.warning,
    };

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      deck.shortTitle,
                      style: context.textStyles.smallSemiBold,
                    ),
                    FlankiStatusPill(
                      label: deck.band,
                      tone: bandTone,
                      padding: AppEdgeInsets.h8v4,
                      fontSize: AppTypography.sub,
                    ),
                    FlankiStatusPill(
                      label: l10n.vocabCardCount(deck.cardCount),
                      tone: FlankiPillTone.neutral,
                      padding: AppEdgeInsets.h8v4,
                      fontSize: AppTypography.sub,
                    ),
                  ],
                ),
                if (deck.description.isNotEmpty) ...[
                  AppGaps.v6,
                  Text(
                    deck.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.xSmallMuted,
                  ),
                ],
              ],
            ),
          ),
          AppGaps.h12,
          if (isBusy)
            const SizedBox(
              width: AppIconSize.md,
              height: AppIconSize.md,
              child: CircularProgressIndicator(
                strokeWidth: AppDimensions.spinnerStrokeWidth,
              ),
            )
          else if (isImported)
            OutlineButton(
              size: ButtonSize.small,
              leading: Icon(
                LucideIcons.check,
                size: AppIconSize.xsPlus,
                color: colors.ratingEasyInk,
              ),
              onPressed: onImport,
              child: Text(l10n.vocabDeckAdded),
            )
          else
            PrimaryButton(
              size: ButtonSize.small,
              leading: const Icon(
                LucideIcons.download,
                size: AppIconSize.xsPlus,
              ),
              onPressed: onImport,
              child: Text(l10n.vocabAddDeck),
            ),
        ],
      ),
    );
  }
}
