import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/constants/storage_keys.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._secureStorage) : super(_readInitial(_secureStorage));

  final SecureLocalStorage _secureStorage;

  static ThemeMode _readInitial(SecureLocalStorage storage) {
    final saved = storage.getCachedString(StorageKeys.themeMode);
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _secureStorage.writeString(StorageKeys.themeMode, mode.name);
    emit(mode);
  }

  Future<void> toggleLightDark() {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    return setThemeMode(next);
  }
}
