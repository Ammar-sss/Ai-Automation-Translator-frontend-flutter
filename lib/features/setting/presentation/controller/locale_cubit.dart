import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

part 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  new({
    SecureStorageService? storageService,
    Locale initialLocale = const Locale('en'),
  }) : _storageService = storageService,
       super(LocaleState(locale: initialLocale)) {
    if (storageService != null) {
      unawaited(_loadSavedLocale());
    }
  }

  final SecureStorageService? _storageService;

  static const supportedLocales = [
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ar'),
  ];

  Future<void> _loadSavedLocale() async {
    final savedCode = await _storageService?.getLocale();
    if (isClosed) return;
    if (savedCode != null && savedCode.isNotEmpty) {
      final newLocale = Locale(savedCode);
      if (state.locale != newLocale) {
        emit(LocaleState(locale: newLocale));
      }
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    if (state.locale != newLocale) {
      emit(LocaleState(locale: newLocale));
      await _storageService?.saveLocale(newLocale.languageCode);
    }
  }

  Future<void> changeLocale(Locale newLocale) async {
    await setLocale(newLocale);
  }
}
