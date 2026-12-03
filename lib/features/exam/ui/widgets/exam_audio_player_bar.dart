import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/services/exam_media_helper.dart';
import '../../../../core/theme/app_tokens.dart';

/// Compact monochrome audio player bar for TOEIC Listening sections.
///
/// Persists playback position across questions sharing the same base audio key.
/// When [clipToRange] is true and [audioUrl] carries `#t=<start>,<end>`,
/// playback starts at `start` and pauses automatically at `end`.
class ExamAudioPlayerBar extends HookWidget {
  final String audioUrl;
  final bool clipToRange;

  const ExamAudioPlayerBar({
    super.key,
    required this.audioUrl,
    this.clipToRange = false,
  });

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

    final baseUrl = ExamMediaHelper.stripMediaFragment(audioUrl);
    final range = ExamMediaHelper.parseAudioRange(audioUrl);

    useEffect(() {
      isLoaded.value = false;
      isPlaying.value = false;
      position.value = Duration.zero;
      duration.value = Duration.zero;
      unawaited(player.stop());
      return null;
    }, [baseUrl]);

    useEffect(() {
      final subState = player.onPlayerStateChanged.listen((s) {
        isPlaying.value = s == PlayerState.playing;
      });
      final subPos = player.onPositionChanged.listen((p) {
        position.value = p;
        if (clipToRange &&
            range?.endSec != null &&
            isPlaying.value &&
            p.inSeconds >= range!.endSec!) {
          unawaited(player.pause());
        }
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
    }, [baseUrl, audioUrl, clipToRange]);

    useEffect(() {
      if (clipToRange && range != null && isLoaded.value) {
        unawaited(player.seek(Duration(seconds: range.startSec)));
      }
      return null;
    }, [audioUrl, clipToRange]);

    useEffect(
      () =>
          () => unawaited(player.dispose()),
      const [],
    );

    Source resolveSource() {
      if (ExamMediaHelper.isBundledAsset(baseUrl)) {
        return AssetSource(ExamMediaHelper.toAssetSourcePath(baseUrl));
      }
      final cached = ExamMediaHelper.resolveCachedFile(baseUrl);
      return cached != null
          ? DeviceFileSource(cached.path)
          : UrlSource(ExamMediaHelper.resolvePublicUrl(baseUrl));
    }

    Future<void> jumpToRangeStart({bool autoPlay = false}) async {
      if (range == null) return;
      final target = Duration(seconds: range.startSec);
      if (!isLoaded.value) {
        await player.play(resolveSource(), position: target);
        await player.setPlaybackRate(_speeds[speedIndex.value]);
        isLoaded.value = true;
        if (!autoPlay) {
          await player.pause();
        }
      } else {
        await player.seek(target);
        if (autoPlay && !isPlaying.value) {
          await player.resume();
        }
      }
    }

    Future<void> togglePlay() async {
      if (isPlaying.value) {
        await player.pause();
        return;
      }
      if (!isLoaded.value) {
        final initialPos = (clipToRange && range != null)
            ? Duration(seconds: range.startSec)
            : null;
        await player.play(resolveSource(), position: initialPos);
        await player.setPlaybackRate(_speeds[speedIndex.value]);
        isLoaded.value = true;
      } else {
        if (clipToRange && range != null) {
          final sec = position.value.inSeconds;
          final pastEnd = range.endSec != null && sec >= range.endSec!;
          if (sec < range.startSec || pastEnd) {
            await player.seek(Duration(seconds: range.startSec));
          }
        }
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
      padding: AppEdgeInsets.h12v8,
      decoration: BoxDecoration(
        color: theme.colorScheme.card,
        borderRadius: AppRadius.borderLg,
        border: Border.all(
          color: context.colors.borderHairline,
          width: AppDimensions.hairline,
        ),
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
            if (range != null) ...[
              AppGaps.h8,
              m.InkWell(
                onTap: () => unawaited(jumpToRangeStart(autoPlay: true)),
                borderRadius: AppRadius.borderSm,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 32),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.muted.withValues(alpha: 0.6),
                    border: Border.all(color: theme.colorScheme.border),
                    borderRadius: AppRadius.borderSm,
                  ),
                  child: Text(
                    _fmt(Duration(seconds: range.startSec)),
                    style: theme.typography.xSmall.copyWith(
                      fontFamily: 'JetBrainsMono',
                      color: theme.colorScheme.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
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
