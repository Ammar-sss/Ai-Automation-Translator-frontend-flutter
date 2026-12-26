import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';

abstract class AuthLocalDataSource {
  Future<void> clearAllData();
}

@LazySingleton(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  new({required this.db});

  final AppDatabase db;

  @override
  Future<void> clearAllData() async {
    await db.clearAllData();
  }
}
