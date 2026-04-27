class EnvConfig {
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  static const String facebookAppId = String.fromEnvironment(
    'FACEBOOK_APP_ID',
    defaultValue: '',
  );

  static const String facebookClientToken = String.fromEnvironment(
    'FACEBOOK_CLIENT_TOKEN',
    defaultValue: '',
  );

  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String appleClientID = String.fromEnvironment(
    'APPLE_CLIENT_ID',
    defaultValue: '',
  );

  /// Apple Sign-In redirect URL used on Android (web-auth flow).
  ///
  /// Must point to YOUR backend endpoint that Apple's servers POST to after
  /// the user authorises. Example:
  ///   https://api-idx.asteron.tech/auth/apple/callback
  /// The URL must be registered as a "Return URL" in the Apple Developer
  /// portal under the Services ID that matches [appleClientID].
  ///
  /// BUG HISTORY: this field was previously named `appleUrl` and was wired
  /// to the `APPLE_KEY_ID` env var. APPLE_KEY_ID is the 10-char Apple
  /// signing-key id used by the BACKEND for signing JWTs — not a URL.
  /// Sign-in on Android failed because `Uri.parse('G28JKC92L6')` produced
  /// an invalid relative URI and Apple rejected the redirect.
  static const String appleRedirectUrl = String.fromEnvironment(
    'APPLE_REDIRECT_URL',
    defaultValue: '',
  );

  /// Apple signing key id. Backend-only state — exposed here only so CI /
  /// debug tooling can read it. DO NOT pass to the client Apple Sign-In
  /// SDK; it's not a URL.
  static const String appleKeyID = String.fromEnvironment(
    'APPLE_KEY_ID',
    defaultValue: '',
  );

  /// Critical values that must be set for the app to work correctly. Empty
  /// strings here mean the build was not passed `--dart-define-from-file=.env`.
  /// Missing values cause silent failures at feature-use time (e.g. Apple
  /// Sign-In, Google Sign-In, Maps); we prefer a loud, early failure instead.
  static const Map<String, String> _critical = {
    'APPLE_CLIENT_ID': appleClientID,
    'APPLE_REDIRECT_URL': appleRedirectUrl,
    'GOOGLE_CLIENT_ID': googleClientId,
    'GOOGLE_MAPS_API_KEY': googleMapsApiKey,
    'FACEBOOK_APP_ID': facebookAppId,
  };

  /// Call from `main()` BEFORE `runApp(...)`. If any critical env var is
  /// empty, prints a loud warning with the fix. In debug mode, throws to
  /// force the dev to notice.
  ///
  /// Triggered when a developer runs `flutter run` without
  /// `--dart-define-from-file=.env` — the IDE run configs and
  /// scripts/flutter-build.sh wrapper both pass it, but raw CLI commands
  /// don't.
  static void assertConfigured({bool throwOnMissing = false}) {
    final missing = _critical.entries
        .where((e) => e.value.isEmpty)
        .map((e) => e.key)
        .toList();

    if (missing.isEmpty) return;

    final banner = '━' * 68;
    final msg = StringBuffer()
      ..writeln('\n$banner')
      ..writeln('⚠  ENV CONFIG NOT LOADED — missing ${missing.length} keys:')
      ..writeln('   ${missing.join(", ")}')
      ..writeln('')
      ..writeln('The Flutter build did NOT receive --dart-define-from-file=.env.')
      ..writeln('Features depending on these env vars will silently fail:')
      ..writeln('  • Apple Sign-In (Android web flow)')
      ..writeln('  • Google Sign-In')
      ..writeln('  • Google Maps')
      ..writeln('  • Facebook Login')
      ..writeln('')
      ..writeln('Fix — run one of these instead of raw `flutter`:')
      ..writeln('  • IDE (Android Studio / IntelliJ / VS Code) — use the')
      ..writeln('    configured run ▶ button. The flag is pre-wired.')
      ..writeln('  • CLI: scripts/flutter-build.sh run')
      ..writeln('  • Raw flutter: flutter run --dart-define-from-file=.env')
      ..writeln('$banner\n');

    // Print to stderr-equivalent so it shows up in Xcode + logcat.
    // ignore: avoid_print
    print(msg.toString());

    if (throwOnMissing) {
      throw StateError('EnvConfig not loaded: missing ${missing.join(", ")}');
    }
  }
}
