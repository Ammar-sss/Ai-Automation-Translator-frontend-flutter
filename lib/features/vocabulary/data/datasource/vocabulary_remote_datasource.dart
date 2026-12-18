import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

part 'vocabulary_remote_datasource.g.dart';

List<Term> parseVocabularyTerms(Object? json) {
  final termsJson = json is Map ? json['content'] : json;
  if (termsJson is! List) return const [];

  return termsJson
      .map((termJson) => Term.fromJson(termJson as Map<String, dynamic>))
      .toList();
}

@RestApi()
abstract class VocabularyRemoteDatasource {
  factory(Dio dio, {String baseUrl}) =
      _VocabularyRemoteDatasource;

  @POST(ApiEndpoint.confirmTermSave)
  Future<ApiResponse<Term>> confirmTermSave(
    @Body() SaveTermRequest saveTermRequest,
  );

  @GET(ApiEndpoint.getTermById)
  Future<ApiResponse<Term>> getTermById(@Path('id') int id);

  @GET(ApiEndpoint.getAllTerms)
  Future<ApiResponse<List<Term>>> getAllTerms();

  @DELETE(ApiEndpoint.deleteTermById)
  Future<ApiResponse<void>> deleteTermById(@Path('id') int id);
}
