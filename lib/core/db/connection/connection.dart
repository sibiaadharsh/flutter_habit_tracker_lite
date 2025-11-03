import 'package:drift/drift.dart';

// Use conditional import to select the right implementation per platform
import 'connection_mobile.dart' if (dart.library.html) 'connection_web.dart' as impl;

DatabaseConnection openConnection() => impl.openConnection();
