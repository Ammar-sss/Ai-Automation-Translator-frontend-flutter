import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

part 'vocabulary_remote_datasource.g.dart';

List<Term> parseVocabularyTerms(Object? json) {
  final List<dynamic> termsJson;
  if (json is List) {
    termsJson = json;
  } else if (json is Map && json['content'] is List) {
    termsJson = json['content'] as List<dynamic>;
  } else {
    throw const FormatException('Expected a vocabulary page or term list.');
  }

  return termsJson.map((termJson) {
    if (termJson is! Map) {
      throw const FormatException(
        'Expected each vocabulary term to be an object.',
      );
    }
    return Term.fromJson(Map<String, dynamic>.from(termJson));
  }).toList();
}

@RestApi()
abstract class VocabularyRemoteDatasource {
  factory(Dio dio, {String baseUrl}) = _VocabularyRemoteDatasource;

  @POST(ApiEndpoint.confirmTermSave)
  Future<ApiResponse<Term>> confirmTermSave(
    @Body() SaveTermRequest saveTermRequest,
  );

  @GET(ApiEndpoint.findTermByKey)
  Future<ApiResponse<Term>> findTermByKey(
    @Query('termWord') String termWord,
    @Query('sourceLanguage') String sourceLanguage,
    @Query('targetLanguage') String targetLanguage,
  );

  @PUT(ApiEndpoint.updateTermById)
  Future<ApiResponse<Term>> updateTermById(
    @Path('id') int id,
    @Body() SaveTermRequest saveTermRequest,
  );

  @GET(ApiEndpoint.getTermById)
  Future<ApiResponse<Term>> getTermById(@Path('id') int id);

  @GET(ApiEndpoint.getAllTerms)
  Future<ApiResponse<dynamic>> getAllTerms();

  @DELETE(ApiEndpoint.deleteTermById)
  Future<ApiResponse<void>> deleteTermById(@Path('id') int id);
}
