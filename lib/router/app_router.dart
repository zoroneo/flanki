import '../core/logging/error_logger.dart';
import '../core/logging/error_severity.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/logging/breadcrumb_tracker.dart';
import '../core/logging/interaction_watcher.dart';
import '../features/grammar/models/grammar_models.dart';
import '../features/exam/models/exam_launch_config.dart';
import '../features/exam/models/exam_models.dart';
import '../features/exam/ui/exam_catalog_screen.dart';
import '../features/exam/ui/exam_taking_screen.dart';
import '../features/exam/ui/exam_result_screen.dart';
import '../features/exam/ui/wrong_notebook_screen.dart';
import '../features/sync/ui/anki_web_auth_screen.dart';
import '../features/browser/ui/card_browser_screen.dart';
import '../features/decks/ui/decks_screen.dart';
import '../features/editor/ui/note_editor_screen.dart';
import '../features/grammar/ui/grammar_catalog_screen.dart';
import '../features/grammar/ui/grammar_practice_screen.dart';
import '../features/grammar/ui/grammar_theory_screen.dart';
import '../features/settings/ui/licenses_screen.dart';
import '../features/settings/ui/privacy_policy_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/stats/ui/stats_screen.dart';
import '../features/study/ui/study_session_screen.dart';
import '../app/shell/adaptive_scaffold.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  const AppRoutes._();

  static const String decks = '/decks';
  static const String browser = '/browser';
  static const String grammar = '/grammar';
  static const String exams = '/exams';
  static const String stats = '/stats';
  static const String settings = '/settings';
  static const String auth = '/auth';
  static const String editor = '/editor';
  static const String licenses = '/licenses';
  static const String privacyPolicy = '/privacy-policy';
  static const String wrongNotebook = '/exams/wrong-notebook';

  static const String studyPattern = '/decks/:deckId/study';
  static const String grammarTheoryPattern = '/grammar/:unitId/theory';
  static const String grammarPracticePattern = '/grammar/:unitId/practice';
  static const String examTakingPattern = '/exams/:examId/taking';
  static const String examResultPattern = '/exams/:examId/result';

  static String study(String deckId) => '/decks/$deckId/study';
  static String grammarTheory(String unitId) => '/grammar/$unitId/theory';
  static String grammarPractice(
    String unitId, {
    String? mode,
    String? lessonId,
  }) {
    final query = <String, String>{
      if (mode != null && mode.isNotEmpty) 'mode': mode,
      if (lessonId != null && lessonId.isNotEmpty) 'lesson': lessonId,
    };
    final path = '/grammar/$unitId/practice';
    return query.isEmpty
        ? path
        : Uri(path: path, queryParameters: query).toString();
  }
  static String examTaking(String examId) => '/exams/$examId/taking';
  static String examResult(String examId) => '/exams/$examId/result';
}

abstract final class AppRouter {
  const AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: AppRouter.rootNavigatorKey,
    initialLocation: AppRoutes.decks,
    observers: [LoggingNavigatorObserver()],
    onException: (context, state, router) {
      ErrorLogger.instance.captureException(
        state.error ?? Exception('GoRouter routing error: ${state.uri}'),
        context: 'GoRouter: ${state.uri}',
        severity: ErrorSeverity.warning,
      );
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdaptiveScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.decks,
                name: 'decks',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: DecksScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.browser,
                name: 'browser',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: CardBrowserScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.grammar,
                name: 'grammar',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: GrammarCatalogScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.exams,
                name: 'exams',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: ExamCatalogScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                name: 'stats',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: StatsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: 'settings',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SettingsScreen()),
              ),
            ],
          ),
        ],
      ),
      // Top-level full screen routes (no bottom nav)
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.auth,
        name: 'auth',
        builder: (context, state) => const AnkiWebAuthScreen(),
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.editor,
        name: 'editor',
        builder: (context, state) => const NoteEditorScreen(),
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.licenses,
        name: 'licenses',
        builder: (context, state) => const LicensesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.privacyPolicy,
        name: 'privacy-policy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.studyPattern,
        name: 'study',
        builder: (context, state) {
          final deckId = state.pathParameters['deckId'] ?? 'default';
          return StudySessionScreen(deckId: deckId);
        },
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.grammarTheoryPattern,
        name: 'grammar-theory',
        builder: (context, state) {
          final unitId = state.pathParameters['unitId'] ?? '';
          return GrammarTheoryScreen(unitId: unitId);
        },
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.grammarPracticePattern,
        name: 'grammar-practice',
        builder: (context, state) {
          final unitId = state.pathParameters['unitId'] ?? '';
          final mode = GrammarPracticeMode.fromString(
            state.uri.queryParameters['mode'],
          );
          final lessonId = state.uri.queryParameters['lesson'];
          return GrammarPracticeScreen(
            unitId: unitId,
            mode: mode,
            lessonId: lessonId,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.wrongNotebook,
        name: 'wrong-notebook',
        builder: (context, state) => const WrongNotebookScreen(),
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.examTakingPattern,
        name: 'exam-taking',
        builder: (context, state) {
          final examId = state.pathParameters['examId'] ?? '';
          final drillQuestions = state.extra is List<ExamQuestionModel>
              ? state.extra! as List<ExamQuestionModel>
              : null;
          final launchConfig = state.extra is ExamLaunchConfig
              ? state.extra! as ExamLaunchConfig
              : null;
          return ExamTakingScreen(
            examId: examId,
            drillQuestions: drillQuestions,
            launchConfig: launchConfig,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: AppRouter.rootNavigatorKey,
        path: AppRoutes.examResultPattern,
        name: 'exam-result',
        builder: (context, state) {
          final examId = state.pathParameters['examId'] ?? '';
          final drillResult =
              state.extra
                  is ({
                    ExamSubmissionModel submission,
                    List<ExamQuestionModel> questions,
                  })
              ? state.extra!
                    as ({
                      ExamSubmissionModel submission,
                      List<ExamQuestionModel> questions,
                    })
              : null;
          return ExamResultScreen(examId: examId, drillResult: drillResult);
        },
      ),
    ],
  );
}

/// Observer that records navigation transitions to the circular breadcrumb buffer.
class LoggingNavigatorObserver extends NavigatorObserver {
  static String currentRouteName = 'root';

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final to =
        route.settings.name ?? route.settings.arguments?.toString() ?? 'route';
    final from =
        previousRoute?.settings.name ??
        previousRoute?.settings.arguments?.toString() ??
        'initial';
    currentRouteName = to;
    BreadcrumbTracker.instance.addNavigation(from, to);
    InteractionWatcher.instance.notifyNavigationOccurred();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    final from = route.settings.name ?? 'route';
    final to = previousRoute?.settings.name ?? 'previous';
    currentRouteName = to;
    BreadcrumbTracker.instance.addNavigation(from, to);
    InteractionWatcher.instance.notifyNavigationOccurred();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    final from = oldRoute?.settings.name ?? 'route';
    final to = newRoute?.settings.name ?? 'replacement';
    currentRouteName = to;
    BreadcrumbTracker.instance.addNavigation(from, to);
    InteractionWatcher.instance.notifyNavigationOccurred();
  }
}
