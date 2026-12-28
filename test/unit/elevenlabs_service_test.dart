import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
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

  late Directory appSupportDirectory;

  setUp(() async {
    appSupportDirectory = await Directory.systemTemp.createTemp('tts_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (methodCall) async {
          if (methodCall.method == 'getApplicationSupportDirectory') {
            return appSupportDirectory.path;
          }
          return null;
        });
  });

  tearDown(() async {
    await appSupportDirectory.delete(recursive: true);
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

    test('unsupported language throws ArgumentError', () async {
      final service = ElevenLabsService(
        Dio(),
        SecureStorageService(storage: FakeSecureStorage()),
      );

      await expectLater(
        service.textToSpeech('Hello world', languageCode: 'xx'),
        throwsArgumentError,
      );
    });

    test('cache lookup does not evict files', () async {
      final dio = Dio()..interceptors.add(MockInterceptor());
      final service = ElevenLabsService(
        dio,
        SecureStorageService(storage: FakeSecureStorage()),
      );
      await service.textToSpeech('Cached speech', languageCode: 'en');

      final cacheDirectory = Directory(
        p.join(appSupportDirectory.path, 'tts_cache'),
      );
      for (var index = 0; index < 50; index++) {
        await File(p.join(cacheDirectory.path, 'extra_$index.mp3'))
            .writeAsBytes([index]);
      }

      await service.textToSpeech('Cached speech', languageCode: 'en');
      final files = await cacheDirectory
          .list()
          .where((entity) => entity is File)
          .toList();

      expect(files, hasLength(51));
    });

    test('cache eviction runs after writing a new file', () async {
      final cacheDirectory = Directory(
        p.join(appSupportDirectory.path, 'tts_cache'),
      );
      await cacheDirectory.create(recursive: true);
      for (var index = 0; index < 50; index++) {
        await File(p.join(cacheDirectory.path, 'existing_$index.mp3'))
            .writeAsBytes([index]);
      }

      final dio = Dio()..interceptors.add(MockInterceptor());
      final service = ElevenLabsService(
        dio,
        SecureStorageService(storage: FakeSecureStorage()),
      );
      await service.textToSpeech('New speech', languageCode: 'en');
      final files = await cacheDirectory
          .list()
          .where((entity) => entity is File)
          .toList();

      expect(files, hasLength(40));
    });

    test('deduplicates simultaneous in-flight synthesis requests', () async {
      var requestCount = 0;
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            requestCount++;
            await Future<void>.delayed(const Duration(milliseconds: 50));
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: Uint8List.fromList([1, 2, 3]),
              ),
            );
          },
        ),
      );

      final service = ElevenLabsService(
        dio,
        SecureStorageService(storage: FakeSecureStorage()),
      );

      final results = await Future.wait([
        service.textToSpeech('Concurrent speech', languageCode: 'en'),
        service.textToSpeech('Concurrent speech', languageCode: 'en'),
      ]);

      expect(results[0], isNotNull);
      expect(results[1], isNotNull);
      expect(results[0], equals(results[1]));
      expect(requestCount, equals(1));
    });
  });
}
