import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/practice/presentation/controller/practice_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

class MockFolderRepository extends Mock implements FolderRepository;

void main() {
  late MockFolderRepository folderRepository;
  late PracticeCubit cubit;

  setUp(() {
    folderRepository = MockFolderRepository();
    cubit = PracticeCubit(folderRepository: folderRepository);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('loads folder terms through the repository', () async {
    const terms = [
      TermEntity(
        id: 1,
        termWord: 'apple',
        sourceLanguage: 'en',
        targetLanguage: 'es',
        definitions: {'A red fruit'},
        examples: {},
        exampleDefinitions: {},
      ),
    ];
    when(() => folderRepository.getTermsByFolderId(7))
        .thenAnswer((_) async => terms);

    final result = await cubit.loadFolderTerms(7);

    expect(result, terms);
    expect(
      cubit.state,
      isA<PracticeLoaded>().having((state) => state.terms, 'terms', terms),
    );
    verify(() => folderRepository.getTermsByFolderId(7)).called(1);
  });

  test('exposes an empty folder as successfully loaded', () async {
    when(() => folderRepository.getTermsByFolderId(7))
        .thenAnswer((_) async => []);

    final result = await cubit.loadFolderTerms(7);

    expect(result, isEmpty);
    expect(
      cubit.state,
      isA<PracticeLoaded>().having((state) => state.terms, 'terms', isEmpty),
    );
  });

  test('emits failure and rethrows when folder loading fails', () async {
    final error = StateError('database unavailable');
    when(() => folderRepository.getTermsByFolderId(7)).thenThrow(error);

    await expectLater(cubit.loadFolderTerms(7), throwsA(same(error)));

    expect(cubit.state, isA<PracticeFailure>());
  });
}
