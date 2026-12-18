import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> values = {'access_token': 'test_token'};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];
}

class MockInterceptor extends Interceptor {
  RequestOptions? lastRequestOptions;
  dynamic lastData;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    lastRequestOptions = options;
    lastData = options.data;
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: Uint8List.fromList([1, 2, 3, 4, 5]),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (methodCall) async {
          if (methodCall.method == 'getApplicationSupportDirectory') {
            final tempDir = Directory.systemTemp.createTempSync('tts_test_');
            return tempDir.path;
          }
          return null;
        });
  });

  group('ElevenLabsService Backend TTS API Tests', () {
    test('textToSpeech calls Spring backend TTS endpoint with Authorization header', () async {
      final dio = Dio();
      final interceptor = MockInterceptor();
      dio.interceptors.add(interceptor);

      final storageService = SecureStorageService(storage: FakeSecureStorage());
      final service = ElevenLabsService(dio, storageService);
      final result = await service.textToSpeech(
        'Hello world',
        languageCode: 'en',
      );

      expect(result, isNotNull);
      expect(interceptor.lastRequestOptions, isNotNull);
      expect(
        interceptor.lastRequestOptions!.uri.toString(),
        contains(ApiEndpoint.tts),
      );
      expect(interceptor.lastRequestOptions!.method, equals('POST'));
      expect(
        interceptor.lastRequestOptions!.headers['Authorization'],
        equals('Bearer test_token'),
      );

      final data = Map<String, dynamic>.from(interceptor.lastData as Map);
      expect(data['text'], equals('Hello world'));
      expect(data['language'], equals('ENGLISH'));
    });
  });
}
