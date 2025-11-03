import 'dart:convert';

import 'package:habit_tracker_lite/core/models/enums.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';
import 'package:habit_tracker_lite/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:habit_tracker_lite/core/validation/validators.dart' as v;

/// Parse Account Aggregator style JSON into a list of TransactionModel.
///
/// Expected shape (simplified):
/// {
// ignore: unintended_html_in_doc_comment
///   "<BANK_CODE>": [
///     { "decrypted_data": { "Account": { "Transactions": { "Transaction": [ ... ] } } } }
///   ]
/// }
List<TransactionModel> parseAaJsonToTransactions(Map<String, dynamic> data) {
  final List<TransactionModel> out = [];

  for (final entry in data.entries) {
    final value = entry.value;
    if (value is! List) continue;

    for (final item in value) {
      if (item is! Map) continue;
      final decrypted = item['decrypted_data'] as Map?;
      final account = decrypted?['Account'] as Map?;
      final transactions = (account?['Transactions'] as Map?)?['Transaction'];
      if (transactions is! List) continue;

      for (final tx in transactions) {
        if (tx is! Map) continue;

        final typeStr = (tx['type'] as String? ?? '').toUpperCase();
        final mode = v.sanitizeMode((tx['mode'] as String? ?? '').trim());
        final amountStr = (tx['amount'] as String? ?? '').trim();
        final narration = v.sanitizeNarration((tx['narration'] as String? ?? '').trim());
        final referenceRaw = (tx['reference'] as String?)?.trim();
        final ts = (tx['transactionTimestamp'] as String?)?.trim();
        final valueDate = (tx['valueDate'] as String?)?.trim();

        // Parse date
        DateTime? dateUtc;
        for (final candidate in [ts, valueDate]) {
          if (dateUtc != null) break;
          if (candidate == null || candidate.isEmpty) continue;
          try {
            dateUtc = DateTime.parse(candidate).toUtc();
          } catch (_) {
            // ignore parse errors
          }
        }
        dateUtc ??= DateTime.now().toUtc();

        // Parse amount
        final amountOpt = v.parseAmount(amountStr);
        if (amountOpt == null) {
          continue;
        }
        final double amount = amountOpt;

        final type = typeStr == 'CREDIT' ? TransactionType.credit : TransactionType.debit;
        final reference = (referenceRaw == null || referenceRaw.isEmpty) ? null : referenceRaw;

        // Create a reasonably unique id without external deps
        final seed = '${dateUtc.toIso8601String()}|$amount|$type|$mode|$narration|${reference ?? ''}|${DateTime.now().microsecondsSinceEpoch}';
        final id = base64Url.encode(utf8.encode(seed)).replaceAll('=', '');

        // Validate required fields
        if (!v.validateTransactionFields(dateUtc: dateUtc, amount: amount, mode: mode, narration: narration)) {
          continue;
        }

        out.add(TransactionModel(
          id: id,
          dateUtc: dateUtc,
          amount: amount,
          type: type,
          mode: mode,
          reference: reference,
          narration: narration,
          categoryId: null,
          syncStatus: SyncStatus.pending,
          lastModifiedUtc: DateTime.now().toUtc(),
        ));
      }
    }
  }

  return out;
}

/// Persist parsed transactions using the app repository.
Future<void> importTransactions(List<TransactionModel> txs, WalletRepository repo) async {
  for (final t in txs) {
    await repo.upsertTransaction(t);
  }
}
