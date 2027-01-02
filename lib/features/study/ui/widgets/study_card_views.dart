import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/extensions/responsive_extensions.dart';
import '../../../../core/models/card.dart';
import '../../../../core/services/desktop_window_service.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_label_divider.dart';

import 'package:flanki/core/widgets/rich_card_content.dart';
import 'package:flanki/core/widgets/type_answer_box.dart';

import 'draggable_quick_focus_tag.dart';
import 'study_card_metadata.dart';

class CardFrontView extends HookWidget {
  final CardModel? card;
  final String? deckTitle;
  final ThemeData theme;
  final String? typedAnswer;
  final ValueChanged<String>? onAnswerChanged;
  final VoidCallback? onSubmitAnswer;
  final Offset? quickFocusTagOffset;
  final ValueChanged<Offset>? onQuickFocusTagOffsetChanged;

  const CardFrontView({
    super.key,
    required this.card,
    this.deckTitle,
    required this.theme,
    this.typedAnswer,
    this.onAnswerChanged,
    this.onSubmitAnswer,
    this.quickFocusTagOffset,
    this.onQuickFocusTagOffsetChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDesktop = DesktopWindowService.isDesktop || context.isDesktop;
    final focusNode = useFocusNode();
    final scrollController = useScrollController();
    useListenable(focusNode);
    final isFocused = focusNode.hasFocus;

    final hasTypeInput = useMemoized(
      () => RichCardContent.hasTypeInput(card?.front),
      [card?.front],
    );

    // Auto-focus the input box on desktop once card data finishes loading
    useEffect(() {
      if (isDesktop && hasTypeInput) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          focusNode.requestFocus();
        });
      }
      return null;
    }, [card?.id, isDesktop, hasTypeInput]);

    void handleQuickFocus() {
      HapticFeedback.lightImpact();
      focusNode.requestFocus();
      if (scrollController.hasClients &&
          scrollController.position.maxScrollExtent > 0) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: AppDurations.medium,
          curve: Curves.easeOutCubic,
        );
      }
    }

    final rawHint = card?.hint ?? '';
    final plainHint = CardContentParser.stripHtml(rawHint);
    final plainFront = CardContentParser.stripHtml(card?.front ?? '');
    final normalizedHint = plainHint.replaceAll(' ', '');
    final normalizedFront = plainFront.replaceAll(' ', '');
    final showSeparateHint =
        plainHint.isNotEmpty &&
        (normalizedFront.isEmpty || !normalizedFront.contains(normalizedHint));

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: SizedBox.expand(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth;
            final cardHeight = constraints.maxHeight;

            return Stack(
              fit: StackFit.expand,
              children: [
                CustomScrollView(
                  controller: scrollController,
                  clipBehavior: Clip.antiAlias,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: AppEdgeInsets.all16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            StudyCardSideHeader(
                              sideLabel: l10n.studyFrontLabel,
                              deckTitle: deckTitle,
                            ),
                            AppGaps.v12,
                            const Spacer(),
                            RichCardContent(
                              content: card?.front ?? '',
                              autoPlayAudio: true,
                              typedAnswer: typedAnswer,
                              typeAnswerFocusNode: focusNode,
                              onAnswerChanged: onAnswerChanged,
                              onSubmitAnswer: onSubmitAnswer,
                              textStyle: context.textStyles.h4.copyWith(
                                color: theme.colorScheme.foreground,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            if (showSeparateHint) ...[
                              AppGaps.v16,
                              StudyCardHintStrip(
                                hint: l10n.studyHintPrefix(plainHint),
                              ),
                            ],
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasTypeInput &&
                    !isDesktop &&
                    cardWidth > 0 &&
                    cardHeight > 0)
                  DraggableQuickFocusTag(
                    theme: theme,
                    isFocused: isFocused,
                    cardWidth: cardWidth,
                    cardHeight: cardHeight,
                    initialOffset: quickFocusTagOffset,
                    onPositionChanged: onQuickFocusTagOffsetChanged,
                    onTap: handleQuickFocus,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class CardBackView extends StatelessWidget {
  final CardModel? card;
  final String? deckTitle;
  final ThemeData theme;
  final String? typedAnswer;

  const CardBackView({
    super.key,
    required this.card,
    this.deckTitle,
    required this.theme,
    this.typedAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rawBack = card?.back ?? '';
    final rawFront = card?.front ?? '';
    final plainFront = CardContentParser.stripHtml(rawFront);
    final plainBack = CardContentParser.stripHtml(rawBack);
    final plainHint = CardContentParser.stripHtml(card?.hint ?? '');
    final normalizedHint = plainHint.replaceAll(' ', '');
    final normalizedFront = plainFront.replaceAll(' ', '');
    final showSeparateHint =
        plainHint.isNotEmpty &&
        (normalizedFront.isEmpty || !normalizedFront.contains(normalizedHint));

    // Anki/fill-in back templates typically embed {{FrontSide}}, <hr>, or [[TYPE_RESULT:...]].
    // Only render the front prompt separately when the back side contains only the answer.
    final backIncludesFrontContext =
        rawBack.contains('<hr') ||
        rawBack.contains('[[TYPE_RESULT:') ||
        (plainFront.isNotEmpty && plainBack.contains(plainFront));

    final showImplicitDictationResult =
        typedAnswer != null &&
        typedAnswer!.trim().isNotEmpty &&
        !rawBack.contains('[[TYPE_RESULT:') &&
        CardContentParser.isImplicitDictationCard(rawFront);
    final dictationExpected = showImplicitDictationResult
        ? CardContentParser.extractDictationExpectedAnswer(rawBack)
        : '';

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: SizedBox.expand(
        child: CustomScrollView(
          clipBehavior: Clip.antiAlias,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: AppEdgeInsets.all16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StudyCardSideHeader(
                      sideLabel: backIncludesFrontContext
                          ? l10n.studyAnswerLabel
                          : l10n.studyFrontLabel,
                      deckTitle: deckTitle,
                    ),
                    AppGaps.v12,
                    if (!backIncludesFrontContext && rawFront.isNotEmpty) ...[
                      RichCardContent(
                        content: rawFront,
                        autoPlayAudio: false,
                        typedAnswer: typedAnswer,
                        textStyle: context.textStyles.largeBold.copyWith(
                          color: theme.colorScheme.foreground,
                        ),
                      ),
                      if (showSeparateHint) ...[
                        AppGaps.v12,
                        StudyCardHintStrip(
                          hint: l10n.studyHintPrefix(plainHint),
                        ),
                      ],
                      AppGaps.v16,
                      FlankiLabelDivider(
                        label: l10n.studyAnswerLabel,
                        padding: AppEdgeInsets.zero,
                      ),
                      AppGaps.v16,
                    ],
                    const Spacer(),
                    if (showImplicitDictationResult &&
                        dictationExpected.isNotEmpty) ...[
                      TypeAnswerResultBox(
                        typedAnswer: typedAnswer!,
                        expectedAnswer: dictationExpected,
                      ),
                      AppGaps.v12,
                    ],
                    RichCardContent(
                      content: rawBack,
                      autoPlayAudio: true,
                      typedAnswer: typedAnswer,
                      textStyle: context.textStyles.largeSemiBold.copyWith(
                        color: theme.colorScheme.foreground,
                        height: AppTypography.lineHeightBody,
                      ),
                    ),
                    const Spacer(),
                    if (card != null) ...[
                      AppGaps.v16,
                      StudyCardFsrsFooter(card: card!),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
