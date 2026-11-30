import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';

class NoteTagEditor extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> tags;
  final VoidCallback onAddTag;
  final ValueChanged<String> onRemoveTag;

  const NoteTagEditor({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.tags,
    required this.onAddTag,
    required this.onRemoveTag,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    return Container(
      padding: AppEdgeInsets.all12,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tags.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: tags
                  .map(
                    (tag) =>
                        _TagChip(label: tag, onRemove: () => onRemoveTag(tag)),
                  )
                  .toList(),
            ),
            AppGaps.v10,
          ],
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    placeholder: Text(l10n.addTagPlaceholder),
                    onSubmitted: (_) => onAddTag(),
                  ),
                ),
                AppGaps.h8,
                Semantics(
                  button: true,
                  label: l10n.addTagPlaceholder,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: FlankiHairlineCard(
                      padding: AppEdgeInsets.zero,
                      borderRadius: AppRadius.borderMd,
                      onTap: onAddTag,
                      child: Center(
                        child: Icon(
                          LucideIcons.plus,
                          size: AppIconSize.smPlus,
                          color: theme.colorScheme.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _TagChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.filterChipHeight,
      ),
      padding: const EdgeInsets.only(
        left: AppSpacing.smPlus,
        right: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.card,
        borderRadius: AppRadius.borderFull,
        border: Border.all(
          color: colors.borderHairline,
          width: AppDimensions.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.xSmallPlus.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
          AppGaps.h4,
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onRemove,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Padding(
                padding: AppEdgeInsets.all4,
                child: Icon(
                  LucideIcons.x,
                  size: AppIconSize.xsPlus,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
