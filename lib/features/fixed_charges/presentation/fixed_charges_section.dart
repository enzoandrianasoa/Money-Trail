import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge.dart';
import 'package:gestiondepense/features/fixed_charges/presentation/fixed_charge_providers.dart';

/// Section in Budget & Réglages for managing monthly fixed charges ("Charges fixes").
class FixedChargesSection extends ConsumerWidget {
  const FixedChargesSection({super.key});

  Future<void> _openDialog(BuildContext context, {FixedCharge? existing}) {
    return showDialog<void>(
      context: context,
      builder: (context) => _FixedChargeDialog(existing: existing),
    );
  }

  Future<void> _runChargeMutation(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      ref.read(cycleRefreshProvider.notifier).refresh();
    } on FixedChargeFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _toggleActive(
    BuildContext context,
    WidgetRef ref,
    FixedCharge charge,
    bool isActive,
  ) =>
      _runChargeMutation(
        context,
        ref,
        () => ref.read(fixedChargeRepositoryProvider).updateFixedCharge(
              id: charge.id,
              label: charge.label,
              amountMga: charge.amountMga,
              isActive: isActive,
            ),
      );

  Future<void> _deleteCharge(
    BuildContext context,
    WidgetRef ref,
    FixedCharge charge,
  ) =>
      _runChargeMutation(
        context,
        ref,
        () => ref.read(fixedChargeRepositoryProvider).deleteFixedCharge(id: charge.id),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final chargesAsync = ref.watch(fixedChargesProvider);
    final activeTotal = ref.watch(activeFixedChargesTotalProvider);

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Charges fixes mensuelles',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (chargesAsync.value?.isNotEmpty ?? false)
                        Text(
                          'Total actif : ${formatMga(activeTotal)}',
                          key: const Key('fixed_charges_active_total'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  key: const Key('add_fixed_charge_button'),
                  onPressed: () => _openDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajouter'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            chargesAsync.when(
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
                    onPressed: () => ref.read(cycleRefreshProvider.notifier).refresh(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
              data: (charges) {
                if (charges.isEmpty) {
                  return Text(
                    'Aucune charge fixe enregistrée (loyer, forfait, transport...).',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                }
                return Column(
                  children: charges.map((charge) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        charge.label,
                        style: TextStyle(
                          decoration:
                              charge.isActive ? null : TextDecoration.lineThrough,
                          color: charge.isActive
                              ? null
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      subtitle: Text(formatMga(charge.amountMga)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            key: Key('fixed_charge_toggle_${charge.id}'),
                            value: charge.isActive,
                            onChanged: (value) =>
                                _toggleActive(context, ref, charge, value),
                          ),
                          IconButton(
                            key: Key('fixed_charge_edit_${charge.id}'),
                            tooltip: 'Modifier',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _openDialog(context, existing: charge),
                          ),
                          IconButton(
                            key: Key('fixed_charge_delete_${charge.id}'),
                            tooltip: 'Supprimer',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deleteCharge(context, ref, charge),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FixedChargeDialog extends ConsumerStatefulWidget {
  const _FixedChargeDialog({this.existing});

  final FixedCharge? existing;

  @override
  ConsumerState<_FixedChargeDialog> createState() => _FixedChargeDialogState();
}

class _FixedChargeDialogState extends ConsumerState<_FixedChargeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _amountController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.existing?.label ?? '');
    _amountController = TextEditingController(
      text: widget.existing?.amountMga.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final label = _labelController.text.trim();
    final amountMga = int.parse(_amountController.text.trim());

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(fixedChargeRepositoryProvider);
      final existing = widget.existing;
      if (existing == null) {
        await repo.addFixedCharge(
          userId: user.id,
          label: label,
          amountMga: amountMga,
        );
      } else {
        await repo.updateFixedCharge(
          id: existing.id,
          label: label,
          amountMga: amountMga,
          isActive: existing.isActive,
        );
      }
      ref.read(cycleRefreshProvider.notifier).refresh();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on FixedChargeFailure catch (e) {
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
    final isEditing = widget.existing != null;
    return AlertDialog(
      title: Text(isEditing ? 'Modifier la charge fixe' : 'Nouvelle charge fixe'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('fixed_charge_label_field'),
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Libellé',
                hintText: 'Ex: Loyer, Forfait téléphone',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Entre un libellé';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('fixed_charge_amount_field'),
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Montant mensuel (MGA)',
                hintText: 'Ex: 80000',
                suffixText: 'Ar',
                border: OutlineInputBorder(),
              ),
              validator: validatePositiveMga,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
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
          key: const Key('fixed_charge_save_button'),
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
