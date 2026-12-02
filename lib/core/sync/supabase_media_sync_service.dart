import 'dart:async';

import 'package:crypto/crypto.dart';

import '../logging/error_severity.dart';
import '../logging/error_logger.dart';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../config/supabase_config.dart';
import '../database/database_service.dart';
import '../database/media_storage_service.dart';

/// Abstraction over Supabase Storage for mockability in tests.
abstract class SupabaseStorageBridge {
  Future<Uint8List> download(String path);
  Future<void> uploadBinary(String path, Uint8List data, {String? contentType});
  Future<void> remove(List<String> paths);
}

class DefaultSupabaseStorageBridge implements SupabaseStorageBridge {
  final SupabaseClient _client;
  final String _bucket;

  DefaultSupabaseStorageBridge(this._client, {String? bucket})
    : _bucket = bucket ?? SupabaseConfig.userMediaBucket;

  StorageFileApi get _storage => _client.storage.from(_bucket);

  @override
  Future<Uint8List> download(String path) {
    return _storage.download(path);
  }

  @override
  Future<void> uploadBinary(
    String path,
    Uint8List data, {
    String? contentType,
  }) async {
    await _storage.uploadBinary(
      path,
      data,
      fileOptions: FileOptions(
        upsert: true,
        contentType: contentType ?? SupabaseConfig.defaultBinaryContentType,
      ),
    );
  }

  @override
  Future<void> remove(List<String> paths) async {
    await _storage.remove(paths);
  }
}

/// Result of a binary media sync execution.
class MediaTransferSummary {
  final int uploadedCount;
  final int downloadedCount;
  final int failedCount;

  const MediaTransferSummary({
    this.uploadedCount = 0,
    this.downloadedCount = 0,
    this.failedCount = 0,
  });

  bool get hasActivity => uploadedCount > 0 || downloadedCount > 0;
}

/// Service managing binary upload and download of flashcard media assets (images, audio)
/// with Supabase Storage bucket (`flanki_media`).
class SupabaseMediaSyncService {
  final SupabaseStorageBridge _storage;
  final DatabaseService _dbService;
  final MediaStorageService _mediaStorage;
  final String? Function()? _userIdProvider;
  final int maxConcurrent;

  static const String _logTag = '[MediaSync]';

  SupabaseMediaSyncService({
    SupabaseStorageBridge? storageBridge,
    SupabaseClient? client,
    DatabaseService? dbService,
    MediaStorageService? mediaStorage,
    String? Function()? userIdProvider,
    int? maxConcurrent,
  }) : _storage =
           storageBridge ??
           DefaultSupabaseStorageBridge(client ?? _getSupabaseClientSafe()),
       _dbService = dbService ?? DatabaseService.instance,
       _mediaStorage = mediaStorage ?? MediaStorageService.instance,
       _userIdProvider =
           userIdProvider ??
           (() {
             try {
               return Supabase.instance.client.auth.currentUser?.id;
             } catch (_) {
               return null;
             }
           }),
       maxConcurrent = maxConcurrent ?? AppConfig.syncMediaMaxConcurrent;

  static SupabaseClient _getSupabaseClientSafe() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return SupabaseClient(
        SupabaseConfig.mockUrl,
        SupabaseConfig.mockAnonKey,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
    }
  }

  String? get currentUserId => _userIdProvider?.call();

  /// Uploads all pending local media files to Supabase Storage in paginated batches.
  Future<int> uploadPendingMedia({
    String? userId,
    void Function(int done, int total)? onProgress,
    int batchSize = 50,
  }) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return 0;

    final attempted = <String>{};
    int uploaded = 0;
    int processed = 0;

    while (true) {
      final rawBatch = await _dbService.getPendingUploadMedia(limit: batchSize);
      final pending = rawBatch
          .where((item) => attempted.add(item.filename))
          .toList();
      if (pending.isEmpty) break;

      final totalEstimate =
          processed + pending.length + (rawBatch.length >= batchSize ? 1 : 0);

      for (int i = 0; i < pending.length; i += maxConcurrent) {
        final chunk = pending.skip(i).take(maxConcurrent).toList();
        final results = await Future.wait(
          chunk.map((item) async {
            final file = _mediaStorage.resolveMediaFile(item.filename);

            if (file != null && file.existsSync()) {
              try {
                final bytes = await file.readAsBytes();
                final storagePath = '$uid/${item.filename}';

                await _storage.uploadBinary(
                  storagePath,
                  bytes,
                  contentType: item.mimeType.isNotEmpty
                      ? item.mimeType
                      : SupabaseConfig.defaultBinaryContentType,
                );
                await _dbService.markMediaUploaded(item.filename);
                return true;
              } catch (e, st) {
                debugPrint('$_logTag Failed to upload ${item.filename}: $e');
                ErrorLogger.instance.captureException(
                  e,
                  stackTrace: st,
                  context: 'SupabaseMediaSyncService: upload ${item.filename}',
                  severity: ErrorSeverity.warning,
                );
              }
            }
            return false;
          }),
        );

        for (final success in results) {
          if (success) uploaded++;
          processed++;
          onProgress?.call(
            processed,
            rawBatch.length < batchSize && processed >= pending.length
                ? processed
                : totalEstimate,
          );
        }
      }

      if (rawBatch.length < batchSize) break;
    }

    return uploaded;
  }

  /// Downloads media files that exist in the remote registry but are missing locally
  /// or whose local SHA-256 hash does not match the remote manifest.
  Future<int> downloadMissingMedia({
    String? userId,
    void Function(int done, int total)? onProgress,
  }) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return 0;

    final allMedia = await _dbService.getAllUserMedia();
    final missing = <dynamic>[];
    for (final item in allMedia) {
      final file = _mediaStorage.resolveMediaFile(item.filename);
      if (file == null || !file.existsSync() || file.lengthSync() == 0) {
        missing.add(item);
        continue;
      }
      if (item.hashSha256.isNotEmpty) {
        try {
          final localBytes = await file.readAsBytes();
          final localHash = sha256.convert(localBytes).toString();
          if (localHash != item.hashSha256) {
            missing.add(item);
          }
        } catch (_) {
          missing.add(item);
        }
      }
    }

    if (missing.isEmpty) return 0;

    int downloaded = 0;
    int processed = 0;

    for (int i = 0; i < missing.length; i += maxConcurrent) {
      final chunk = missing.skip(i).take(maxConcurrent).toList();
      final results = await Future.wait(
        chunk.map((item) async {
          final storagePath = '$uid/${item.filename}';

          try {
            final bytes = await _storage.download(storagePath);
            if (bytes.isNotEmpty) {
              await _mediaStorage.saveMediaFile(item.filename, bytes);
              return true;
            }
          } catch (e, st) {
            debugPrint('$_logTag Failed to download ${item.filename}: $e');
            ErrorLogger.instance.captureException(
              e,
              stackTrace: st,
              context: 'SupabaseMediaSyncService: download ${item.filename}',
              severity: ErrorSeverity.warning,
            );
          }
          return false;
        }),
      );

      for (final success in results) {
        if (success) downloaded++;
        processed++;
        onProgress?.call(processed, missing.length);
      }
    }

    return downloaded;
  }

  /// Cleans up soft-deleted media files from local disk and remote storage bucket.
  Future<int> cleanupDeletedMedia({String? userId}) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return 0;

    final deleted = await _dbService.getDeletedUserMedia();
    if (deleted.isEmpty) return 0;

    int cleaned = 0;
    for (final item in deleted) {
      await _mediaStorage.deleteMediaFile(item.filename);
      if (item.isUploaded) {
        try {
          await _storage.remove(['$uid/${item.filename}']);
          await _dbService.markMediaRemoteRemoved(item.filename);
          cleaned++;
        } catch (e, st) {
          debugPrint('$_logTag Failed to remove ${item.filename}: $e');
          ErrorLogger.instance.captureException(
            e,
            stackTrace: st,
            context: 'SupabaseMediaSyncService: remove ${item.filename}',
            severity: ErrorSeverity.warning,
          );
        }
      }
    }
    return cleaned;
  }

  /// Executes a full two-way binary media sync: Uploads pending -> Downloads missing -> Cleans up deleted.
  Future<MediaTransferSummary> syncMedia({
    String? userId,
    void Function(int completed, int total)? onProgress,
  }) async {
    final uid = userId ?? currentUserId;
    if (uid == null) {
      return const MediaTransferSummary();
    }

    final uploaded = await uploadPendingMedia(userId: uid);
    final downloaded = await downloadMissingMedia(userId: uid);
    await cleanupDeletedMedia(userId: uid);

    return MediaTransferSummary(
      uploadedCount: uploaded,
      downloadedCount: downloaded,
    );
  }
}
