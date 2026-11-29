import 'dart:io';

import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/database/media_storage_service.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/audio_play_button.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';

/// Compact hairline media toolbar (audio + image import buttons).
class NoteMediaToolbar extends StatelessWidget {
  final VoidCallback onPickAudio;
  final VoidCallback onPickImage;
  final String audioTooltip;
  final String imageTooltip;
  final double buttonSize;

  const NoteMediaToolbar({
    super.key,
    required this.onPickAudio,
    required this.onPickImage,
    required this.audioTooltip,
    required this.imageTooltip,
    this.buttonSize = AppDimensions.searchToolbarHeight - 2,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ToolbarIconButton(
          icon: LucideIcons.volume2,
          tooltip: audioTooltip,
          size: buttonSize,
          onTap: onPickAudio,
        ),
        AppGaps.h6,
        _ToolbarIconButton(
          icon: LucideIcons.image,
          tooltip: imageTooltip,
          size: buttonSize,
          onTap: onPickImage,
        ),
      ],
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final double size;
  final VoidCallback onTap;

  const _ToolbarIconButton({
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      tooltip: (context) => TooltipContainer(child: Text(tooltip)),
      child: Semantics(
        button: true,
        label: tooltip,
        child: SizedBox(
          width: size,
          height: size,
          child: FlankiHairlineCard(
            padding: AppEdgeInsets.zero,
            borderRadius: AppRadius.borderMd,
            onTap: onTap,
            child: Center(
              child: Icon(
                icon,
                size: AppIconSize.smPlus,
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Preview list for attached images and audio files under a card field.
class NoteMediaAttachmentList extends StatelessWidget {
  final List<String> images;
  final List<String> audios;
  final ValueChanged<String> onRemoveImage;
  final ValueChanged<String> onRemoveAudio;
  final String removeTooltip;

  const NoteMediaAttachmentList({
    super.key,
    required this.images,
    required this.audios,
    required this.onRemoveImage,
    required this.onRemoveAudio,
    required this.removeTooltip,
  });

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty && audios.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (images.isNotEmpty) ...[
          AppGaps.v10,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: images
                .map(
                  (filename) => _ImageThumbnailTile(
                    filename: filename,
                    removeTooltip: removeTooltip,
                    onRemove: () => onRemoveImage(filename),
                  ),
                )
                .toList(),
          ),
        ],
        if (audios.isNotEmpty) ...[
          AppGaps.v10,
          for (var i = 0; i < audios.length; i++) ...[
            if (i > 0) AppGaps.v8,
            _AudioAttachmentRow(
              filename: audios[i],
              removeTooltip: removeTooltip,
              onRemove: () => onRemoveAudio(audios[i]),
            ),
          ],
        ],
      ],
    );
  }
}

class _ImageThumbnailTile extends StatelessWidget {
  final String filename;
  final String removeTooltip;
  final VoidCallback onRemove;

  const _ImageThumbnailTile({
    required this.filename,
    required this.removeTooltip,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final path = MediaStorageService.instance.getMediaFilePath(filename);
    final file = File(path);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: AppDimensions.summaryIconContainerSize,
          height: AppDimensions.summaryIconContainerSize,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadius.borderMd,
            border: Border.all(
              color: colors.borderHairline,
              width: AppDimensions.hairline,
            ),
          ),
          child: file.existsSync()
              ? Image.file(
                  file,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(
                    child: Icon(
                      LucideIcons.image,
                      size: AppIconSize.md,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                )
              : Center(
                  child: Icon(
                    LucideIcons.image,
                    size: AppIconSize.md,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
        ),
        Positioned(
          top: -AppSpacing.s6,
          right: -AppSpacing.s6,
          child: Semantics(
            button: true,
            label: removeTooltip,
            child: GestureDetector(
              onTap: onRemove,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  width: AppSpacing.lg,
                  height: AppSpacing.lg,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.background,
                      width: AppDimensions.hairline,
                    ),
                  ),
                  child: Icon(
                    LucideIcons.x,
                    size: AppIconSize.xs,
                    color: theme.colorScheme.primaryForeground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AudioAttachmentRow extends StatelessWidget {
  final String filename;
  final String removeTooltip;
  final VoidCallback onRemove;

  const _AudioAttachmentRow({
    required this.filename,
    required this.removeTooltip,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: AppEdgeInsets.h12v8,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        children: [
          AudioPlayButton(filename: filename),
          AppGaps.h10,
          Expanded(
            child: Text(
              filename,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.codeSmall.copyWith(
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
          AppGaps.h8,
          Semantics(
            button: true,
            label: removeTooltip,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Padding(
                  padding: AppEdgeInsets.all4,
                  child: Icon(
                    LucideIcons.x,
                    size: AppIconSize.sm,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
