import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/features/sync/data/anki_web_config.dart';
import 'package:flanki/features/sync/data/anki_web_sync_service.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:flanki/features/sync/ui/anki_web_auth_sheet.dart';
import 'package:flanki/features/sync/ui/widgets/sync_conflict_dialog.dart';
import 'package:flanki/features/sync/ui/sync_flow_coordinator.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

class MockHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;
  MockHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

Dio createMockDio(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio();
  dio.httpClientAdapter = MockHttpAdapter(handler);
  return dio;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnkiWebSyncService - checkSyncStatus & Conflict Detection', () {
    test(
      'detects conflict when serverMod > lastSync and hasLocalChanges is true',
      () async {
        final lastSync = DateTime.utc(2026, 9, 1, 10, 0, 0);
        final serverModSeconds =
            DateTime.utc(2026, 9, 2, 12, 0, 0).millisecondsSinceEpoch ~/ 1000;

        final dio = createMockDio((options) async {
          if (options.path.endsWith('/sync/meta')) {
            return ResponseBody.fromString(
              jsonEncode({'mod': serverModSeconds, 'usn': 120, 'msg': ''}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString('Not Found', 404);
        });

        final service = AnkiWebSyncService(
          dio: dio,
          config: const AnkiWebConfig(syncHost: 'https://sync.ankiweb.net'),
        );

        final result = await service.checkSyncStatus(
          hostKey: 'test_key',
          lastSyncTime: lastSync,
          hasLocalChanges: true,
        );

        expect(result.action, equals(SyncActionRequired.conflict));
        expect(result.hasLocalChanges, isTrue);
        expect(result.serverMod, isNotNull);
        expect(result.serverMod!.isAfter(lastSync), isTrue);
      },
    );

    test('recommends download when serverMod > lastSync and hasLocalChanges is false', () async {
      final lastSync = DateTime.utc(2026, 9, 1, 10, 0, 0);
      final serverModSeconds =
          DateTime.utc(2026, 9, 2, 12, 0, 0).millisecondsSinceEpoch ~/ 1000;

      final dio = createMockDio((options) async {
        if (options.path.endsWith('/sync/meta')) {
          return ResponseBody.fromString(
            jsonEncode({'mod': serverModSeconds, 'usn': 120, 'msg': ''}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('Not Found', 404);
      });

      final service = AnkiWebSyncService(
        dio: dio,
        config: const AnkiWebConfig(syncHost: 'https://sync.ankiweb.net'),
      );

      final result = await service.checkSyncStatus(
        hostKey: 'test_key',
        lastSyncTime: lastSync,
        hasLocalChanges: false,
      );

      expect(result.action, equals(SyncActionRequired.download));
    });

    test('recommends upload when server has no newer changes but local has changes', () async {
      final lastSync = DateTime.utc(2026, 9, 5, 10, 0, 0);
      final serverModSeconds =
          DateTime.utc(2026, 9, 5, 10, 0, 0).millisecondsSinceEpoch ~/ 1000;

      final dio = createMockDio((options) async {
        if (options.path.endsWith('/sync/meta')) {
          return ResponseBody.fromString(
            jsonEncode({'mod': serverModSeconds, 'usn': 120, 'msg': ''}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('Not Found', 404);
      });

      final service = AnkiWebSyncService(
        dio: dio,
        config: const AnkiWebConfig(syncHost: 'https://sync.ankiweb.net'),
      );

      final result = await service.checkSyncStatus(
        hostKey: 'test_key',
        lastSyncTime: lastSync,
        hasLocalChanges: true,
      );

      expect(result.action, equals(SyncActionRequired.upload));
    });

    test(
      'reports noChange when neither local nor server has changes',
      () async {
        final lastSync = DateTime.utc(2026, 9, 5, 10, 0, 0);
        final serverModSeconds =
            DateTime.utc(2026, 9, 5, 10, 0, 0).millisecondsSinceEpoch ~/ 1000;

        final dio = createMockDio((options) async {
          if (options.path.endsWith('/sync/meta')) {
            return ResponseBody.fromString(
              jsonEncode({'mod': serverModSeconds, 'usn': 120, 'msg': ''}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString('Not Found', 404);
        });

        final service = AnkiWebSyncService(
          dio: dio,
          config: const AnkiWebConfig(syncHost: 'https://sync.ankiweb.net'),
        );

        final result = await service.checkSyncStatus(
          hostKey: 'test_key',
          lastSyncTime: lastSync,
          hasLocalChanges: false,
        );

        expect(result.action, equals(SyncActionRequired.noChange));
      },
    );
  });

  group('AnkiWebSyncService - uploadCollection', () {
    test('sends binary collection to /sync/upload successfully', () async {
      final dummyDb = Uint8List.fromList([
        0x53,
        0x51,
        0x4C,
        0x69,
        0x74,
        0x65,
      ]); // "SQLite"

      final dio = createMockDio((options) async {
        if (options.path.endsWith('/sync/upload')) {
          expect(options.method, equals('POST'));
          return ResponseBody.fromString('OK', 200);
        }
        return ResponseBody.fromString('Not Found', 404);
      });

      final service = AnkiWebSyncService(
        dio: dio,
        config: const AnkiWebConfig(syncHost: 'https://sync.ankiweb.net'),
      );

      final result = await service.uploadCollection(
        hostKey: 'test_host_key',
        dbBytes: dummyDb,
      );

      expect(result.success, isTrue);
      expect(
        result.message,
        anyOf(contains('lên AnkiWeb Cloud'), contains('AnkiWeb Cloud')),
      );
    });

    test('handles upload error gracefully', () async {
      final dummyDb = Uint8List.fromList([1, 2, 3, 4]);

      final dio = createMockDio((options) async {
        if (options.path.endsWith('/sync/upload')) {
          return ResponseBody.fromString('server error: corrupt database', 500);
        }
        return ResponseBody.fromString('Not Found', 404);
      });

      final service = AnkiWebSyncService(
        dio: dio,
        config: const AnkiWebConfig(syncHost: 'https://sync.ankiweb.net'),
      );

      final result = await service.uploadCollection(
        hostKey: 'test_host_key',
        dbBytes: dummyDb,
      );

      expect(result.success, isFalse);
      expect(result.message, contains('500'));
    });
  });

  group('SyncConflictDialog Widget Tests', () {
    testWidgets(
      'renders mobile bottom sheet without overflow when width < 600',
      (tester) async {
        tester.view.physicalSize = const Size(394, 853);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SyncConflictChoice? chosen;

        await tester.pumpWidget(
          ShadcnApp(
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              m.GlobalMaterialLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                return m.Scaffold(
                  body: Center(
                    child: m.ElevatedButton(
                      onPressed: () async {
                        chosen = await SyncConflictDialog.show(
                          context,
                          localLastSync: DateTime(2026, 9, 7, 17, 3),
                          serverMod: DateTime(2026, 9, 8, 8, 56),
                        );
                      },
                      child: const Text('Open'),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(SyncConflictDialog), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsAtLeast(1));

        // Scroll to cancel button if needed and tap
        await tester.ensureVisible(find.byType(OutlineButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(OutlineButton));
        await tester.pumpAndSettle();

        expect(find.byType(SyncConflictDialog), findsNothing);
        expect(chosen, isNull);
      },
    );

    testWidgets('renders desktop dialog properly when width >= 600', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SyncConflictChoice? chosen;

      await tester.pumpWidget(
        ShadcnApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            m.GlobalMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return m.Scaffold(
                body: Center(
                  child: m.ElevatedButton(
                    onPressed: () async {
                      chosen = await SyncConflictDialog.show(
                        context,
                        localLastSync: DateTime(2026, 9, 7, 17, 3),
                        serverMod: DateTime(2026, 9, 8, 8, 56),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(SyncConflictDialog), findsOneWidget);
      expect(find.byType(ModalContainer), findsOneWidget);

      // Scroll to cancel button if needed and tap
      await tester.ensureVisible(find.byType(OutlineButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(OutlineButton));
      await tester.pumpAndSettle();

      expect(find.byType(SyncConflictDialog), findsNothing);
      expect(chosen, isNull);
    });

    testWidgets('tapping smart merge option returns SyncConflictChoice.merge', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SyncConflictChoice? chosen;

      await tester.pumpWidget(
        ShadcnApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            m.GlobalMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return m.Scaffold(
                body: Center(
                  child: m.ElevatedButton(
                    onPressed: () async {
                      chosen = await SyncConflictDialog.show(
                        context,
                        localLastSync: DateTime(2026, 9, 7, 17, 3),
                        serverMod: DateTime(2026, 9, 8, 8, 56),
                      );
                    },
                    child: const Text('Open Dialog'),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(SyncConflictDialog), findsOneWidget);

      // Tap the smart merge option card
      await tester.tap(find.byIcon(LucideIcons.gitMerge));
      await tester.pumpAndSettle();

      expect(find.byType(SyncConflictDialog), findsNothing);
      expect(chosen, equals(SyncConflictChoice.merge));
    });
  });

  group('SyncFlowCoordinator Tests', () {
    testWidgets(
      'cancels flow gracefully when user dismisses unauthenticated auth sheet',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: ShadcnApp(
              localizationsDelegates: [
                ...AppLocalizations.localizationsDelegates,
                m.GlobalMaterialLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Consumer(
                builder: (context, ref, _) {
                  final l10n = AppLocalizations.of(context)!;
                  return m.Scaffold(
                    body: Center(
                      child: m.ElevatedButton(
                        onPressed: () async {
                          final isSyncing = ValueNotifier<bool>(false);
                          final result = await SyncFlowCoordinator.runSyncFlow(
                            context: context,
                            ref: ref,
                            l10n: l10n,
                            isSyncing: isSyncing,
                          );
                          expect(result, isFalse);
                          expect(isSyncing.value, isFalse);
                        },
                        child: const Text('Start Sync'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Start Sync'));
        await tester.pumpAndSettle();

        // Auth sheet opens when not authenticated
        expect(find.byType(AnkiWebAuthSheet), findsOneWidget);

        // Close / cancel the sheet
        m.Navigator.of(tester.element(find.byType(AnkiWebAuthSheet)))
            .pop(false);
        await tester.pumpAndSettle();

        expect(find.byType(AnkiWebAuthSheet), findsNothing);
      },
    );
  });
}
