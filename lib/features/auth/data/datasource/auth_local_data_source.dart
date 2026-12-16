import 'package:smart_translator_test/core/storage/app_database.dart';

abstract class AuthLocalDataSource {
  Future<void> clearAllData();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final AppDatabase _db;

  AuthLocalDataSourceImpl({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  @override
  Future<void> clearAllData() async {
    await _db.clearAllData();
  }
}
