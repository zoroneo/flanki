import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import 'note_media_attachments.dart';

class NoteEditorFields extends StatelessWidget {
  final NoteType noteType;
  final TextEditingController frontController;
  final TextEditingController backController;
  final FocusNode frontFocusNode;
  final FocusNode backFocusNode;
  final bool isDesktop;
  final int frontCharCount;
  final int clozeCardCount;
  final List<String> frontImages;
  final List<String> frontAudios;
  final List<String> backImages;
  final List<String> backAudios;
  final ValueChanged<int> onInsertCloze;
  final VoidCallback onPickFrontImage;
  final VoidCallback onPickFrontAudio;
  final ValueChanged<String> onRemoveFrontImage;
  final ValueChanged<String> onRemoveFrontAudio;
  final VoidCallback onPickBackImage;
  final VoidCallback onPickBackAudio;
  final ValueChanged<String> onRemoveBackImage;
  final ValueChanged<String> onRemoveBackAudio;

  const NoteEditorFields({
    super.key,
    required this.noteType,
    required this.frontController,
    required this.backController,
    required this.frontFocusNode,
    required this.backFocusNode,
    required this.isDesktop,
    required this.frontCharCount,
    required this.clozeCardCount,
    this.frontImages = const [],
    this.frontAudios = const [],
    this.backImages = const [],
    this.backAudios = const [],
    required this.onInsertCloze,
    required this.onPickFrontImage,
    required this.onPickFrontAudio,
    required this.onRemoveFrontImage,
    required this.onRemoveFrontAudio,
    required this.onPickBackImage,
    required this.onPickBackAudio,
    required this.onRemoveBackImage,
    required this.onRemoveBackAudio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final isCloze = noteType == NoteType.cloze;
    final nextClozeIndex = clozeCardCount + 1;

    final frontSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFrontHeader(context, colors, l10n, isCloze, nextClozeIndex),
        AppGaps.v8,
        TextField(
          controller: frontController,
          focusNode: frontFocusNode,
          padding: AppEdgeInsets.h16v12,
          placeholder: Text(
            isCloze ? l10n.clozePlaceholder : l10n.frontPlaceholder,
          ),
          minLines: isDesktop ? 5 : 4,
          maxLines: isDesktop ? 10 : 7,
        ),
        NoteMediaAttachmentList(
          images: frontImages,
          audios: frontAudios,
          onRemoveImage: onRemoveFrontImage,
          onRemoveAudio: onRemoveFrontAudio,
          removeTooltip: l10n.editorRemoveMediaTooltip,
        ),
        AppGaps.v8,
        _buildFrontCounters(context, theme, l10n, isCloze),
      ],
    );

    final backSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildBackHeader(context, theme, l10n, isCloze),
        AppGaps.v8,
        TextField(
          controller: backController,
          focusNode: backFocusNode,
          padding: AppEdgeInsets.h16v12,
          placeholder: Text(l10n.backPlaceholder),
          minLines: isDesktop ? 6 : 5,
          maxLines: isDesktop ? 12 : 8,
        ),
        NoteMediaAttachmentList(
          images: backImages,
          audios: backAudios,
          onRemoveImage: onRemoveBackImage,
          onRemoveAudio: onRemoveBackAudio,
          removeTooltip: l10n.editorRemoveMediaTooltip,
        ),
      ],
    );

    if (isDesktop) {
      return FlankiHairlineCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: AppEdgeInsets.all24, child: frontSection),
            const Divider(height: AppDimensions.hairline),
            Padding(padding: AppEdgeInsets.all24, child: backSection),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [frontSection, AppGaps.v20, backSection],
    );
  }

  Widget _buildFrontHeader(
    BuildContext context,
    AppColorsExtension colors,
    dynamic l10n,
    bool isCloze,
    int nextClozeIndex,
  ) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Text(
                l10n.editorFrontLabel as String,
                style: context.textStyles.smallSemiBold,
              ),
              AppGaps.h4,
              Text(
                '*',
                style: context.textStyles.smallSemiBold.copyWith(
                  color: colors.ratingAgainInk,
                ),
              ),
            ],
          ),
        ),
        if (isCloze) ...[
          PrimaryButton(
            size: ButtonSize.small,
            leading: const Icon(LucideIcons.code, size: AppIconSize.xsPlus),
            onPressed: () => onInsertCloze(nextClozeIndex),
            child: Text(
              l10n.editorInsertClozeAction as String,
              maxLines: 1,
              softWrap: false,
            ),
          ),
          AppGaps.h6,
        ],
        NoteMediaToolbar(
          onPickAudio: onPickFrontAudio,
          onPickImage: onPickFrontImage,
          audioTooltip: l10n.editorAttachAudioTooltip as String,
          imageTooltip: l10n.editorAttachImageTooltip as String,
        ),
      ],
    );
  }

  Widget _buildFrontCounters(
    BuildContext context,
    ThemeData theme,
    dynamic l10n,
    bool isCloze,
  ) {
    final counterStyle = context.textStyles.xSmallMuted.copyWith(
      color: theme.colorScheme.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    if (isDesktop) {
      return Row(
        children: [
          if (isCloze)
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceSubtle,
                      borderRadius: AppRadius.borderSm,
                    ),
                    child: Text(
                      'Ctrl+Shift+C',
                      style: theme.typography.xSmall.copyWith(
                        fontFamily: AppTypography.fontFamilyMono,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.foreground,
                      ),
                    ),
                  ),
                  AppGaps.h8,
                  Flexible(
                    child: Text(
                      l10n.editorClozeShortcutHint as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: counterStyle,
                    ),
                  ),
                ],
              ),
            )
          else
            const Spacer(),
          if (isCloze) ...[
            AppGaps.h12,
            Text(
              l10n.editorClozeCount(clozeCardCount) as String,
              style: counterStyle,
            ),
            AppGaps.h8,
            Text('·', style: counterStyle),
            AppGaps.h8,
          ],
          Text(
            l10n.editorCharCount(frontCharCount) as String,
            style: counterStyle,
          ),
        ],
      );
    }

    return Row(
      children: [
        if (isCloze)
          Text(
            l10n.editorClozeCount(clozeCardCount) as String,
            style: counterStyle,
          ),
        const Spacer(),
        Text(
          l10n.editorCharCount(frontCharCount) as String,
          style: counterStyle,
        ),
      ],
    );
  }

  Widget _buildBackHeader(
    BuildContext context,
    ThemeData theme,
    dynamic l10n,
    bool isCloze,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.editorBackNotesLabel as String,
            style: context.textStyles.smallSemiBold,
          ),
        ),
        if (isCloze) ...[
          Text(
            l10n.editorOptionalForCloze as String,
            style: context.textStyles.xSmallMuted.copyWith(
              color: theme.colorScheme.mutedForeground,
            ),
          ),
          AppGaps.h8,
        ],
        NoteMediaToolbar(
          onPickAudio: onPickBackAudio,
          onPickImage: onPickBackImage,
          audioTooltip: l10n.editorAttachAudioTooltip as String,
          imageTooltip: l10n.editorAttachImageTooltip as String,
        ),
      ],
    );
  }
}
