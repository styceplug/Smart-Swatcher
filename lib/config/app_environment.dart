import 'package:flutter/foundation.dart';

/// Runtime endpoints supplied with `--dart-define`.
///
/// Keeping the four endpoint roles separate lets deployments move uploads,
/// media, and realtime traffic without rebuilding request paths in the app.
class AppEnvironment {
  AppEnvironment._();

  static const String name = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static final String apiBaseUrl = _httpUrl(
    const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.smartswatcher.com',
    ),
    'API_BASE_URL',
  );

  static final String uploadBaseUrl = _httpUrl(
    const String.fromEnvironment('UPLOAD_BASE_URL'),
    'UPLOAD_BASE_URL',
    fallback: apiBaseUrl,
  );

  static final String mediaBaseUrl = _httpUrl(
    const String.fromEnvironment('MEDIA_BASE_URL'),
    'MEDIA_BASE_URL',
    fallback: apiBaseUrl,
  );

  static final String websocketBaseUrl = _websocketUrl(
    const String.fromEnvironment('WS_BASE_URL'),
    fallback: _socketUrlFor(apiBaseUrl),
  );

  // ─── Social sign-in ─────────────────────────────────────────────────────────
  //
  // The API trusts a token only if its audience is one of the client IDs listed
  // in GOOGLE_CLIENT_IDS / APPLE_CLIENT_IDS on the server, so these must match
  // what is configured there.

  /// iOS OAuth client ID from the Google Cloud console. Android resolves its
  /// own client from the registered signing certificate and needs nothing here.
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  /// The *Web* OAuth client ID. When set, it becomes the audience of the ID
  /// token on both platforms, which is why the server must trust it too.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Apple Services ID, used only for the Android web flow. Sign in with Apple
  /// on iOS runs natively against the bundle id and needs neither of these.
  static const String appleServicesId = String.fromEnvironment(
    'APPLE_SERVICES_ID',
  );

  /// Redirect URI registered against the Services ID above, for Android.
  static const String appleRedirectUri = String.fromEnvironment(
    'APPLE_REDIRECT_URI',
  );

  static bool get isGoogleSignInConfigured =>
      googleServerClientId.trim().isNotEmpty || googleIosClientId.trim().isNotEmpty;

  /// Apple on Android needs the Services ID web flow; without it the button
  /// would open a dead end, so callers hide it instead.
  static bool get isAppleAndroidConfigured =>
      appleServicesId.trim().isNotEmpty && appleRedirectUri.trim().isNotEmpty;

  static void validate() {
    apiBaseUrl;
    uploadBaseUrl;
    mediaBaseUrl;
    websocketBaseUrl;

    if (kReleaseMode && name == 'production') {
      for (final endpoint in [apiBaseUrl, uploadBaseUrl, mediaBaseUrl]) {
        if (Uri.parse(endpoint).scheme != 'https') {
          throw StateError('Production endpoints must use HTTPS: $endpoint');
        }
      }
      if (Uri.parse(websocketBaseUrl).scheme != 'wss') {
        throw StateError(
          'Production WS_BASE_URL must use WSS: $websocketBaseUrl',
        );
      }
    }
  }

  static String _httpUrl(String value, String variable, {String? fallback}) {
    final normalized = _withoutTrailingSlash(
      value.trim().isEmpty ? (fallback ?? '') : value.trim(),
    );
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw StateError('$variable must be an absolute HTTP(S) URL.');
    }
    return normalized;
  }

  static String _websocketUrl(String value, {required String fallback}) {
    final normalized = _withoutTrailingSlash(
      value.trim().isEmpty ? fallback : value.trim(),
    );
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'ws' && uri.scheme != 'wss')) {
      throw StateError('WS_BASE_URL must be an absolute WS(S) URL.');
    }
    return normalized;
  }

  static String _socketUrlFor(String httpUrl) {
    final uri = Uri.parse(httpUrl);
    return uri.replace(scheme: uri.scheme == 'https' ? 'wss' : 'ws').toString();
  }

  static String _withoutTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}
