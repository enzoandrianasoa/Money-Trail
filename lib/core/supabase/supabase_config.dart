import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads Supabase credentials from `--dart-define` environment variables.
class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /// Auth options shared between runtime initialization and tests.
  /// Uses implicit flow so email confirmation links work across ports/browsers
  /// without requiring a PKCE code verifier in localStorage.
  static const authOptions = FlutterAuthClientOptions(
    authFlowType: AuthFlowType.implicit,
  );

  static Future<void> initializeIfConfigured() async {
    if (!isConfigured) return;
    await Supabase.initialize(
      url: url,
      publishableKey: anonKey,
      authOptions: authOptions,
    );
  }
}
