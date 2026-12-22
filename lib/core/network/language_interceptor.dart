import 'package:dio/dio.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';

/// Interceptor to automatically attach the `Accept-Language` header to outgoing HTTP requests.
///
/// Supported bundle codes for Spring backend localized API messages are:
/// - `en` (English)
/// - `ar` (Arabic)
/// - `krd` (Kurdish, matching `messages_krd.properties`)
class LanguageInterceptor extends Interceptor {
  new({this.storage, this.localeCubit, this.getSelectedLanguage});

  final SecureStorageService? storage;
  final LocaleCubit? localeCubit;
  final String Function()? getSelectedLanguage;

  /// Normalizes language codes into the backend's expected bundle locale codes.
  ///
  /// Kurdish variants (`krd`, `ckb`, `ku`) map to `krd` to match `messages_krd.properties`.
  static String normalizeLanguageCode(String? rawCode) {
    if (rawCode == null || rawCode.trim().isEmpty) {
      return 'en';
    }
    final code = rawCode.trim().toLowerCase();

    if (code == 'krd' ||
        code == 'ckb' ||
        code == 'ku' ||
        code.startsWith('krd') ||
        code.startsWith('ckb') ||
        code.startsWith('ku')) {
      return 'krd';
    }

    if (code == 'ar' || code.startsWith('ar')) {
      return 'ar';
    }

    if (code == 'en' || code.startsWith('en')) {
      return 'en';
    }

    return code;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    String? selectedLanguage;
    if (getSelectedLanguage != null) {
      selectedLanguage = getSelectedLanguage!();
    } else if (localeCubit != null) {
      selectedLanguage = localeCubit!.state.locale.languageCode;
    } else if (storage != null) {
      selectedLanguage = await storage!.getLocale();
    }

    final headerValue = normalizeLanguageCode(selectedLanguage);
    options.headers['Accept-Language'] = headerValue;

    return handler.next(options);
  }
}
