import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/services/exam_media_helper.dart';
import '../../../../core/theme/app_tokens.dart';

/// Compact inline speaker button that plays a neural MP3 example sentence
/// with local caching via [ExamMediaHelper].
class GrammarExampleAudioButton extends HookWidget {
  final String audioUrl;

  const GrammarExampleAudioButton({super.key, required this.audioUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final player = useMemoized(() => AudioPlayer(), const []);
    final isPlaying = useState(false);
    final isLoading = useState(false);

    final key = ExamMediaHelper.stripMediaFragment(audioUrl);

    useEffect(() {
      final subState = player.onPlayerStateChanged.listen((s) {
        if (!context.mounted) return;
        isPlaying.value = s == PlayerState.playing;
      });
      final subDone = player.onPlayerComplete.listen((_) {
        if (!context.mounted) return;
        isPlaying.value = false;
      });
      return () {
        subState.cancel();
        subDone.cancel();
        unawaited(player.dispose());
      };
    }, [player]);

    Future<void> toggle() async {
      if (isPlaying.value) {
        await player.stop();
        if (!context.mounted) return;
        isPlaying.value = false;
        return;
      }
      isLoading.value = true;
      try {
        final cached = ExamMediaHelper.resolveCachedFile(key);
        final Source source;
        if (cached != null) {
          source = DeviceFileSource(cached.path);
        } else {
          await ExamMediaHelper.cacheMediaKeys([key]);
          final afterCache = ExamMediaHelper.resolveCachedFile(key);
          source = afterCache != null
              ? DeviceFileSource(afterCache.path)
              : UrlSource(ExamMediaHelper.resolvePublicUrl(key));
        }
        await player.play(source);
      } catch (_) {
        // Ignore playback errors in offline/headless environments.
      } finally {
        if (context.mounted) {
          isLoading.value = false;
        }
      }
    }

    return Tooltip(
      tooltip: TooltipContainer(
        child: Text(isPlaying.value ? l10n.audioStop : l10n.audioPlay),
      ).call,
      child: IconButton.ghost(
        size: ButtonSize.small,
        density: ButtonDensity.icon,
        onPressed: isLoading.value ? null : () => unawaited(toggle()),
        icon: Icon(
          isPlaying.value ? LucideIcons.square : LucideIcons.volume2,
          size: AppIconSize.xsPlus,
          color: isPlaying.value
              ? theme.colorScheme.primary
              : theme.colorScheme.mutedForeground,
        ),
      ),
    );
  }
}
