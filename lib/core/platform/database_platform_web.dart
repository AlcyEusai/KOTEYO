import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Initialise SQLite Web avec une base persistante dans IndexedDB.
Future<String> prepareDatabasePath(String fileName) async {
  databaseFactory = databaseFactoryFfiWeb;
  return fileName;
}
