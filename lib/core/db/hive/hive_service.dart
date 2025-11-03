import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const categoriesBox = 'categories';
  static const transactionsBox = 'transactions';

  static bool _inited = false;

  static Future<void> initAndOpen() async {
    if (!_inited) {
      await Hive.initFlutter();
      _inited = true;
    }
    if (!Hive.isBoxOpen(categoriesBox)) {
      await Hive.openBox<Map>(categoriesBox);
    }
    if (!Hive.isBoxOpen(transactionsBox)) {
      await Hive.openBox<Map>(transactionsBox);
    }
  }

  static Box<Map> get categories => Hive.box<Map>(categoriesBox);
  static Box<Map> get transactions => Hive.box<Map>(transactionsBox);
}
