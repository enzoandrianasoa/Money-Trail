import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';
import 'package:gestiondepense/features/expenses/presentation/expense_providers.dart';

/// Opens the modal bottom sheet for quick (< 5s) expense entry or editing.
Future<void> showQuickExpenseSheet(
  BuildContext context, {
  Expense? initialExpense,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => QuickExpenseSheet(initialExpense: initialExpense),
  );
}

/// Modal sheet allowing one-tap category selection and integer MGA entry or editing.
class QuickExpenseSheet extends ConsumerStatefulWidget {
  const QuickExpenseSheet({super.key, this.initialExpense});

  final Expense? initialExpense;

  @override
  ConsumerState<QuickExpenseSheet> createState() => _QuickExpenseSheetState();
}

class _QuickExpenseSheetState extends ConsumerState<QuickExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late DateTime _selectedDate;
  ExpenseCategory? _selectedCategory;
  bool _categoryInitialized = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialExpense;
    if (existing != null) {
      _amountController.text = existing.amountMga.toString();
      _noteController.text = existing.note ?? '';
      _selectedDate = DateTime(
        existing.date.year,
        existing.date.month,
        existing.date.day,
      );
    } else {
      final now = ref.read(clockProvider).now();
      _selectedDate = DateTime(now.year, now.month, now.day);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDateLabel(DateTime date, DateTime today) {
    if (_isSameDay(date, today)) {
      return "Aujourd'hui";
    }
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider).now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(today.year - 1, 1, 1),
      lastDate: DateTime(today.year, today.month + 1, 0),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _saveExpense() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final category = _selectedCategory;
    if (!formValid) {
      return;
    }
    if (category == null) {
      setState(() => _errorMessage = 'Choisis une catégorie');
      return;
    }

    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final amountMga = int.parse(_amountController.text.trim());
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(expenseRepositoryProvider);
      final existing = widget.initialExpense;
      if (existing == null) {
        await repo.addExpense(
          userId: user.id,
          categoryId: category.id,
          categoryName: category.name,
          amountMga: amountMga,
          date: _selectedDate,
          note: _noteController.text,
        );
      } else {
        await repo.updateExpense(
          id: existing.id,
          categoryId: category.id,
          categoryName: category.name,
          amountMga: amountMga,
          date: _selectedDate,
          note: _noteController.text,
        );
      }
      ref.read(cycleRefreshProvider.notifier).refresh();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on ExpenseFailure catch (e) {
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
    final today = ref.watch(clockProvider).now();
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = categoriesAsync.value ?? ExpenseCategory.predefined;
    if (!_categoryInitialized &&
        widget.initialExpense != null &&
        categoriesAsync.hasValue) {
      _categoryInitialized = true;
      for (final category in categories) {
        if (category.id == widget.initialExpense!.categoryId) {
          _selectedCategory = category;
          break;
        }
      }
    }
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.initialExpense == null
                          ? 'Nouvelle dépense'
                          : 'Modifier la dépense',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    key: const Key('expense_date_button'),
                    avatar: const Icon(Icons.calendar_today, size: 16),
                    label: Text(_formatDateLabel(_selectedDate, today)),
                    onPressed: _isSaving ? null : _pickDate,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('expense_amount_field'),
                controller: _amountController,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Montant (MGA)',
                  hintText: 'Ex: 5000',
                  suffixText: 'Ar',
                  border: OutlineInputBorder(),
                ),
                validator: validatePositiveMga,
              ),
              const SizedBox(height: 16),
              Text(
                'Catégorie',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (categoriesAsync.isLoading && categoriesAsync.value == null)
                const LinearProgressIndicator()
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((category) {
                    final selected = _selectedCategory?.id == category.id;
                    return ChoiceChip(
                      key: Key('category_chip_${category.id}'),
                      label: Text(category.name),
                      selected: selected,
                      onSelected: _isSaving
                          ? null
                          : (_) {
                              setState(() {
                                _selectedCategory = category;
                                _errorMessage = null;
                              });
                            },
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('expense_note_field'),
                controller: _noteController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Note (optionnelle)',
                  hintText: 'Ex: Déjeuner campus',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  key: const Key('expense_error_message'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('expense_save_button'),
                onPressed: _isSaving ? null : _saveExpense,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
