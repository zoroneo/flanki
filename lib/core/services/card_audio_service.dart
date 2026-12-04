import 'dart:async';

import '../logging/error_severity.dart';
import '../logging/error_logger.dart';

import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../config/supabase_config.dart';
import '../database/media_storage_service.dart';
import 'exam_media_helper.dart';

/// Centralized audio service for flashcard playback.
///
/// Ensures a single native [AudioPlayer] instance is reused across card transitions,
/// preventing native Android MediaPlayer exhaustion and audio focus conflicts.
class CardAudioService {
  static CardAudioService? _instance;

  final AudioPlayer _player;
  final Future<void> Function(String key) _cacheMedia;
  final ValueNotifier<String?> _playingFilenameNotifier =
      ValueNotifier<String?>(null);
  StreamSubscription<void>? _completeSubscription;
  StreamSubscription<PlayerState>? _stateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  int _playbackEpoch = 0;
  int _activePlayingEpoch = 0;
  bool _isStartingPlayback = false;
  int? _activeStartSec;
  int? _activeEndSec;
  Future<void> _opChain = Future<void>.value();

  CardAudioService._({
    AudioPlayer? player,
    Future<void> Function(String key)? cacheMedia,
  }) : _player = player ?? AudioPlayer(),
       _cacheMedia = cacheMedia ?? _defaultCacheMedia {
    _initSubscriptions();
  }

  @visibleForTesting
  CardAudioService.forTest({
    AudioPlayer? player,
    Future<void> Function(String key)? cacheMedia,
  }) : this._(player: player, cacheMedia: cacheMedia);

  static Future<void> _defaultCacheMedia(String key) =>
      ExamMediaHelper.cacheMediaKeys([key]);

  static CardAudioService get instance {
    _instance ??= CardAudioService._();
    return _instance!;
  }

  @visibleForTesting
  static void setMockInstance(CardAudioService service) {
    _instance = service;
  }

  @visibleForTesting
  static void resetInstance() {
    _instance?.dispose();
    _instance = null;
  }

  AudioPlayer get player => _player;

  /// Notifier exposing the currently playing raw media filename (or null if idle).
  ValueListenable<String?> get playingFilenameNotifier =>
      _playingFilenameNotifier;

  /// Current playing filename.
  String? get currentPlayingFilename => _playingFilenameNotifier.value;

  void _initSubscriptions() {
    _completeSubscription = _player.onPlayerComplete.listen((_) {
      if (_activePlayingEpoch == _playbackEpoch) {
        _activeStartSec = null;
        _activeEndSec = null;
        _playingFilenameNotifier.value = null;
      }
    });

    _stateSubscription = _player.onPlayerStateChanged.listen((state) {
      if (state != PlayerState.playing &&
          state != PlayerState.paused &&
          !_isStartingPlayback &&
          _activePlayingEpoch == _playbackEpoch &&
          _playingFilenameNotifier.value != null) {
        _activeStartSec = null;
        _activeEndSec = null;
        _playingFilenameNotifier.value = null;
      }
    });

    _positionSubscription = _player.onPositionChanged.listen((pos) {
      final endSec = _activeEndSec;
      if (endSec == null) return;
      final startSec = _activeStartSec ?? 0;
      if (pos.inSeconds >= endSec && pos.inSeconds >= startSec) {
        _activeEndSec = null;
        unawaited(_player.pause());
      }
    });
  }

  Future<void> _enqueuePlayerOp(Future<void> Function() op) {
    final next = _opChain.catchError((_) {}).then((_) => op());
    _opChain = next.catchError((_) {});
    return next;
  }

  /// Initialize global audio session and Android focus preferences.
  Future<void> init() async {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.speech,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.duckOthers},
          ),
        ),
      );
    } catch (e) {
      debugPrint('[CardAudioService] Failed to set global AudioContext: $e');
    }
  }

  /// Play flashcard media by filename or sound tag.
  ///
  /// Resolves the file via [MediaStorageService.resolveMediaFile], handling
  /// URL-encoding, quotes, and case-insensitivity on Android ext4/f2fs filesystems.
  Future<void> playMedia(String rawFilename) async {
    final trimmed = rawFilename.trim();
    if (trimmed.isEmpty) return;

    final token = ++_playbackEpoch;
    final range = ExamMediaHelper.parseAudioRange(trimmed);
    final cleanKey = ExamMediaHelper.stripMediaFragment(trimmed);
    final startPos = range != null ? Duration(seconds: range.startSec) : null;

    final file = MediaStorageService.instance.resolveMediaFile(cleanKey);
    if (file != null && file.existsSync()) {
      await _playSourceWithToken(
        DeviceFileSource(file.path),
        token: token,
        filename: trimmed,
        startPosition: startPos,
        endSec: range?.endSec,
      );
      return;
    }

    final isHttp =
        cleanKey.startsWith(SupabaseConfig.schemeHttp) ||
        cleanKey.startsWith(SupabaseConfig.schemeHttps);
    final isRemoteKey = cleanKey.contains('/') || isHttp;
    final canFetchRemote = SupabaseConfig.isConfigured || isHttp;
    if (isRemoteKey) {
      var cached = ExamMediaHelper.resolveCachedFile(cleanKey);
      if (cached == null && canFetchRemote) {
        await _cacheMedia(cleanKey);
        if (token != _playbackEpoch) return;
        cached = ExamMediaHelper.resolveCachedFile(cleanKey);
      }
      if (cached != null && cached.existsSync()) {
        await _playSourceWithToken(
          DeviceFileSource(cached.path),
          token: token,
          filename: trimmed,
          startPosition: startPos,
          endSec: range?.endSec,
        );
        return;
      }
      if (canFetchRemote) {
        await _playSourceWithToken(
          UrlSource(ExamMediaHelper.resolvePublicUrl(cleanKey)),
          token: token,
          filename: trimmed,
          startPosition: startPos,
          endSec: range?.endSec,
        );
        return;
      }
    }

    debugPrint('[CardAudioService] Media file not found for: "$trimmed"');
    if (token == _playbackEpoch) {
      _activeStartSec = null;
      _activeEndSec = null;
      _playingFilenameNotifier.value = null;
    }
  }

  /// Plays a direct [File] with error handling and state tracking.
  Future<void> playFile(
    File file, {
    String? filename,
    Duration? startPosition,
    int? endSec,
  }) {
    final token = ++_playbackEpoch;
    return _playSourceWithToken(
      DeviceFileSource(file.path),
      token: token,
      filename: filename ?? file.path,
      startPosition: startPosition,
      endSec: endSec,
    );
  }

  Future<void> _playSourceWithToken(
    Source source, {
    required int token,
    required String filename,
    Duration? startPosition,
    int? endSec,
  }) {
    return _enqueuePlayerOp(() async {
      if (token != _playbackEpoch) return;
      try {
        _isStartingPlayback = true;
        // Clear active state before stopping so async Platform stopped events
        // from the prior track cannot clear the newly started track's state.
        _activeStartSec = null;
        _activeEndSec = null;
        _playingFilenameNotifier.value = null;
        await _player.stop();
        if (token != _playbackEpoch) return;
        _activePlayingEpoch = token;
        _playingFilenameNotifier.value = filename;
        await _player.play(source, position: startPosition);
        if (token == _playbackEpoch) {
          _activeStartSec = startPosition?.inSeconds;
          _activeEndSec = endSec;
        }
      } catch (e, st) {
        debugPrint('[CardAudioService] Error playing "$filename": $e\n$st');
        ErrorLogger.instance.captureException(
          e,
          stackTrace: st,
          context: 'CardAudioService.playFile',
          severity: ErrorSeverity.warning,
        );
        if (token == _playbackEpoch) {
          _activeStartSec = null;
          _activeEndSec = null;
          _playingFilenameNotifier.value = null;
        }
      } finally {
        _isStartingPlayback = false;
      }
    });
  }

  /// Stops current playback if any is active and invalidates pending requests.
  Future<void> stop() {
    _playbackEpoch++;
    _activeStartSec = null;
    _activeEndSec = null;
    _playingFilenameNotifier.value = null;
    return _enqueuePlayerOp(() async {
      try {
        await _player.stop();
      } catch (e) {
        debugPrint('[CardAudioService] Error stopping audio: $e');
      }
    });
  }

  /// Release subscriptions and underlying audio player.
  void dispose() {
    _completeSubscription?.cancel();
    _stateSubscription?.cancel();
    _positionSubscription?.cancel();
    _player.dispose();
  }
}
