import 'dart:async';

import 'package:gestiondepense/features/auth/domain/auth_repository.dart';
import 'package:gestiondepense/features/auth/domain/auth_user.dart';

/// In-memory [AuthRepository] used at the external seam during tests.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    AuthUser? initialUser,
    Map<String, String>? registeredAccounts,
    this.nextError,
    this.requireEmailConfirmation = false,
  }) : _currentUser = initialUser,
       _accounts = {...?registeredAccounts};

  final Map<String, String> _accounts;
  final _controller = StreamController<AuthUser?>.broadcast();
  final bool requireEmailConfirmation;

  AuthUser? _currentUser;
  AuthFailure? nextError;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> watchAuthState() => _controller.stream;

  void _setUser(AuthUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  void emitError(Object error) {
    _controller.addError(error);
  }

  void _throwIfConfigured() {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    _throwIfConfigured();
    if (_accounts.containsKey(email)) {
      throw const AuthFailure('Un compte existe déjà avec cet email.');
    }
    _accounts[email] = password;
    if (requireEmailConfirmation) {
      return false;
    }
    _setUser(AuthUser(id: 'user-${_accounts.length}', email: email));
    return true;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _throwIfConfigured();
    if (_accounts[email] != password) {
      throw const AuthFailure('Email ou mot de passe incorrect.');
    }
    _setUser(AuthUser(id: 'user-$email', email: email));
  }

  @override
  Future<void> signInWithGoogle() async {
    _throwIfConfigured();
    _setUser(const AuthUser(id: 'google-user-1', email: 'etudiant@gmail.com'));
  }

  @override
  Future<void> signOut() async {
    _throwIfConfigured();
    _setUser(null);
  }

  void dispose() {
    _controller.close();
  }
}
