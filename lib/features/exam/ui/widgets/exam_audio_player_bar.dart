import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/services/exam_media_helper.dart';
import '../../../../core/theme/app_tokens.dart';

/// Compact monochrome audio player bar for TOEIC Listening sections.
///
/// Persists playback position across questions sharing the same [audioUrl].
class ExamAudioPlayerBar extends HookWidget {
  final String audioUrl;

  const ExamAudioPlayerBar({super.key, required this.audioUrl});

  static const List<double> _speeds = [1.0, 1.2, 1.5];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final player = useMemoized(() => AudioPlayer(), const []);
    final isPlaying = useState(false);
    final isLoaded = useState(false);
    final position = useState(Duration.zero);
    final duration = useState(Duration.zero);
    final speedIndex = useState(0);

    useEffect(() {
      isLoaded.value = false;
      isPlaying.value = false;
      position.value = Duration.zero;
      duration.value = Duration.zero;

      final subState = player.onPlayerStateChanged.listen((s) {
        isPlaying.value = s == PlayerState.playing;
      });
      final subPos = player.onPositionChanged.listen((p) {
        position.value = p;
      });
      final subDur = player.onDurationChanged.listen((d) {
        duration.value = d;
      });
      final subComplete = player.onPlayerComplete.listen((_) {
        isPlaying.value = false;
        position.value = Duration.zero;
      });

      return () {
        subState.cancel();
        subPos.cancel();
        subDur.cancel();
        subComplete.cancel();
      };
    }, [audioUrl]);

    useEffect(
      () =>
          () => unawaited(player.dispose()),
      const [],
    );

    Future<void> togglePlay() async {
      if (isPlaying.value) {
        await player.pause();
        return;
      }
      if (!isLoaded.value) {
        final Source src;
        if (ExamMediaHelper.isBundledAsset(audioUrl)) {
          src = AssetSource(ExamMediaHelper.toAssetSourcePath(audioUrl));
        } else {
          final cached = ExamMediaHelper.resolveCachedFile(audioUrl);
          src = cached != null
              ? DeviceFileSource(cached.path)
              : UrlSource(ExamMediaHelper.resolvePublicUrl(audioUrl));
        }
        await player.play(src);
        await player.setPlaybackRate(_speeds[speedIndex.value]);
        isLoaded.value = true;
      } else {
        await player.resume();
      }
    }

    Future<void> cycleSpeed() async {
      final next = (speedIndex.value + 1) % _speeds.length;
      speedIndex.value = next;
      await player.setPlaybackRate(_speeds[next]);
    }

    final totalMs = duration.value.inMilliseconds;
    final posMs = position.value.inMilliseconds.clamp(
      0,
      totalMs > 0 ? totalMs : 1,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.smPlus,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.card,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: theme.colorScheme.border),
      ),
      child: m.Material(
        type: m.MaterialType.transparency,
        child: Row(
          children: [
            m.InkWell(
              onTap: togglePlay,
              borderRadius: AppRadius.borderFull,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary,
                ),
                child: Icon(
                  isPlaying.value ? LucideIcons.pause : LucideIcons.play,
                  size: AppIconSize.xsPlus,
                  color: theme.colorScheme.primaryForeground,
                ),
              ),
            ),
            AppGaps.h8,
            Text(
              _fmt(position.value),
              style: theme.typography.xSmall.copyWith(
                fontFamily: 'JetBrainsMono',
                color: theme.colorScheme.foreground,
              ),
            ),
            Expanded(
              child: m.SliderTheme(
                data: m.SliderThemeData(
                  trackHeight: 3,
                  thumbShape: const m.RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const m.RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                  activeTrackColor: theme.colorScheme.primary,
                  inactiveTrackColor: theme.colorScheme.muted,
                  thumbColor: theme.colorScheme.primary,
                ),
                child: m.Slider(
                  value: totalMs > 0 ? (posMs / totalMs).clamp(0.0, 1.0) : 0.0,
                  onChanged: totalMs > 0
                      ? (v) => unawaited(
                          player.seek(
                            Duration(milliseconds: (v * totalMs).round()),
                          ),
                        )
                      : null,
                ),
              ),
            ),
            Text(
              _fmt(duration.value),
              style: theme.typography.xSmall.copyWith(
                fontFamily: 'JetBrainsMono',
                color: theme.colorScheme.mutedForeground,
              ),
            ),
            AppGaps.h8,
            m.InkWell(
              onTap: cycleSpeed,
              borderRadius: AppRadius.borderSm,
              child: Container(
                constraints: const BoxConstraints(minHeight: 32),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.smPlus,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.muted.withValues(alpha: 0.6),
                  border: Border.all(color: theme.colorScheme.border),
                  borderRadius: AppRadius.borderSm,
                ),
                child: Text(
                  '${_speeds[speedIndex.value]}x',
                  style: theme.typography.xSmall.copyWith(
                    fontFamily: 'JetBrainsMono',
                    color: theme.colorScheme.foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _fmt(Duration d) {
    final mins = d.inMinutes.toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}
