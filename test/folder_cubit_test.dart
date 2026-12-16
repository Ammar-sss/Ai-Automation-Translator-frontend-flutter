import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';

class MockFolderRepository extends Mock implements FolderRepository {}

void main() {
  late MockFolderRepository mockRepo;
  late FolderCubit cubit;

  setUp(() {
    mockRepo = MockFolderRepository();
    cubit = FolderCubit(folderRepository: mockRepo);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is FolderInitial', () {
    expect(cubit.state, isA<FolderInitial>());
  });

  group('loadFolders', () {
    final folder1 = Folder(id: 1, name: 'Medical', createdAt: DateTime.now());
    final folderData = [(folder: folder1, termCount: 5)];

    blocTest<FolderCubit, FolderState>(
      'emits [FolderLoading, FoldersLoaded] on success',
      build: () {
        when(() => mockRepo.getAllFoldersWithTermCount())
            .thenAnswer((_) async => folderData);
        return cubit;
      },
      act: (c) => c.loadFolders(),
      expect: () => [
        isA<FolderLoading>(),
        isA<FoldersLoaded>().having(
          (s) => s.folders.first.folder.name,
          'name',
          'Medical',
        ),
      ],
    );
  });

  group('createFolder', () {
    blocTest<FolderCubit, FolderState>(
      'creates folder and reloads folders list',
      build: () {
        when(() => mockRepo.createFolder('Travel')).thenAnswer((_) async => 2);
        when(() => mockRepo.getAllFoldersWithTermCount())
            .thenAnswer((_) async => []);
        return cubit;
      },
      act: (c) => c.createFolder('Travel'),
      expect: () => [isA<FolderLoading>(), isA<FoldersLoaded>()],
      verify: (_) {
        verify(() => mockRepo.createFolder('Travel')).called(1);
      },
    );
  });

  group('loadTermsInFolder', () {
    final List<Term> terms = [
      Term(
        id: 1,
        termWord: 'fever',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        termDefinitions: {},
        termExamples: {},
        exampleDefinitions: {},
      ),
    ];

    blocTest<FolderCubit, FolderState>(
      'emits [FolderTermsLoading, FolderTermsLoaded] on success',
      build: () {
        when(() => mockRepo.getTermsByFolderId(1))
            .thenAnswer((_) async => terms);
        return cubit;
      },
      act: (c) => c.loadTermsInFolder(1),
      expect: () => [
        isA<FolderTermsLoading>().having((s) => s.folderId, 'folderId', 1),
        isA<FolderTermsLoaded>().having(
          (s) => s.terms.first.termWord,
          'termWord',
          'fever',
        ),
      ],
    );
  });

  test('reset emits FolderInitial', () {
    cubit.reset();
    expect(cubit.state, isA<FolderInitial>());
  });
}
