# Habit Tracker Lite

Minimal personal wallet and habit-tracking sample built with Flutter, Riverpod, Drift, and GoRouter.

## Tech Stack
- Flutter (Material 3, GoRouter)
- State: Riverpod
- Local DB: Drift (sqlite on Android, IndexedDB on Web)

## Prerequisites
- Flutter stable 3.29+
- For Android: Android Studio + SDK with Command-line Tools installed

## Getting Started
1. Install dependencies
```
flutter pub get
```
2. Run on Web (quickest)
```
flutter run -d chrome
```
3. Run on Android emulator
```
# Ensure SDK + cmdline-tools + licenses are OK
flutter doctor -v
flutter doctor --android-licenses

# If cmdline-tools missing, install from Android Studio:
# Settings > Android SDK > SDK Tools > Android SDK Command-line Tools (latest)

# Launch emulator and run
flutter emulators
flutter emulators --launch <EMULATOR_ID>
flutter run
```

## Android Notes
- minSdk 23
- Java/Kotlin target 17
- Kotlin plugin 1.9.24 (AGP 8.7.x)

## Database Backends
- Android: sqlite via Drift native
- Web: IndexedDB via Drift web

## Importing AA Bank JSON
This project includes a utility to parse Account Aggregator-style bank JSON and map it to internal `TransactionModel`s.

Entry point:
```
import 'package:habit_tracker_lite/features/wallet/data/importers/aa_json_importer.dart';

final txs = parseAaJsonToTransactions(yourJsonMap);
// Optionally save:
// await importTransactions(txs, ref.read(walletRepositoryProvider));
```

Expected JSON shape (simplified):
```
{
  "<BANK_CODE>": [
    { "decrypted_data": { "Account": { "Transactions": { "Transaction": [ ... ] } } } }
  ]
}
```

Fields used per transaction: `type` (DEBIT/CREDIT), `mode`, `amount`, `transactionTimestamp` (or `valueDate`), `narration`, `reference`.

## Routes / Screens
- Login
- Dashboard
- Reports
- Transactions list
- Add transaction
- Categories
- Profile

## License
MIT
