import 'package:drift/drift.dart';
// ignore: deprecated_member_use
import 'package:drift/web.dart';

DatabaseConnection openConnection() {
  // Uses IndexedDB on web
  final executor = WebDatabase('habit_wallet');
  // ignore: deprecated_member_use
  return DatabaseConnection.fromExecutor(executor);
}
