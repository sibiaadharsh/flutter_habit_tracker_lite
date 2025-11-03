import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_lite/core/models/enums.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';
import 'package:habit_tracker_lite/core/di/providers.dart' as core_providers;
import 'package:go_router/go_router.dart';
import 'package:habit_tracker_lite/core/notifications/notification_service.dart';
import 'package:habit_tracker_lite/core/validation/validators.dart' as v;

class AddTransactionPage extends ConsumerStatefulWidget {
  const AddTransactionPage({super.key});

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _narrationCtrl = TextEditingController();
  final _referenceCtrl = TextEditingController();
  TransactionType _type = TransactionType.debit;
  DateTime _date = DateTime.now().toUtc();
  String? _categoryId;
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _narrationCtrl.dispose();
    _referenceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(label: Text('Expense'), value: TransactionType.debit),
                ButtonSegment(label: Text('Income'), value: TransactionType.credit),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() => _type = v.first),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountCtrl,
              decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (val) {
                final parsed = val == null ? null : v.parseAmount(val);
                return parsed == null ? 'Enter a valid amount (> 0)' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _narrationCtrl,
              decoration: const InputDecoration(labelText: 'Narration'),
              validator: (val) {
                final s = (val ?? '').trim();
                return s.isEmpty ? 'Enter narration' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referenceCtrl,
              decoration: const InputDecoration(labelText: 'Reference (optional)'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(_date.toLocal().toString().split('.').first),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime(now.year - 3),
                  lastDate: DateTime(now.year + 1),
                  initialDate: _date.toLocal(),
                );
                if (picked != null) setState(() => _date = DateTime.utc(picked.year, picked.month, picked.day));
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoryId,
              items: const [
                DropdownMenuItem(value: 'food', child: Text('Food')),
                DropdownMenuItem(value: 'transport', child: Text('Transport')),
                DropdownMenuItem(value: 'shopping', child: Text('Shopping')),
                DropdownMenuItem(value: 'bills', child: Text('Bills')),
                DropdownMenuItem(value: 'health', child: Text('Health')),
                DropdownMenuItem(value: 'entertainment', child: Text('Entertainment')),
                DropdownMenuItem(value: 'income', child: Text('Income')),
                DropdownMenuItem(value: 'others', child: Text('Others')),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      setState(() => _saving = true);
                      try {
                        final repo = ref.read(core_providers.walletRepositoryProvider);
                        final sanitizedNarration = v.sanitizeNarration(_narrationCtrl.text);
                        final amount = v.parseAmount(_amountCtrl.text)!;
                        final model = TransactionModel(
                          id: UniqueKey().toString(),
                          dateUtc: _date,
                          amount: amount,
                          type: _type,
                          mode: v.sanitizeMode('manual'),
                          reference: _referenceCtrl.text.isEmpty ? null : _referenceCtrl.text,
                          narration: sanitizedNarration,
                          categoryId: _categoryId,
                          syncStatus: SyncStatus.modified,
                          lastModifiedUtc: DateTime.now().toUtc(),
                        );
                        await repo.upsertTransaction(model);
                        await NotificationService.cancelDailyReminder();
                        if (!mounted) return;
                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction saved')));
                        // ignore: use_build_context_synchronously
                        context.go('/?toast=tx_saved');
                      } catch (e) {
                        if (!mounted) return;
                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                      } finally {
                        if (mounted) setState(() => _saving = false);
                      }
                    },
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Save'),
            )
          ],
        ),
      ),
    );
  }
}
