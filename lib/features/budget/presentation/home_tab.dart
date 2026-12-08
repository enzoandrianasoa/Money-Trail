import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/domain/remaining_budget_calculator.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';

/// Home tab showing budget onboarding when unconfigured, or today's Reste à vivre.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetAsync = ref.watch(currentCycleBudgetProvider);

    return budgetAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error.toString(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.read(cycleRefreshProvider.notifier).refresh(),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
      data: (budget) {
        if (budget == null) {
          return const _BudgetOnboardingView();
        }
        final summary = ref.watch(remainingBudgetSummaryProvider);
        if (summary == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return _RemainingBudgetDashboard(
          budget: budget,
          summary: summary,
        );
      },
    );
  }
}

class _BudgetOnboardingView extends ConsumerStatefulWidget {
  const _BudgetOnboardingView();

  @override
  ConsumerState<_BudgetOnboardingView> createState() => _BudgetOnboardingViewState();
}

class _BudgetOnboardingViewState extends ConsumerState<_BudgetOnboardingView> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  bool _isSaving = false;
  String? _errorMessage;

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
      _errorMessage = null;
    });

    try {
      await ref.read(budgetRepositoryProvider).upsertBudget(
            userId: user.id,
            cycleDate: ref.read(clockProvider).now(),
            amountMga: amount,
          );
      ref.read(cycleRefreshProvider.notifier).refresh();
    } on BudgetFailure catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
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
    final cycleMonth = formatCycleMonth(ref.watch(clockProvider).now());

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            key: const Key('budget_onboarding_card'),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Définis ton budget du mois',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cycle budgétaire $cycleMonth — saisis ton plafond en Ariary (MGA) sans décimales.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('budget_amount_field'),
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Budget mensuel (MGA)',
                        hintText: 'Ex: 300000',
                        suffixText: 'Ar',
                        border: OutlineInputBorder(),
                      ),
                      validator: validatePositiveMga,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('budget_save_button'),
                      onPressed: _isSaving ? null : _saveBudget,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Enregistrer mon budget'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RemainingBudgetDashboard extends StatelessWidget {
  const _RemainingBudgetDashboard({
    required this.budget,
    required this.summary,
  });

  final Budget budget;
  final RemainingBudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverspent = summary.dailyRemainingMga < 0;
    final cardColor = isOverspent
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.primaryContainer;
    final onCardColor = isOverspent
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onPrimaryContainer;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Accueil — Reste à vivre',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: cardColor,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Reste à vivre aujourd'hui",
                  style: theme.textTheme.labelLarge?.copyWith(color: onCardColor),
                ),
                const SizedBox(height: 6),
                Text(
                  formatMga(summary.dailyRemainingMga),
                  key: const Key('daily_remaining_amount'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: onCardColor,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  key: const Key('daily_progress_indicator'),
                  value: summary.dailyProgress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 10),
                Text(
                  'Quota du jour : ${formatMga(summary.dailyQuotaMga)} · Dépensé : ${formatMga(summary.spentTodayMga)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: onCardColor),
                ),
                if (isOverspent) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 18, color: onCardColor),
                      const SizedBox(width: 6),
                      Text(
                        'Quota du jour dépassé',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: onCardColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _PeriodSummaryCard(
                label: 'Reste de la semaine',
                amountMga: summary.weeklyRemainingMga,
                amountKey: const Key('weekly_remaining_amount'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PeriodSummaryCard(
                label: 'Reste du mois',
                amountMga: summary.monthlyRemainingMga,
                amountKey: const Key('monthly_remaining_amount'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: Text('Budget du cycle (${budget.cycleMonth})'),
            trailing: Text(
              formatMga(budget.amountMga),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PeriodSummaryCard extends StatelessWidget {
  const _PeriodSummaryCard({
    required this.label,
    required this.amountMga,
    required this.amountKey,
  });

  final String label;
  final int amountMga;
  final Key amountKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNegative = amountMga < 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              formatMga(amountMga),
              key: amountKey,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isNegative ? theme.colorScheme.error : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
