import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' as m;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/config/supabase_config.dart';
import 'core/localization/locale_notifier.dart';
import 'core/localization/shadcn_localizations_vi.dart';
import 'core/services/desktop_window_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_tokens.dart';
import 'core/theme/theme_notifier.dart';
import 'router/app_router.dart';
import 'app/lifecycle/app_lifecycle_manager.dart';

import 'core/database/database_service.dart';
import 'core/database/media_storage_service.dart';
import 'core/logging/error_logger.dart';
import 'core/logging/error_severity.dart';

import 'dart:isolate';

import 'core/logging/interaction_watcher.dart';
import 'core/logging/riverpod_error_observer.dart';
import 'core/services/card_audio_service.dart';
import 'core/storage/supabase_secure_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 0. Initialize production error logging and global crash interceptors
  await ErrorLogger.instance.init();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    final contextDesc = details.context?.toDescription() ?? '';
    final summaryDesc = details.summary.toDescription();
    ErrorLogger.instance.captureException(
      details.exception,
      stackTrace: details.stack,
      context: 'FlutterError [${details.library}]: $contextDesc'.trim(),
      extra: {'summary': summaryDesc, 'library': details.library},
      severity: ErrorSeverity.error,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    ErrorLogger.instance.captureException(
      error,
      stackTrace: stack,
      context: 'PlatformDispatcher.onError',
      fatal: true,
    );
    return true;
  };

  if (!kIsWeb) {
    final isolatePort = RawReceivePort((dynamic pair) {
      final isolateError = pair as List<dynamic>;
      final error = isolateError.first;
      final stack = isolateError.length > 1 && isolateError[1] != null
          ? StackTrace.fromString(isolateError[1].toString())
          : null;
      ErrorLogger.instance.captureException(
        error,
        stackTrace: stack,
        context: 'Isolate.uncaughtError',
        fatal: true,
      );
    });
    Isolate.current.addErrorListener(isolatePort.sendPort);
  }

  ErrorWidget.builder = (FlutterErrorDetails details) {
    ErrorLogger.instance.captureException(
      details.exception,
      stackTrace: details.stack,
      context: 'ErrorWidgetFallback: ${details.summary.toDescription()}',
      severity: ErrorSeverity.fatal,
      fatal: true,
    );
    unawaited(ErrorLogger.instance.flush());

    if (kReleaseMode) {
      return const m.Material(
        child: m.Center(
          child: m.Padding(
            padding: m.EdgeInsets.all(24.0),
            child: m.Text(
              AppConfig.defaultErrorFallbackMessage,
              textAlign: m.TextAlign.center,
              style: m.TextStyle(fontSize: 14, color: m.Colors.grey),
            ),
          ),
        ),
      );
    }
    return ErrorWidget(details.exception);
  };
  ResponsiveSizingConfig.instance.setCustomBreakpoints(
    const ScreenBreakpoints(
      desktop: AppConfig.desktopBreakpoint,
      tablet: AppConfig.tabletBreakpoint,
      watch: AppConfig.watchBreakpoint,
    ),
  );
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      <String>[AppConfig.appName],
      '''
MIT License

Copyright (c) 2026 ZoroNeo

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.''',
    );
  });
  // 1. Critical storage & local DB cache (fast ~10ms startup)
  await Future.wait([
    DatabaseService.instance.init(),
    MediaStorageService.instance.init(),
  ]);

  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.anonKey,
        authOptions: FlutterAuthClientOptions(
          localStorage: SupabaseSecureStorage(),
          authFlowType: AuthFlowType.pkce,
        ),
      );
      // Flush any queued error logs now that Supabase is ready
      unawaited(ErrorLogger.instance.flushOfflineLogs());
    } catch (e) {
      debugPrint('${AppConfig.logSupabaseInitFailedPrefix}$e');
    }
  }

  // 2. Render UI immediately to establish window focus and dismiss splash
  runApp(
    const ProviderScope(
      observers: [RiverpodErrorObserver()],
      child: FlankiApp(),
    ),
  );

  // 3. Initialize background / secondary platform services post-frame
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _AppBootstrap.initSecondaryServices();
  });
}

abstract final class _AppBootstrap {
  const _AppBootstrap._();

  static void initSecondaryServices() {
    CardAudioService.instance.init();
    if (DesktopWindowService.isDesktop) {
      DesktopWindowService.instance.init(
        onOpenStudy: () {
          AppRouter.rootNavigatorKey.currentContext?.go(AppRoutes.decks);
        },
      );
    }
    NotificationService.instance.init(
      onNotificationClick: (payload) async {
        if (DesktopWindowService.isDesktop) {
          await DesktopWindowService.instance.showAndFocus();
        }
        if (payload != null && payload.isNotEmpty) {
          AppRouter.rootNavigatorKey.currentContext?.go(payload);
        }
      },
    );
  }
}

class FlankiApp extends ConsumerWidget {
  const FlankiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final currentLocale = ref.watch(localeNotifierProvider);
    final themeMode = ref.watch(themeNotifierProvider);

    const baseTextStyle = TextStyle(
      fontFamily: AppTypography.fontFamilySans,
      height: AppTypography.lineHeightNormal,
      leadingDistribution: TextLeadingDistribution.even,
    );

    const monoTextStyle = TextStyle(
      fontFamily: AppTypography.fontFamilyMono,
      height: AppTypography.lineHeightNormal,
      leadingDistribution: TextLeadingDistribution.even,
    );

    final typography = const Typography.geist().copyWith(
      sans: () => baseTextStyle,
      mono: () => monoTextStyle,
      xSmall: () => baseTextStyle.copyWith(fontSize: AppTypography.xSmall),
      small: () => baseTextStyle.copyWith(fontSize: AppTypography.small),
      base: () => baseTextStyle.copyWith(fontSize: AppTypography.base),
      large: () => baseTextStyle.copyWith(fontSize: AppTypography.large),
      xLarge: () => baseTextStyle.copyWith(fontSize: AppTypography.xLarge),
      p: () => baseTextStyle.copyWith(fontSize: AppTypography.base),
      textSmall: () => baseTextStyle.copyWith(fontSize: AppTypography.small),
    );

    final lightColorScheme = ColorSchemes.lightZinc.copyWith(
      background: () => AppColors.lightBgPage,
      foreground: () => AppColors.lightInkPrimary,
      card: () => AppColors.lightBgCard,
      cardForeground: () => AppColors.lightInkPrimary,
      popover: () => AppColors.lightBgCard,
      popoverForeground: () => AppColors.lightInkPrimary,
      primary: () => AppColors.lightBrandPrimary,
      primaryForeground: () => AppColors.lightBrandInk,
      secondary: () => AppColors.lightBgSubtle,
      secondaryForeground: () => AppColors.lightInkPrimary,
      muted: () => AppColors.lightBgSubtle,
      mutedForeground: () => AppColors.lightInkMuted,
      accent: () => AppColors.lightBrandSoft,
      accentForeground: () => AppColors.lightInkPrimary,
      destructive: () => AppColorsExtension.lightRatingAgain,
      destructiveForeground: () => AppColors.lightBrandInk,
      border: () => AppColors.lightBorderHairline,
      input: () => AppColors.lightBorderHairline,
      ring: () => AppColors.lightBrandPrimary,
    );

    final darkColorScheme = ColorSchemes.darkZinc.copyWith(
      background: () => AppColors.darkBgPage,
      foreground: () => AppColors.darkInkPrimary,
      card: () => AppColors.darkBgCard,
      cardForeground: () => AppColors.darkInkPrimary,
      popover: () => AppColors.darkBgCard,
      popoverForeground: () => AppColors.darkInkPrimary,
      primary: () => AppColors.darkBrandPrimary,
      primaryForeground: () => AppColors.darkBrandInk,
      secondary: () => AppColors.darkBgSubtle,
      secondaryForeground: () => AppColors.darkInkPrimary,
      muted: () => AppColors.darkBgSubtle,
      mutedForeground: () => AppColors.darkInkMuted,
      accent: () => AppColors.darkBrandSoft,
      accentForeground: () => AppColors.darkInkPrimary,
      destructive: () => AppColorsExtension.darkRatingAgain,
      destructiveForeground: () => AppColors.darkBrandInk,
      border: () => AppColors.darkBorderHairline,
      input: () => AppColors.darkBorderHairline,
      ring: () => AppColors.darkBrandPrimary,
    );

    return ShadcnApp.router(
      title: AppConfig.displayAppName,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: currentLocale,
      themeMode: themeMode,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ShadcnLocalizationsViDelegate(),
        m.GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: lightColorScheme,
        radius: AppThemeValues.shadcnRadiusFactor,
        typography: typography,
      ),
      darkTheme: ThemeData(
        colorScheme: darkColorScheme,
        radius: AppThemeValues.shadcnRadiusFactor,
        typography: typography,
      ),
      builder: (context, child) => ComponentTheme<TextFieldTheme>(
        data: const TextFieldTheme(padding: AppThemeValues.textFieldPadding),
        child: ComponentTheme<PrimaryButtonTheme>(
          data: PrimaryButtonTheme(
            textStyle: (context, states, value) => value.copyWith(
              height: AppTypography.lineHeightTight,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
          child: ComponentTheme<OutlineButtonTheme>(
            data: OutlineButtonTheme(
              textStyle: (context, states, value) => value.copyWith(
                height: AppTypography.lineHeightTight,
                leadingDistribution: TextLeadingDistribution.even,
              ),
            ),
            child: ComponentTheme<GhostButtonTheme>(
              data: GhostButtonTheme(
                textStyle: (context, states, value) => value.copyWith(
                  height: AppTypography.lineHeightTight,
                  leadingDistribution: TextLeadingDistribution.even,
                ),
              ),
              child: ComponentTheme<ToastTheme>(
                data: const ToastTheme(
                  toastConstraints: BoxConstraints.tightFor(
                    width: AppDimensions.toastWidth,
                  ),
                ),
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: (event) {
                    InteractionWatcher.instance.onPointerDown(
                      event,
                      currentRoute: LoggingNavigatorObserver.currentRouteName,
                    );
                    final currentFocus = FocusManager.instance.primaryFocus;
                    if (currentFocus != null && currentFocus.hasFocus) {
                      final renderBox =
                          currentFocus.context?.findRenderObject()
                              as RenderBox?;
                      if (renderBox != null && renderBox.hasSize) {
                        final position = renderBox.localToGlobal(Offset.zero);
                        final bounds = position & renderBox.size;
                        if (!bounds.contains(event.position)) {
                          currentFocus.unfocus();
                        }
                      } else {
                        currentFocus.unfocus();
                      }
                    }
                  },
                  child: Builder(
                    builder: (context) {
                      final isDark =
                          Theme.of(context).brightness == Brightness.dark;
                      return AnnotatedRegion<SystemUiOverlayStyle>(
                        value:
                            (isDark
                                    ? SystemUiOverlayStyle.light
                                    : SystemUiOverlayStyle.dark)
                                .copyWith(
                                  statusBarColor: AppColors.transparent,
                                ),
                        child: m.Theme(
                          data: m.ThemeData(
                            extensions: [
                              isDark
                                  ? AppColorsExtension.dark
                                  : AppColorsExtension.light,
                            ],
                          ),
                          child: AppLifecycleManager(
                            child: child ?? const SizedBox.shrink(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
