import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';

class NoteTypeSegmentedSelector extends StatelessWidget {
  final dynamic l10n;
  final NoteType currentType;
  final ValueChanged<NoteType> onChanged;
  final bool useBrandFillForSelected;
  final bool showClozeHint;

  const NoteTypeSegmentedSelector({
    super.key,
    required this.l10n,
    required this.currentType,
    required this.onChanged,
    this.useBrandFillForSelected = true,
    this.showClozeHint = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitleHint = switch (currentType) {
      NoteType.basic => l10n.basicNoteSubtitle as String,
      NoteType.cloze => l10n.editorClozeHint(
        l10n.editorInsertClozeAction,
        '{{c1::...}}',
      ) as String,
      NoteType.reversed => l10n.reversedNoteSubtitle as String,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FlankiSegmentedControl<NoteType>(
          currentValue: currentType,
          useBrandFillForSelected: useBrandFillForSelected,
          options: [
            (value: NoteType.basic, label: l10n.basicNoteType as String),
            (value: NoteType.cloze, label: l10n.clozeNoteType as String),
            (value: NoteType.reversed, label: l10n.reversedNoteType as String),
          ],
          onChanged: onChanged,
        ),
        if (showClozeHint) ...[
          AppGaps.v8,
          Padding(
            padding: AppEdgeInsets.h4,
            child: Text(
              subtitleHint,
              style: context.textStyles.xSmallMuted.copyWith(
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
