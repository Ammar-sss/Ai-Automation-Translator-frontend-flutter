import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:smart_translator_test/core/config/env.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/network/dio_client.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

// Async filesystem access keeps TTS cache operations from blocking the UI isolate.
// ignore_for_file: avoid_slow_async_io

class ElevenLabsService {
  new([Dio? dio, SecureStorageService? storageService])
    : _dio = dio ?? _createDefaultDio(),
      _storageService = storageService ?? SecureStorageService();

  final Dio _dio;
  final SecureStorageService _storageService;
  final String _defaultVoiceId = 'JBFqnCBsd6RMkjVDRZzb';
  static const int _maxCacheFiles = 50;

  static Dio _createDefaultDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.baseUrl,
        connectTimeout: Env.connectTimeout,
        receiveTimeout: Env.receiveTimeout,
      ),
    );
    DioClient.configureSslPinning(dio);
    return dio;
  }

  Future<void> _evictCacheIfNeeded(Directory dir) async {
    try {
      if (!await dir.exists()) return;
      final files = await dir
          .list()
          .where((e) => e is File)
          .cast<File>()
          .toList();
      if (files.length > _maxCacheFiles) {
        final filesByAge = await Future.wait(
          files.map((file) async => MapEntry(file, await file.lastModified())),
        );
        filesByAge.sort((a, b) => a.value.compareTo(b.value));
        final toDelete = filesByAge.take(files.length - 40);
        for (final entry in toDelete) {
          try {
            await entry.key.delete();
          } on Object catch (_) {}
        }
      }
    } on Object catch (e, st) {
      AppLogger.warning('ElevenLabsService._evictCacheIfNeeded failed', e, st);
    }
  }

  Future<File> _cacheFile(String text, String voiceId) async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'tts_cache'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final key = md5.convert(
      utf8.encode('$voiceId|${text.trim().toLowerCase()}'),
    );
    return File(p.join(dir.path, '$key.mp3'));
  }

  String _apiLanguage(String? languageCode) {
    final normalized = languageCode?.trim().toUpperCase().replaceAll('-', '_');
    if (normalized == null || normalized.isEmpty) return 'ENGLISH';

    const languageNames = {
      'AR': 'ARABIC',
      'ARABIC': 'ARABIC',
      'EN': 'ENGLISH',
      'ENGLISH': 'ENGLISH',
      'FR': 'FRENCH',
      'FRENCH': 'FRENCH',
      'DE': 'GERMAN',
      'GERMAN': 'GERMAN',
      'IT': 'ITALIAN',
      'ITALIAN': 'ITALIAN',
      'ES': 'SPANISH',
      'SPANISH': 'SPANISH',
      'RU': 'RUSSIAN',
      'RUSSIAN': 'RUSSIAN',
      'CKB': 'KURDISH_SORANI',
      'KURDISH_SORANI': 'KURDISH_SORANI',
      'KMR': 'KURDISH_KURMANJI',
      'KURDISH_KURMANJI': 'KURDISH_KURMANJI',
      'BADINI': 'KURDISH_BADINI',
      'KURDISH_BADINI': 'KURDISH_BADINI',
      'NL': 'DUTCH',
      'DUTCH': 'DUTCH',
    };

    final baseCode = normalized.split('_').first;
    final apiLanguage = languageNames[normalized] ?? languageNames[baseCode];
    if (apiLanguage == null) {
      throw ArgumentError.value(
        languageCode,
        'languageCode',
        'Unsupported TTS language',
      );
    }
    return apiLanguage;
  }

  final _inFlight = <String, Future<Uint8List?>>{};

  Future<Uint8List?> textToSpeech(
    String text, {
    String? languageCode,
    String? voiceId,
  }) async {
    final key =
        '${voiceId ?? _defaultVoiceId}|${_apiLanguage(languageCode)}|${text.trim().toLowerCase()}';
    return await (_inFlight[key] ??=
        _synthesize(
          text,
          languageCode: languageCode,
          voiceId: voiceId,
        ).whenComplete(() {
          unawaited(_inFlight.remove(key));
        }));
  }

  Future<Uint8List?> _synthesize(
    String text, {
    String? languageCode,
    String? voiceId,
  }) async {
    final language = _apiLanguage(languageCode);
    try {
      final vId = voiceId ?? _defaultVoiceId;
      final file = await _cacheFile(text, '$vId|$language');

      if (await file.exists()) return await file.readAsBytes();

      final baseUrl = _dio.options.baseUrl.isNotEmpty
          ? _dio.options.baseUrl
          : Env.baseUrl;
      final url = baseUrl.endsWith('/')
          ? '${baseUrl.substring(0, baseUrl.length - 1)}${ApiEndpoint.tts}'
          : '$baseUrl${ApiEndpoint.tts}';

      final token = await _storageService.getAccessToken();

      final data = {'text': text, 'language': language, 'voiceId': vId};

      final response = await _dio.post<List<int>>(
        url,
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'audio/mpeg',
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
          responseType: ResponseType.bytes,
        ),
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data != null) {
        final bytes = Uint8List.fromList(response.data!);
        await file.writeAsBytes(bytes, flush: true);
        await _evictCacheIfNeeded(file.parent);
        return bytes;
      }
      return null;
    } on Object catch (e, st) {
      AppLogger.error('ElevenLabsService._synthesize', e, st);
      return null;
    }
  }
}
