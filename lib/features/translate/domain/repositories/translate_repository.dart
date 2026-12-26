import 'package:fpdart/fpdart.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';

import '../entities/translation_entity.dart';

abstract class TranslateRepository {
  Future<Either<AppFailure, TranslationEntity>> translate({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
  });
}
