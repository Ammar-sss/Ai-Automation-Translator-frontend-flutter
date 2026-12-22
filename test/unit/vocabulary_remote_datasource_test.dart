import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

class _RecordingAdapter implements HttpClientAdapter {
  new(this.responseData);

  final Map<String, dynamic> responseData;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      jsonEncode(responseData),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final term = Term(
    id: 21,
    termWord: 'hello',
    sourceLanguage: 'ENGLISH',
    targetLanguage: 'ARABIC',
    termDefinitions: {},
    termExamples: {},
    exampleDefinitions: {},
  );

  test('parses vocabulary page content from the backend response', () {
    final result = parseVocabularyTerms({
      'content': [term.toJson()],
      'totalElements': 1,
      'totalPages': 1,
    });

    expect(result, hasLength(1));
    expect(result.single.id, 21);
    expect(result.single.termWord, 'hello');
  });

  test('continues to parse a legacy list response', () {
    final result = parseVocabularyTerms([term.toJson()]);

    expect(result, hasLength(1));
    expect(result.single.termWord, 'hello');
  });

  test('rejects malformed vocabulary response data', () {
    expect(
      () => parseVocabularyTerms({'unexpected': <dynamic>[]}),
      throwsFormatException,
    );
  });

  test(
    'looks up by term identity and updates the existing record id',
    () async {
      final adapter = _RecordingAdapter({
        'statusCode': 200,
        'message': 'Success',
        'data': term.toJson(),
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final datasource = VocabularyRemoteDatasource(
        dio,
        baseUrl: 'https://example.test',
      );

      final match = await datasource.findTermByKey(
        'hello',
        'ENGLISH',
        'ARABIC',
      );
      expect(match.data?.id, 21);
      expect(adapter.lastRequest?.method, 'GET');
      expect(adapter.lastRequest?.path, '/api/v1/vocabulary/match');
      expect(adapter.lastRequest?.queryParameters, {
        'termWord': 'hello',
        'sourceLanguage': 'ENGLISH',
        'targetLanguage': 'ARABIC',
      });

      await datasource.updateTermById(
        21,
        SaveTermRequest(
          termWord: 'hello',
          sourceLanguage: TranslationLanguage.english,
          targetLanguage: TranslationLanguage.arabic,
          termDefinitions: {'greeting'},
          exampleSentence: 'Hello there',
          exampleDefinition: 'Marhaba',
        ),
      );
      expect(adapter.lastRequest?.method, 'PUT');
      expect(adapter.lastRequest?.path, '/api/v1/vocabulary/21');
      dio.close();
    },
  );

  test('posts a new term without an ID or blank optional examples', () async {
    final adapter = _RecordingAdapter({
      'statusCode': 200,
      'message': 'Saved',
      'data': term.toJson(),
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = adapter;
    final datasource = VocabularyRemoteDatasource(
      dio,
      baseUrl: 'https://example.test',
    );

    await datasource.confirmTermSave(
      SaveTermRequest(
        termWord: 'hello',
        sourceLanguage: TranslationLanguage.english,
        targetLanguage: TranslationLanguage.arabic,
        termDefinitions: {'greeting'},
      ),
    );

    expect(adapter.lastRequest?.method, 'POST');
    expect(adapter.lastRequest?.path, '/api/v1/vocabulary');
    final requestBody = adapter.lastRequest?.data as Map<String, dynamic>;
    expect(requestBody.containsKey('id'), isFalse);
    expect(requestBody.containsKey('exampleSentence'), isFalse);
    expect(requestBody.containsKey('exampleDefinition'), isFalse);
    dio.close();
  });
}
