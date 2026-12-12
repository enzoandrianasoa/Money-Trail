import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/features/auth/domain/auth_repository.dart';
import 'package:gestiondepense/features/auth/domain/auth_user.dart';

/// Supabase-backed implementation of [AuthRepository].
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final sb.SupabaseClient _client;

  AuthUser? _mapUser(sb.User? user) {
    if (user == null) return null;
    return AuthUser(id: user.id, email: user.email ?? '');
  }

  @override
  AuthUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<AuthUser?> watchAuthState() {
    return _client.auth.onAuthStateChange
        .map((event) => _mapUser(event.session?.user))
        .handleError((Object error, StackTrace stackTrace) {
          if (error is sb.AuthException) {
            throw AuthFailure(error.message);
          }
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } on sb.AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure('Impossible de se connecter. Vérifie ta connexion.');
    }
  }

  @override
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );
      return response.session != null;
    } on sb.AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure('Impossible de créer le compte. Vérifie ta connexion.');
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(sb.OAuthProvider.google);
    } on sb.AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure('Connexion Google impossible. Vérifie ta connexion.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on sb.AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure('Impossible de se déconnecter.');
    }
  }
}
