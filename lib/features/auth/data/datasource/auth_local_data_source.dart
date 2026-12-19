import 'package:smart_translator_test/core/storage/app_database.dart';

abstract class AuthLocalDataSource {
  Future<void> clearAllData();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  new({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  @override
  Future<void> clearAllData() async {
    await _db.clearAllData();
  }
}
