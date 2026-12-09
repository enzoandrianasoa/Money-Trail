import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/presentation/categories_section.dart';
import 'package:gestiondepense/features/fixed_charges/presentation/fixed_charges_section.dart';
import 'package:gestiondepense/features/reminders/presentation/reminder_section.dart';

/// Budget & Réglages tab allowing the student to update their monthly budget or sign out.
class SettingsTab extends ConsumerStatefulWidget {
  const SettingsTab({
    super.key,
    required this.email,
  });

  final String email;

  @override
  ConsumerState<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<SettingsTab> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  int? _lastSyncedBudgetMga;
  bool _isSaving = false;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final amount = int.parse(_amountController.text.trim());
    setState(() {
      _isSaving = true;
      _feedbackMessage = null;
      _isError = false;
    });

    try {
      await ref.read(budgetRepositoryProvider).upsertBudget(
            userId: user.id,
            cycleDate: ref.read(clockProvider).now(),
            amountMga: amount,
          );
      _lastSyncedBudgetMga = amount;
      ref.read(cycleRefreshProvider.notifier).refresh();
      if (mounted) {
        setState(() {
          _feedbackMessage = 'Budget mis à jour (${formatMga(amount)})';
          _isError = false;
        });
      }
    } on BudgetFailure catch (e) {
      if (mounted) {
        setState(() {
          _feedbackMessage = e.message;
          _isError = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budget = ref.watch(currentCycleBudgetProvider).value;
    if (budget != null && _lastSyncedBudgetMga != budget.amountMga) {
      _lastSyncedBudgetMga = budget.amountMga;
      _amountController.text = budget.amountMga.toString();
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.email.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Compte connecté'),
            subtitle: Text(widget.email),
          ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Budget mensuel (${formatCycleMonth(ref.watch(clockProvider).now())})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('settings_budget_amount_field'),
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Montant en Ariary (MGA)',
                      suffixText: 'Ar',
                      border: OutlineInputBorder(),
                    ),
                    validator: validatePositiveMga,
                  ),
                  if (_feedbackMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _feedbackMessage!,
                      style: TextStyle(
                        color: _isError
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('settings_budget_save_button'),
                    onPressed: _isSaving ? null : _saveBudget,
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Mettre à jour le budget'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const FixedChargesSection(),
        const SizedBox(height: 16),
        const CategoriesSection(),
        const SizedBox(height: 16),
        const ReminderSection(),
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
