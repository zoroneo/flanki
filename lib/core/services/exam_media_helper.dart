import 'dart:io';

import 'package:dio/dio.dart';

import '../config/supabase_config.dart';
import '../database/media_storage_service.dart';
import '../models/exam_models.dart';

/// Shared helper to resolve local-cached or Supabase CDN URLs for exam media.
abstract final class ExamMediaHelper {
  static final RegExp _mdImgRegex = RegExp(
    r'!\[[^\]]*\]\(([^)]+\.(?:webp|png|jpg|jpeg|gif))\)',
    caseSensitive: false,
  );

  /// Whether [keyOrUrl] points to a local Flutter bundled asset (`assets/...`).
  static bool isBundledAsset(String? keyOrUrl) {
    if (keyOrUrl == null) return false;
    return keyOrUrl.trim().startsWith('assets/');
  }

  /// Converts a Flutter asset key (`assets/foo/bar.mp3`) into the relative path
  /// expected by `audioplayers`' `AssetSource` (`foo/bar.mp3`).
  static String toAssetSourcePath(String assetKey) {
    final trimmed = assetKey.trim();
    return trimmed.startsWith('assets/') ? trimmed.substring(7) : trimmed;
  }

  /// Flattens a storage key (e.g. `toeic/ets2024/audio/test_01.mp3`) into a
  /// collision-free local filename (`toeic_ets2024_audio_test_01.mp3`).
  static String localCacheFilename(String keyOrUrl) {
    final trimmed = keyOrUrl.trim();
    if (trimmed.startsWith(SupabaseConfig.schemeHttp) ||
        trimmed.startsWith(SupabaseConfig.schemeHttps)) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null && uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.join('_');
      }
    }
    return trimmed.replaceAll('/', '_').replaceAll('\\', '_');
  }

  /// Returns a cached local [File] if previously downloaded offline.
  static File? resolveCachedFile(String? keyOrUrl) {
    if (keyOrUrl == null || keyOrUrl.trim().isEmpty) return null;
    final flat = localCacheFilename(keyOrUrl);
    return MediaStorageService.instance.resolveMediaFile(flat) ??
        MediaStorageService.instance.resolveMediaFile(keyOrUrl);
  }

  /// Resolves a storage key or full URL into an HTTP(S) Supabase CDN URL.
  static String resolvePublicUrl(String keyOrUrl) {
    final trimmed = keyOrUrl.trim();
    if (trimmed.startsWith(SupabaseConfig.schemeHttp) ||
        trimmed.startsWith(SupabaseConfig.schemeHttps)) {
      return trimmed;
    }
    final cleanKey = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    final base = SupabaseConfig.url.endsWith('/')
        ? SupabaseConfig.url.substring(0, SupabaseConfig.url.length - 1)
        : SupabaseConfig.url;
    return '$base/storage/v1/object/public/${SupabaseConfig.mediaBucket}/$cleanKey';
  }

  /// Extracts all unique audio & image keys referenced by an exam's questions.
  static Set<String> extractMediaKeys(List<ExamQuestionModel> questions) {
    final keys = <String>{};
    for (final q in questions) {
      if (q.audioUrl != null && q.audioUrl!.trim().isNotEmpty) {
        keys.add(q.audioUrl!.trim());
      }
      if (q.imageUrl != null && q.imageUrl!.trim().isNotEmpty) {
        keys.add(q.imageUrl!.trim());
      }
      for (final text in [q.questionText, q.contextPassage ?? '']) {
        for (final m in _mdImgRegex.allMatches(text)) {
          final raw = m.group(1)?.trim() ?? '';
          if (raw.isNotEmpty) keys.add(raw);
        }
      }
    }
    return keys;
  }

  /// Best-effort download & local cache for remote [keys] (ignores bundled assets).
  static Future<void> cacheMediaKeys(Iterable<String> keys) async {
    final pending = keys
        .map((k) => k.trim())
        .where(
          (k) =>
              k.isNotEmpty &&
              !isBundledAsset(k) &&
              resolveCachedFile(k) == null,
        )
        .toSet()
        .toList();
    if (pending.isEmpty) return;

    final dio = Dio();
    try {
      const batchSize = SupabaseConfig.defaultMediaConcurrentTransfers;
      for (var i = 0; i < pending.length; i += batchSize) {
        final batch = pending.sublist(
          i,
          (i + batchSize).clamp(0, pending.length),
        );
        await Future.wait(
          batch.map((key) async {
            if (resolveCachedFile(key) != null) return;
            try {
              final url = resolvePublicUrl(key);
              final resp = await dio.get<List<int>>(
                url,
                options: Options(responseType: ResponseType.bytes),
              );
              final bytes = resp.data;
              if (bytes != null && bytes.isNotEmpty) {
                await MediaStorageService.instance.saveMediaFile(
                  localCacheFilename(key),
                  bytes,
                );
              }
            } catch (_) {
              // Best-effort offline cache; UI streams from CDN on fallback
            }
          }),
        );
      }
    } finally {
      dio.close();
    }
  }
}
