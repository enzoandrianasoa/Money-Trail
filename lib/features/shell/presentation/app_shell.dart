import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/core/branding/money_trail_logo.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/budget/presentation/home_tab.dart';
import 'package:gestiondepense/features/budget/presentation/settings_tab.dart';
import 'package:gestiondepense/features/expenses/presentation/history_tab.dart';
import 'package:gestiondepense/features/expenses/presentation/quick_expense_sheet.dart';

/// Main 3-tab navigation shell displayed once the student is authenticated.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(cycleRefreshProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final currentBudget = ref.watch(currentCycleBudgetProvider).value;

    final pages = <Widget>[
      const HomeTab(),
      const HistoryTab(),
      SettingsTab(email: user?.email ?? ''),
    ];

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 16,
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: const MoneyTrailBrandLockup(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0 && currentBudget != null
          ? FloatingActionButton(
              key: const Key('add_expense_fab'),
              tooltip: 'Ajouter une dépense',
              onPressed: () => showQuickExpenseSheet(context),
              child: const Icon(Icons.add),
            )
          : null,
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
