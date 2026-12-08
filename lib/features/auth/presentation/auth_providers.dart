import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/core/supabase/supabase_config.dart';
import 'package:gestiondepense/features/auth/data/supabase_auth_repository.dart';
import 'package:gestiondepense/features/auth/domain/auth_repository.dart';
import 'package:gestiondepense/features/auth/domain/auth_user.dart';

/// Provides the active [AuthRepository] (overridden in tests with an in-memory fake).
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!SupabaseConfig.isConfigured) {
    throw StateError(
      'Supabase non configuré. Lance avec --dart-define=SUPABASE_URL=... '
      'et --dart-define=SUPABASE_ANON_KEY=...',
    );
  }
  return SupabaseAuthRepository(sb.Supabase.instance.client);
});

/// Emits the current session immediately, then reacts to auth state changes.
final authStateProvider = StreamProvider<AuthUser?>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  yield repo.currentUser;
  yield* repo.watchAuthState();
});
