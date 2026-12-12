import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/features/auth/domain/auth_user.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/auth/presentation/auth_screen.dart';
import 'package:gestiondepense/features/shell/presentation/app_shell.dart';

/// Root application widget routing between [AuthScreen] and [AppShell].
class MoneyTrailApp extends StatelessWidget {
  const MoneyTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Money Trail',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B6B4F)),
        useMaterial3: true,
      ),
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => AuthScreen(
        key: ValueKey(error),
        initialError: error is AuthFailure ? error.message : error.toString(),
      ),
      data: (user) => user == null ? const AuthScreen() : const AppShell(),
    );
  }
}
