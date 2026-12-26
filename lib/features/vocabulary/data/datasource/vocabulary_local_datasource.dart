import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

abstract class VocabularyLocalDataSource {
  Future<void> updateTerm(Term term);
  Future<void> updateTermInFolder(Term term, {required int folderId});
  Future<void> updateTerms(List<Term> terms);
  Future<void> resetTermCloudStatus(int termId);
  Future<List<Term>> getRecentTerms({int limit = 5});
  Future<Term?> getWordOfTheDay();
  Future<List<Term>> getAllTerms();
  Future<void> deleteTerm(Term term);
}

@LazySingleton(as: VocabularyLocalDataSource)
class VocabularyLocalDataSourceImpl implements VocabularyLocalDataSource {
  new({required this.dao});

  final VocabularyDao dao;

  @override
  Future<void> updateTerm(Term term) async {
    await dao.updateTerm(term);
  }

  @override
  Future<void> updateTermInFolder(Term term, {required int folderId}) async {
    await dao.updateTermInFolder(term, folderId: folderId);
  }

  @override
  Future<void> updateTerms(List<Term> terms) async {
    await dao.updateTerms(terms);
  }

  @override
  Future<void> resetTermCloudStatus(int termId) async {
    await dao.resetTermCloudStatus(termId);
  }

  @override
  Future<List<Term>> getRecentTerms({int limit = 5}) async {
    return await dao.getRecentTerms(limit: limit);
  }

  @override
  Future<Term?> getWordOfTheDay() async {
    return await dao.getWordOfTheDay();
  }

  @override
  Future<List<Term>> getAllTerms() async {
    return await dao.getAllTerms();
  }

  @override
  Future<void> deleteTerm(Term term) async {
    // Term.id is the cloud ID in the serialized model, not Drift's local row ID.
    await dao.deleteTermByWordAndLang(
      term.termWord,
      term.sourceLanguage,
      term.targetLanguage,
      term.id,
    );
  }
}
