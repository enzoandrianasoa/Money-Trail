import 'package:gestiondepense/features/auth/domain/auth_user.dart';

/// Authentication seam isolating Supabase Auth from the rest of the app.
abstract class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> watchAuthState();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  /// Creates an account and returns `true` if a session is immediately active,
  /// or `false` if email confirmation is required before signing in.
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> signOut();
}
