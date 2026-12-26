import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/features/translate/data/datasource/translate_remote_data_source.dart';
import 'package:smart_translator_test/features/translate/data/models/translate_request.dart';
import 'package:smart_translator_test/features/translate/domain/entities/translation_entity.dart';
import 'package:smart_translator_test/features/translate/domain/repositories/translate_repository.dart';

@LazySingleton(as: TranslateRepository)
class TranslateRepositoryImpl implements TranslateRepository {
  new({required this.translateRemoteDataSource});

  final TranslateRemoteDataSource translateRemoteDataSource;

  @override
  Future<Either<AppFailure, TranslationEntity>> translate({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
  }) => captureAppResult(() async {
    final response = await translateRemoteDataSource.translate(
      TranslateRequest(
        termWord: termWord,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      ),
    );
    final data = response.data;
    if (data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'Translation failed. Please try again.',
        statusCode: response.statusCode,
      );
    }
    return TranslationEntity(
      termWord: data.termWord,
      exampleSentence: data.exampleSentence,
      termDefinitions: data.termDefinitions,
      exampleDefinition: data.exampleDefinition,
    );
  }, fallback: 'Translation failed. Please try again.');
}
