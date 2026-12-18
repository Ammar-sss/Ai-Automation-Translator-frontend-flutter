import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

class SyncTermUseCase {
  const new(this.repository);

  final VocabularyRepository repository;

  Future<TermEntity?> execute(TermEntity term) async {
    final response = await repository.confirmTermSave(
      termWord: term.termWord,
      sourceLanguage: term.sourceLanguage ?? 'ENGLISH',
      targetLanguage: term.targetLanguage ?? 'ARABIC',
      definitions: term.definitions,
      exampleSentence: term.examples.isNotEmpty ? term.examples.first : '',
      exampleDefinition: term.exampleDefinitions.isNotEmpty
          ? term.exampleDefinitions.first
          : '',
    );
    if (response.data != null) {
      final syncedEntity = response.data!;
      try {
        await repository.updateLocalTerm(syncedEntity);
      } catch (_) {}
      return syncedEntity;
    }
    return null;
  }
}
