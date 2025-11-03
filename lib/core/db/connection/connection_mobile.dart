import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

DatabaseConnection openConnection() {
  final executor = LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'habit_wallet.db'));
    return NativeDatabase.createInBackground(file);
  });
  // ignore: deprecated_member_use
  return DatabaseConnection.fromExecutor(executor);
}
