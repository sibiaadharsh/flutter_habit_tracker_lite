// library validators;

bool isValidEmail(String email) {
  // Simple RFC5322-like check; good enough for client-side
  final re = RegExp(r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$", caseSensitive: false);
  return re.hasMatch(email.trim());
}

bool isValidPin(String pin) {
  // 4-6 digits
  final p = pin.trim();
  if (p.length < 4 || p.length > 6) return false;
  return RegExp(r"^\d{4,6}$").hasMatch(p);
}

String sanitizeMode(String mode) {
  final m = mode.trim().toLowerCase();
  const allowed = <String>{
    'upi', 'neft', 'imps', 'cash', 'card', 'netbanking', 'ach', 'ecs', 'rtgs', 'atm', 'pos'
  };
  if (m.isEmpty) return 'other';
  return allowed.contains(m) ? m : 'other';
}

String sanitizeNarration(String narration) {
  final s = narration.trim();
  if (s.isEmpty) return 'No details';
  if (s.length > 200) return s.substring(0, 200);
  return s;
}

double? parseAmount(String raw) {
  final s = raw.replaceAll(',', '').trim();
  if (s.isEmpty) return null;
  final v = double.tryParse(s);
  if (v == null || !v.isFinite || v <= 0) return null;
  return v;
}

bool validateTransactionFields({
  required DateTime dateUtc,
  required double amount,
  required String mode,
  required String narration,
}) {
  if (amount <= 0 || !amount.isFinite) return false;
  if (narration.trim().isEmpty) return false;
  if (sanitizeMode(mode).isEmpty) return false;
  if (dateUtc.isAfter(DateTime.now().toUtc().add(const Duration(days: 1)))) return false;
  return true;
}

bool validateCategoryFields({
  required String name,
  double? monthlyBudget,
}) {
  final n = name.trim();
  if (n.isEmpty) return false;
  if (n.length > 60) return false;
  if (monthlyBudget != null && (monthlyBudget.isNaN || !monthlyBudget.isFinite || monthlyBudget < 0)) return false;
  return true;
}
