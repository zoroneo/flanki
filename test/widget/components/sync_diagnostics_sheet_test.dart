import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flanki/core/sync/circuit_breaker.dart';
import 'package:flanki/core/sync/sync_telemetry_service.dart';
import 'package:flanki/core/widgets/adaptive_modal.dart';
import 'package:flanki/features/sync/ui/widgets/sync_diagnostics_sheet.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';

void main() {
  setUp(() {
    SyncTelemetryService.instance.clear();
  });

  testWidgets('SyncDiagnosticsSheet renders header, KPIs, and empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ShadcnApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(child: SyncDiagnosticsSheet()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Title & Subtitle
    expect(find.text('Sync Diagnostics & Telemetry'), findsOneWidget);
    expect(find.text('Success Rate'), findsOneWidget);
    expect(find.text('Avg Latency'), findsOneWidget);
    expect(find.text('Data Transferred'), findsOneWidget);
    expect(find.text('Bandwidth Saved'), findsOneWidget);

    // Verify Circuit Breaker default state
    expect(find.text('Circuit Breaker'), findsOneWidget);
    expect(find.text('Healthy (Closed)'), findsOneWidget);

    // Verify empty state
    expect(find.text('No sync cycles recorded yet.'), findsOneWidget);
  });

  testWidgets('SyncDiagnosticsSheet displays sync history item when present', (
    tester,
  ) async {
    SyncTelemetryService.instance.recordCycle(
      durationMs: 145,
      isSuccess: true,
      pushedCount: 3,
      pulledCount: 1,
      circuitState: CircuitState.closed,
    );

    await tester.pumpWidget(
      const ProviderScope(
        child: ShadcnApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(child: SyncDiagnosticsSheet()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Should display log item
    expect(find.text('Pushed: 3 | Pulled: 1 | Media: 0'), findsOneWidget);
    expect(find.text('145ms'), findsOneWidget);
    expect(find.text('100.0%'), findsOneWidget);
  });

  testWidgets(
    'AdaptiveModal.show preserves dark-mode foreground text color',
    (tester) async {
      SyncTelemetryService.instance.recordCycle(
        durationMs: 315,
        isSuccess: true,
        pushedCount: 0,
        pulledCount: 8,
        circuitState: CircuitState.closed,
      );

      late BuildContext rootContext;
      await tester.pumpWidget(
        ProviderScope(
          child: ShadcnApp(
            theme: const ThemeData(colorScheme: ColorSchemes.lightZinc),
            darkTheme: const ThemeData(colorScheme: ColorSchemes.darkZinc),
            themeMode: ThemeMode.dark,
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              m.GlobalMaterialLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              child: Builder(
                builder: (context) {
                  rootContext = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      AdaptiveModal.show(
        context: rootContext,
        builder: (_, _) => const SyncDiagnosticsSheet(),
      );
      await tester.pumpAndSettle();

      for (final label in [
        'Sync Diagnostics & Telemetry',
        '100.0%',
        'Pushed: 0 | Pulled: 8 | Media: 0',
      ]) {
        final ctx = tester.element(find.text(label));
        final expectedForeground = Theme.of(ctx).colorScheme.foreground;
        final resolvedColor = DefaultTextStyle.of(ctx).style.color;
        expect(resolvedColor, expectedForeground, reason: label);
        expect(
          resolvedColor!.computeLuminance(),
          greaterThan(0.5),
          reason: label,
        );
      }

      // Nested m.Dialog inside wrapMaterialTheme must also keep foreground text.
      m.showDialog<void>(
        context: rootContext,
        builder: (ctx) => AdaptiveModal.wrapMaterialTheme(
          ctx,
          const m.Dialog(child: Text('Nested Material Dialog Text')),
        ),
      );
      await tester.pumpAndSettle();

      final dialogCtx = tester.element(find.text('Nested Material Dialog Text'));
      final dialogExpected = Theme.of(dialogCtx).colorScheme.foreground;
      final dialogColor = DefaultTextStyle.of(dialogCtx).style.color;
      expect(dialogColor, dialogExpected);
      expect(dialogColor!.computeLuminance(), greaterThan(0.5));
    },
  );
}
