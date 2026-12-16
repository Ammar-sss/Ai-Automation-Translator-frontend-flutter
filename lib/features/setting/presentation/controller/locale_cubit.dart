import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

import 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  final SecureStorageService storageService;

  LocaleCubit({required this.storageService, Locale? initialLocale})
    : super(LocaleState(locale: initialLocale ?? const Locale('en')));

  Future<void> setLocale(Locale locale) async {
    await storageService.saveLocale(locale.languageCode);
    emit(LocaleState(locale: locale));
  }

  Future<void> loadSavedLocale() async {
    final code = await storageService.getLocale();
    if (code != null && code.isNotEmpty) {
      emit(LocaleState(locale: Locale(code)));
    }
  }
}
