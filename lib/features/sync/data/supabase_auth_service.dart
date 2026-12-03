import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/logging/error_logger.dart';
import '../../../core/logging/error_severity.dart';

/// Service managing Supabase authentication sessions, sign-in, sign-up, and sign-out.
class SupabaseAuthService {
  final SupabaseClient? _client;
  HttpServer? _oauthLoopbackServer;

  SupabaseAuthService({SupabaseClient? client})
    : _client = client ?? _getSupabaseClientSafe();

  static SupabaseClient? _getSupabaseClientSafe() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Returns current authenticated user or null.
  User? get currentUser => _client?.auth.currentUser;

  /// Returns true if a session is currently active.
  bool get isAuthenticated => currentUser != null;

  /// Emits whenever the user authentication state changes (signed in, signed out, token refreshed).
  Stream<AuthState> get authStateChanges =>
      _client?.auth.onAuthStateChange ?? const Stream.empty();

  /// Returns the current active session or null.
  Session? get currentSession => _client?.auth.currentSession;

  /// Returns the current JWT access token or null.
  String? get accessToken => currentSession?.accessToken;

  /// Initiates OAuth PKCE sign-in flow for the given [provider] (e.g. Google, Apple).
  /// On desktop platforms, spins up a temporary loopback HTTP server so the
  /// browser redirect returns directly to the app without needing a custom OS
  /// URI scheme registration.
  Future<bool> signInWithOAuth(
    OAuthProvider provider, {
    String? redirectTo,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(SupabaseConfig.errSupabaseNotInitialized);
    }

    final isDesktop =
        !kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

    if (isDesktop && redirectTo == null) {
      await _closeOAuthServer();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      _oauthLoopbackServer = server;
      final callbackUrl = 'http://127.0.0.1:${server.port}/auth/callback';

      unawaited(_listenForOAuthCallback(server, client));

      final launched = await client.auth.signInWithOAuth(
        provider,
        redirectTo: callbackUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await _closeOAuthServer();
      }
      return launched;
    }

    return client.auth.signInWithOAuth(
      provider,
      redirectTo: redirectTo ?? SupabaseConfig.authCallbackUrl,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  Future<void> _listenForOAuthCallback(
    HttpServer server,
    SupabaseClient client,
  ) async {
    try {
      await for (final request in server.timeout(const Duration(minutes: 3))) {
        if (request.uri.path == '/favicon.ico') {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
          continue;
        }

        final hasError = request.uri.queryParameters.containsKey('error');
        request.response.statusCode = HttpStatus.ok;
        request.response.headers.contentType = ContentType.html;
        request.response.write(
          hasError ? _oauthErrorHtml : _oauthSuccessHtml,
        );
        await request.response.close();

        if (!hasError) {
          await client.auth.getSessionFromUrl(request.requestedUri);
        }
        break;
      }
    } on TimeoutException {
      // Timed out waiting for user to complete OAuth in browser.
    } catch (e, st) {
      ErrorLogger.instance.captureException(
        e,
        stackTrace: st,
        context: 'SupabaseAuthService._listenForOAuthCallback',
        severity: ErrorSeverity.warning,
      );
    } finally {
      await _closeOAuthServer();
    }
  }

  Future<void> _closeOAuthServer() async {
    final server = _oauthLoopbackServer;
    _oauthLoopbackServer = null;
    if (server != null) {
      try {
        await server.close(force: true);
      } catch (_) {}
    }
  }

  static const String _oauthSuccessHtml = '''
<!doctype html>
<html>
<head><meta charset="utf-8"><title>Flanki</title></head>
<body style="font-family:system-ui,sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0;background:#fcfcfd;color:#14151b;">
  <div style="text-align:center;padding:24px;">
    <h2 style="margin:0 0 8px;">Sign in complete</h2>
    <p style="margin:0;color:#5e616e;">You can close this tab and return to Flanki.</p>
  </div>
</body>
</html>
''';

  static const String _oauthErrorHtml = '''
<!doctype html>
<html>
<head><meta charset="utf-8"><title>Flanki</title></head>
<body style="font-family:system-ui,sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0;background:#fcfcfd;color:#14151b;">
  <div style="text-align:center;padding:24px;">
    <h2 style="margin:0 0 8px;">Sign in cancelled or failed</h2>
    <p style="margin:0;color:#5e616e;">Please close this tab and try again in Flanki.</p>
  </div>
</body>
</html>
''';

  /// Signs up with email and password.
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(SupabaseConfig.errSupabaseNotInitialized);
    }
    return client.auth.signUp(email: email.trim(), password: password);
  }

  /// Signs in with email and password.
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(SupabaseConfig.errSupabaseNotInitialized);
    }
    return client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Refreshes the active session token.
  Future<AuthResponse> refreshSession() async {
    final client = _client;
    if (client == null) {
      throw StateError(SupabaseConfig.errSupabaseNotInitialized);
    }
    return client.auth.refreshSession();
  }

  /// Signs out and clears local session tokens.
  Future<void> signOut() async {
    await _client?.auth.signOut();
  }
}
