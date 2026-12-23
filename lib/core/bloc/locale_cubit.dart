import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/constants/storage_keys.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._secureStorage) : super(_readInitial(_secureStorage));

  final SecureLocalStorage _secureStorage;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ml'),
    Locale('hi'),
  ];

  static Locale _readInitial(SecureLocalStorage storage) {
    final code = storage.getCachedString(StorageKeys.localeCode);
    if (code != null &&
        supportedLocales.any((locale) => locale.languageCode == code)) {
      return Locale(code);
    }
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    await _secureStorage.writeString(
      StorageKeys.localeCode,
      locale.languageCode,
    );
    emit(locale);
  }
}
