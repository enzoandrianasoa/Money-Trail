import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';

/// Main 3-tab navigation shell displayed once the student is authenticated.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;

    final pages = <Widget>[
      const _HomePlaceholderTab(),
      const _HistoryPlaceholderTab(),
      _SettingsTab(email: user?.email ?? ''),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Money Trail'),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Historique',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Budget & Réglages',
          ),
        ],
      ),
    );
  }
}

class _HomePlaceholderTab extends StatelessWidget {
  const _HomePlaceholderTab();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Accueil — Reste à vivre'),
    );
  }
}

class _HistoryPlaceholderTab extends StatelessWidget {
  const _HistoryPlaceholderTab();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Historique des dépenses'),
    );
  }
}

class _SettingsTab extends ConsumerWidget {
  const _SettingsTab({required this.email});

  final String email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (email.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Compte connecté'),
            subtitle: Text(email),
          ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          key: const Key('sign_out_button'),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}
