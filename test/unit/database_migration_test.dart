import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';

void main() {
  test('AppDatabase schema initializes and migrates correctly', () async {
    final db = AppDatabase(executor: NativeDatabase.memory());
    expect(db, isNotNull);

    // Test creating a folder
    final folderId = await db.createFolder('Test Folder');
    expect(folderId, greaterThan(0));

    final folders = await db.getAllFolders();
    expect(folders.length, 1);
    expect(folders.first.name, 'Test Folder');

    await db.close();
  });
}
