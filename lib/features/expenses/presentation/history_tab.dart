import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';
import 'package:gestiondepense/features/expenses/presentation/expense_providers.dart';
import 'package:gestiondepense/features/expenses/presentation/quick_expense_sheet.dart';

/// Displays all expenses of the current calendar cycle grouped by day.
class HistoryTab extends ConsumerStatefulWidget {
  const HistoryTab({super.key});

  @override
  ConsumerState<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends ConsumerState<HistoryTab> {
  String? _selectedCategoryId;
  DateTime? _selectedDate;

  DateTime _dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  Future<void> _pickFilterDate(DateTime today) async {
    final cycleStart = DateTime(today.year, today.month, 1);
    final cycleEnd = DateTime(today.year, today.month + 1, 0);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? _dayOnly(today),
      firstDate: cycleStart,
      lastDate: cycleEnd,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = _dayOnly(picked));
    }
  }

  String _formatDayHeader(DateTime day, DateTime today) {
    final normalizedToday = _dayOnly(today);
    if (day == normalizedToday) {
      return "Aujourd'hui";
    }
    if (day == normalizedToday.subtract(const Duration(days: 1))) {
      return 'Hier';
    }
    final d = day.day.toString().padLeft(2, '0');
    final m = day.month.toString().padLeft(2, '0');
    return '$d/$m/${day.year}';
  }

  List<_DayGroup> _groupByDay(List<Expense> expenses) {
    final grouped = <DateTime, List<Expense>>{};
    for (final expense in expenses) {
      final day = _dayOnly(expense.date);
      grouped.putIfAbsent(day, () => []).add(expense);
    }

    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return sortedDays
        .map((day) => _DayGroup(day: day, expenses: grouped[day]!))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = ref.watch(clockProvider).now();
    final expensesAsync = ref.watch(currentCycleExpensesAsyncProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? ExpenseCategory.predefined;

    return expensesAsync.when(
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
                style: TextStyle(color: theme.colorScheme.error),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('history_retry_button'),
                onPressed: () =>
                    ref.read(cycleRefreshProvider.notifier).refresh(),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
      data: (expenses) {
        final filteredExpenses = expenses.where((expense) {
          if (_selectedCategoryId != null &&
              expense.categoryId != _selectedCategoryId) {
            return false;
          }
          if (_selectedDate != null && _dayOnly(expense.date) != _selectedDate) {
            return false;
          }
          return true;
        }).toList();
        final groups = _groupByDay(filteredExpenses);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            Text(
              'Historique des dépenses',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('history_filter_category_all'),
                    label: const Text('Toutes'),
                    selected: _selectedCategoryId == null,
                    onSelected: (_) => setState(() => _selectedCategoryId = null),
                  ),
                  for (final category in categories) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      key: Key('history_filter_category_${category.id}'),
                      label: Text(category.name),
                      selected: _selectedCategoryId == category.id,
                      onSelected: (_) =>
                          setState(() => _selectedCategoryId = category.id),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                  key: const Key('history_filter_date_button'),
                  avatar: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                    _selectedDate == null
                        ? 'Toutes les dates'
                        : _formatDayHeader(_selectedDate!, today),
                  ),
                  onPressed: () => _pickFilterDate(today),
                ),
                if (_selectedDate != null)
                  ActionChip(
                    key: const Key('history_filter_date_clear'),
                    avatar: const Icon(Icons.close, size: 16),
                    label: const Text('Effacer la date'),
                    onPressed: () => setState(() => _selectedDate = null),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (groups.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    expenses.isEmpty
                        ? 'Aucune dépense enregistrée pour ce cycle.'
                        : 'Aucune dépense ne correspond aux filtres.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              for (final group in groups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 6),
                  child: Text(
                    _formatDayHeader(group.day, today),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < group.expenses.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _ExpenseTile(expense: group.expenses[i]),
                      ],
                    ],
                  ),
                ),
              ],
          ],
        );
      },
    );
  }
}

class _DayGroup {
  const _DayGroup({required this.day, required this.expenses});

  final DateTime day;
  final List<Expense> expenses;
}

class _ExpenseTile extends ConsumerWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette dépense ?'),
        content: Text('${expense.categoryName} — ${formatMga(expense.amountMga)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('confirm_delete_expense_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(expenseRepositoryProvider).deleteExpense(id: expense.id);
      ref.read(cycleRefreshProvider.notifier).refresh();
    } on ExpenseFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hasNote = expense.note != null && expense.note!.trim().isNotEmpty;

    return ListTile(
      key: Key('expense_item_${expense.id}'),
      onTap: () => showQuickExpenseSheet(context, initialExpense: expense),
      title: Text(expense.categoryName),
      subtitle: hasNote ? Text(expense.note!) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatMga(expense.amountMga),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            key: Key('expense_delete_${expense.id}'),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Supprimer',
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
    );
  }
}
