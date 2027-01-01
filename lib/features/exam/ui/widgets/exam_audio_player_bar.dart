import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/services/exam_media_helper.dart';
import '../../../../core/theme/app_tokens.dart';

/// Pure clip-window time math for [ExamAudioPlayerBar].
abstract final class ExamAudioClipWindow {
  static int windowStartMs(
    ({int startSec, int? endSec})? range,
    bool clipToRange,
  ) {
    if (!clipToRange || range == null) return 0;
    return range.startSec * 1000;
  }

  static int windowEndMs(
    ({int startSec, int? endSec})? range,
    bool clipToRange,
    int totalMs,
  ) {
    if (clipToRange && range?.endSec != null) {
      final endMs = range!.endSec! * 1000;
      return totalMs > 0 ? endMs.clamp(0, totalMs) : endMs;
    }
    return totalMs;
  }

  static Duration displayDuration(
    ({int startSec, int? endSec})? range,
    bool clipToRange,
    Duration totalDuration,
  ) {
    if (clipToRange && range?.endSec != null) {
      final startMs = range!.startSec * 1000;
      final endMs = windowEndMs(range, clipToRange, totalDuration.inMilliseconds);
      final spanMs = (endMs - startMs).clamp(0, 1 << 30);
      return Duration(milliseconds: spanMs);
    }
    return totalDuration;
  }

  static Duration displayPosition(
    Duration position,
    ({int startSec, int? endSec})? range,
    bool clipToRange,
    Duration totalDuration,
  ) {
    final startMs = windowStartMs(range, clipToRange);
    final durMs = displayDuration(
      range,
      clipToRange,
      totalDuration,
    ).inMilliseconds;
    final raw = position.inMilliseconds - startMs;
    if (durMs <= 0) {
      return Duration(milliseconds: raw < 0 ? 0 : raw);
    }
    return Duration(milliseconds: raw.clamp(0, durMs));
  }

  static Duration clampSeekTarget(
    Duration target,
    ({int startSec, int? endSec})? range,
    bool clipToRange,
    Duration totalDuration,
  ) {
    final startMs = windowStartMs(range, clipToRange);
    final endMs = windowEndMs(range, clipToRange, totalDuration.inMilliseconds);
    final minMs = startMs;
    final maxMs = endMs > minMs ? endMs : minMs;
    return Duration(milliseconds: target.inMilliseconds.clamp(minMs, maxMs));
  }
}

/// Compact monochrome audio player bar for TOEIC Listening sections.
///
/// - When [isRealExamMode] is `true`, simulates real TOEIC Listening:
///   speed locked to `1.0x`, no seek/skip controls, continuous playback across
///   questions sharing the same base audio key.
/// - When [clipToRange] is `true` and [audioUrl] carries `#t=<start>,<end>`,
///   slider and timestamps scope strictly to the clip window with `-5s`/`+5s`
///   skip controls and `0.8x`–`1.5x` speed cycling.
class ExamAudioPlayerBar extends HookWidget {
  final String audioUrl;
  final bool clipToRange;
  final bool isRealExamMode;
  final bool isExamPaused;

  const ExamAudioPlayerBar({
    super.key,
    required this.audioUrl,
    this.clipToRange = false,
    this.isRealExamMode = false,
    this.isExamPaused = false,
  });

  static const List<double> speeds = [0.8, 1.0, 1.2, 1.5];
  static const Duration _skipStep = Duration(seconds: 5);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final player = useMemoized(() => AudioPlayer(), const []);
    final isPlaying = useState(false);
    final isLoaded = useState(false);
    final position = useState(Duration.zero);
    final duration = useState(Duration.zero);
    final speedIndex = useState(1); // 1.0x default
    final hasUserStarted = useRef(false);

    final effectiveClip = clipToRange && !isRealExamMode;
    final baseUrl = ExamMediaHelper.stripMediaFragment(audioUrl);
    final range = ExamMediaHelper.parseAudioRange(audioUrl);

    Source resolveSource() {
      if (ExamMediaHelper.isBundledAsset(baseUrl)) {
        return AssetSource(ExamMediaHelper.toAssetSourcePath(baseUrl));
      }
      final cached = ExamMediaHelper.resolveCachedFile(baseUrl);
      return cached != null
          ? DeviceFileSource(cached.path)
          : UrlSource(ExamMediaHelper.resolvePublicUrl(baseUrl));
    }

    useEffect(() {
      isLoaded.value = false;
      isPlaying.value = false;
      hasUserStarted.value = false;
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
        if (effectiveClip &&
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
    }, [baseUrl, audioUrl, effectiveClip]);

    useEffect(() {
      if (isExamPaused && isPlaying.value) {
        unawaited(player.pause());
      }
      return null;
    }, [isExamPaused]);

    useEffect(() {
      if (!effectiveClip || range == null) return null;
      final target = Duration(seconds: range.startSec);
      if (isLoaded.value) {
        unawaited(() async {
          await player.seek(target);
          if (!context.mounted) return;
          position.value = target;
          if ((isPlaying.value || hasUserStarted.value) && !isExamPaused) {
            await player.resume();
          }
        }());
      } else if (hasUserStarted.value && !isExamPaused) {
        unawaited(() async {
          await player.play(resolveSource(), position: target);
          await player.setPlaybackRate(speeds[speedIndex.value]);
          if (!context.mounted) return;
          isLoaded.value = true;
        }());
      }
      return null;
    }, [audioUrl, effectiveClip]);

    useEffect(() => () => unawaited(player.dispose()), const []);

    Future<void> togglePlay() async {
      if (isExamPaused) return;
      if (isPlaying.value) {
        hasUserStarted.value = false;
        await player.pause();
        return;
      }
      hasUserStarted.value = true;
      final activeRate = isRealExamMode ? 1.0 : speeds[speedIndex.value];
      if (!isLoaded.value) {
        final initialPos = (effectiveClip && range != null)
            ? Duration(seconds: range.startSec)
            : null;
        await player.play(resolveSource(), position: initialPos);
        await player.setPlaybackRate(activeRate);
        if (!context.mounted) return;
        isLoaded.value = true;
      } else {
        if (effectiveClip && range != null) {
          final sec = position.value.inSeconds;
          final pastEnd = range.endSec != null && sec >= range.endSec!;
          if (sec < range.startSec || pastEnd) {
            await player.seek(Duration(seconds: range.startSec));
          }
        }
        await player.setPlaybackRate(activeRate);
        await player.resume();
      }
    }

    Future<void> cycleSpeed() async {
      if (isRealExamMode) return;
      final next = (speedIndex.value + 1) % speeds.length;
      speedIndex.value = next;
      await player.setPlaybackRate(speeds[next]);
    }

    Future<void> skipBy(Duration delta) async {
      if (isRealExamMode || !isLoaded.value) return;
      final clamped = ExamAudioClipWindow.clampSeekTarget(
        position.value + delta,
        range,
        effectiveClip,
        duration.value,
      );
      position.value = clamped;
      await player.seek(clamped);
    }

    final winStartMs = ExamAudioClipWindow.windowStartMs(range, effectiveClip);
    final dispDur = ExamAudioClipWindow.displayDuration(
      range,
      effectiveClip,
      duration.value,
    );
    final dispPos = ExamAudioClipWindow.displayPosition(
      position.value,
      range,
      effectiveClip,
      duration.value,
    );
    final dispTotalMs = dispDur.inMilliseconds;
    final sliderVal = dispTotalMs > 0
        ? (dispPos.inMilliseconds / dispTotalMs).clamp(0.0, 1.0)
        : 0.0;
    final canScrub = !isRealExamMode && dispTotalMs > 0;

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
              onTap: isExamPaused ? null : togglePlay,
              borderRadius: AppRadius.borderFull,
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isExamPaused
                      ? theme.colorScheme.muted
                      : theme.colorScheme.primary,
                ),
                child: Icon(
                  isPlaying.value ? LucideIcons.pause : LucideIcons.play,
                  size: AppIconSize.xsPlus,
                  color: isExamPaused
                      ? theme.colorScheme.mutedForeground
                      : theme.colorScheme.primaryForeground,
                ),
              ),
            ),
            if (!isRealExamMode) ...[
              AppGaps.h4,
              _CompactChipButton(
                label: '-5',
                onTap: () => unawaited(skipBy(-_skipStep)),
              ),
            ],
            AppGaps.h6,
            Text(
              _fmt(dispPos),
              style: theme.typography.xSmall.copyWith(
                fontFamily: 'JetBrainsMono',
                fontSize: AppTypography.sub,
                color: theme.colorScheme.foreground,
              ),
            ),
            Expanded(
              child: m.SliderTheme(
                data: m.SliderThemeData(
                  trackHeight: 3,
                  thumbShape: const m.RoundSliderThumbShape(
                    enabledThumbRadius: 5,
                  ),
                  overlayShape: const m.RoundSliderOverlayShape(
                    overlayRadius: 10,
                  ),
                  activeTrackColor: theme.colorScheme.primary,
                  inactiveTrackColor: theme.colorScheme.muted,
                  thumbColor: theme.colorScheme.primary,
                  disabledActiveTrackColor: theme.colorScheme.primary,
                  disabledInactiveTrackColor: theme.colorScheme.muted,
                  disabledThumbColor: theme.colorScheme.primary,
                ),
                child: m.Slider(
                  value: sliderVal,
                  onChanged: canScrub
                      ? (v) {
                          final rawTarget = Duration(
                            milliseconds: winStartMs + (v * dispTotalMs).round(),
                          );
                          final clamped = ExamAudioClipWindow.clampSeekTarget(
                            rawTarget,
                            range,
                            effectiveClip,
                            duration.value,
                          );
                          position.value = clamped;
                          unawaited(player.seek(clamped));
                        }
                      : null,
                ),
              ),
            ),
            Text(
              _fmt(dispDur),
              style: theme.typography.xSmall.copyWith(
                fontFamily: 'JetBrainsMono',
                fontSize: AppTypography.sub,
                color: theme.colorScheme.mutedForeground,
              ),
            ),
            if (!isRealExamMode) ...[
              AppGaps.h6,
              _CompactChipButton(
                label: '+5',
                onTap: () => unawaited(skipBy(_skipStep)),
              ),
              AppGaps.h4,
              _CompactChipButton(
                label: '${speeds[speedIndex.value]}x',
                onTap: cycleSpeed,
              ),
            ],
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

class _CompactChipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CompactChipButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return m.InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderSm,
      child: Container(
        constraints: const BoxConstraints(minHeight: 28, minWidth: 28),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.muted.withValues(alpha: 0.6),
          border: Border.all(color: theme.colorScheme.border),
          borderRadius: AppRadius.borderSm,
        ),
        child: Text(
          label,
          style: theme.typography.xSmall.copyWith(
            fontFamily: 'JetBrainsMono',
            fontSize: AppTypography.sub,
            color: theme.colorScheme.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
