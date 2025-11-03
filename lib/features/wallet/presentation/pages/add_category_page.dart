import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_lite/core/di/providers.dart' as core_providers;
import 'package:habit_tracker_lite/core/models/enums.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/category_model.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker_lite/core/validation/validators.dart' as v;

class AddCategoryPage extends ConsumerStatefulWidget {
  const AddCategoryPage({super.key});

  @override
  ConsumerState<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends ConsumerState<AddCategoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  bool _alertEnabled = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(core_providers.walletRepositoryProvider);
      final name = _nameCtrl.text.trim();
      final budget = _budgetCtrl.text.trim().isEmpty ? null : double.tryParse(_budgetCtrl.text.trim());
      if (!v.validateCategoryFields(name: name, monthlyBudget: budget)) {
        throw ArgumentError('Invalid category fields');
      }
      // simple id
      final seed = '${DateTime.now().microsecondsSinceEpoch}|$name';
      final id = seed.hashCode.toUnsigned(32).toRadixString(16);

      final model = CategoryModel(
        id: id,
        name: name,
        monthlyBudget: budget,
        alertEnabled: _alertEnabled,
        syncStatus: SyncStatus.pending,
        lastModifiedUtc: DateTime.now().toUtc(),
      );
      await repo.upsertCategory(model);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Category')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Food'),
                  validator: (val) {
                    final n = (val ?? '').trim();
                    if (n.isEmpty) return 'Enter a name';
                    if (n.length > 60) return 'Max 60 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _budgetCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Monthly budget (optional)', prefixText: '₹ '),
                  validator: (val) {
                    final t = (val ?? '').trim();
                    if (t.isEmpty) return null;
                    final d = double.tryParse(t);
                    if (d == null || d.isNaN || !d.isFinite || d < 0) return 'Enter a valid non-negative number';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Alert'),
                    const Spacer(),
                    Switch(
                      value: _alertEnabled,
                      onChanged: (v) => setState(() => _alertEnabled = v),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save),
                    onPressed: _saving ? null : _save,
                    label: Text(_saving ? 'Saving...' : 'Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
