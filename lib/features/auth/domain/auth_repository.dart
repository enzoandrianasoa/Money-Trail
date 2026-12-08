import 'package:gestiondepense/features/auth/domain/auth_user.dart';

/// Authentication seam isolating Supabase Auth from the rest of the app.
abstract class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> watchAuthState();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> signOut();
}
