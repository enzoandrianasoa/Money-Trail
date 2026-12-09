import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';
import 'package:gestiondepense/features/expenses/presentation/expense_providers.dart';

/// Section in Budget & Réglages for managing user-defined expense categories.
class CategoriesSection extends ConsumerWidget {
  const CategoriesSection({super.key});

  Future<void> _openDialog(BuildContext context, {ExpenseCategory? existing}) {
    return showDialog<void>(
      context: context,
      builder: (context) => _CategoryDialog(existing: existing),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ExpenseCategory category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette catégorie ?'),
        content: Text(
          'La catégorie « ${category.name} » sera supprimée. '
          'Les dépenses déjà enregistrées resteront visibles.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('confirm_delete_category_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(categoryRepositoryProvider).deleteCategory(id: category.id);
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
    final categoriesAsync = ref.watch(categoriesProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Catégories de dépenses',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  key: const Key('add_category_button'),
                  onPressed: () => _openDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajouter'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            categoriesAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    error.toString(),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    key: const Key('categories_retry_button'),
                    onPressed: () =>
                        ref.read(cycleRefreshProvider.notifier).refresh(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
              data: (categories) => Column(
                children: [
                  for (var i = 0; i < categories.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _CategoryTile(
                      category: categories[i],
                      onEdit: categories[i].isPredefined
                          ? null
                          : () => _openDialog(context, existing: categories[i]),
                      onDelete: categories[i].isPredefined
                          ? null
                          : () => _confirmDelete(context, ref, categories[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    this.onEdit,
    this.onDelete,
  });

  final ExpenseCategory category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: Key('category_item_${category.id}'),
      contentPadding: EdgeInsets.zero,
      title: Text(category.name),
      subtitle: category.isPredefined ? const Text('Prédéfinie') : null,
      trailing: category.isPredefined
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: Key('edit_category_${category.id}'),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Renommer',
                  onPressed: onEdit,
                ),
                IconButton(
                  key: Key('delete_category_${category.id}'),
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Supprimer',
                  onPressed: onDelete,
                ),
              ],
            ),
    );
  }
}

class _CategoryDialog extends ConsumerStatefulWidget {
  const _CategoryDialog({this.existing});

  final ExpenseCategory? existing;

  @override
  ConsumerState<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends ConsumerState<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(categoryRepositoryProvider);
      final existing = widget.existing;
      if (existing == null) {
        await repo.addCategory(
          userId: user.id,
          name: _nameController.text,
        );
      } else {
        await repo.updateCategory(
          id: existing.id,
          name: _nameController.text,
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
    final isEditing = widget.existing != null;

    return AlertDialog(
      title: Text(isEditing ? 'Renommer la catégorie' : 'Nouvelle catégorie'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('category_name_field'),
              controller: _nameController,
              autofocus: true,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Nom de la catégorie',
                hintText: 'Ex: Loisirs',
                border: OutlineInputBorder(),
                counterText: '',
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Entre un nom de catégorie';
                }
                return null;
              },
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                key: const Key('category_error_message'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          key: const Key('category_save_button'),
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Enregistrer'),
        ),
      ],
    );
  }
}
