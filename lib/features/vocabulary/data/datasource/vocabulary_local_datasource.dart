import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

abstract class VocabularyLocalDataSource {
  Future<void> updateTerm(Term term);
  Future<void> updateTerms(List<Term> terms);
  Future<void> resetTermCloudStatus(int termId);
  Future<List<Term>> getRecentTerms({int limit = 5});
  Future<Term?> getWordOfTheDay();
  Future<List<Term>> getAllTerms();
}

class VocabularyLocalDataSourceImpl implements VocabularyLocalDataSource {
  final AppDatabase _db;

  VocabularyLocalDataSourceImpl({AppDatabase? db})
    : _db = db ?? AppDatabase.instance;

  @override
  Future<void> updateTerm(Term term) async {
    await _db.updateTerm(term);
  }

  @override
  Future<void> updateTerms(List<Term> terms) async {
    await _db.updateTerms(terms);
  }

  @override
  Future<void> resetTermCloudStatus(int termId) async {
    await _db.resetTermCloudStatus(termId);
  }

  @override
  Future<List<Term>> getRecentTerms({int limit = 5}) async {
    return await _db.getRecentTerms(limit: limit);
  }

  @override
  Future<Term?> getWordOfTheDay() async {
    return await _db.getWordOfTheDay();
  }

  @override
  Future<List<Term>> getAllTerms() async {
    return await _db.getAllTerms();
  }
}
