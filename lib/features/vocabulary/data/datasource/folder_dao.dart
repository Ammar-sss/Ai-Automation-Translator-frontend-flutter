import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';

part 'folder_dao.g.dart';

@DriftAccessor(tables: [Folders, TermFolders])
@injectable
class FolderDao extends DatabaseAccessor<AppDatabase> with _$FolderDaoMixin {
  new(super.attachedDatabase);

  Future<int> createFolder(String folderName) {
    return into(folders).insert(
      FoldersCompanion.insert(name: folderName),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<List<Folder>> getAllFolders() {
    return (select(folders)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  Future<List<({Folder folder, int termCount})>>
  getAllFoldersWithTermCount() async {
    final countExp = termFolders.termId.count();
    final query =
        select(folders).join([
            leftOuterJoin(
              termFolders,
              termFolders.folderId.equalsExp(folders.id),
            ),
          ])
          ..groupBy([folders.id, folders.name, folders.createdAt])
          ..orderBy([OrderingTerm.asc(folders.name)])
          ..addColumns([countExp]);

    final rows = await query.get();
    return rows.map((row) {
      final folder = row.readTable(folders);
      final count = row.read(countExp) ?? 0;
      return (folder: folder, termCount: count);
    }).toList();
  }

  Future<bool> renameFolder(int folderId, String newName) async {
    final count = await (update(folders)..where((t) => t.id.equals(folderId)))
        .write(FoldersCompanion(name: Value(newName)));
    return count > 0;
  }

  Future<void> deleteFolder(int folderId) async {
    await transaction(() async {
      await (delete(
        termFolders,
      )..where((t) => t.folderId.equals(folderId))).go();
      await (delete(folders)..where((t) => t.id.equals(folderId))).go();
    });
  }

  Stream<List<Folder>> watchAllFolders() {
    return (select(
      folders,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }
}
