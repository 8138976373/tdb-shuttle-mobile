import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tdb_shuttle_mobile/core/constants/storage_keys.dart';

/// Unified encrypted local storage contract across the entire app
/// (tokens, sessions, user preferences, and cached payloads).
abstract interface class SecureLocalStorage {
  Future<void> init();

  String? getCachedString(String key);

  Future<String?> readString(String key);

  Future<void> writeString(String key, String value);

  Future<bool?> readBool(String key);

  Future<void> writeBool(String key, {required bool value});

  Future<int?> readInt(String key);

  Future<void> writeInt(String key, int value);

  Future<Map<String, dynamic>?> readJson(String key);

  Future<void> writeJson(String key, Map<String, dynamic> value);

  Future<bool> containsKey(String key);

  Future<void> delete(String key);

  Future<void> clearAll();

  // Auth & Session helpers
  Future<String?> readAccessToken();

  Future<void> writeAccessToken(String token);

  Future<String?> readRefreshToken();

  Future<void> writeRefreshToken(String token);

  Future<Map<String, dynamic>?> readUserSession();

  Future<void> writeUserSession(Map<String, dynamic> session);

  Future<void> clearAuthSession();
}

/// Production implementation backed by platform Keychain (iOS/macOS) and
/// EncryptedSharedPreferences / Keystore (Android) via [FlutterSecureStorage].
class FlutterSecureLocalStorage implements SecureLocalStorage {
  FlutterSecureLocalStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  final FlutterSecureStorage _storage;
  final Map<String, String> _cache = <String, String>{};

  @override
  Future<void> init() async {
    try {
      final all = await _storage.readAll();
      _cache
        ..clear()
        ..addAll(all);
    } on Object {
      // Keep empty cache if platform keystore is unavailable during startup.
    }
  }

  @override
  String? getCachedString(String key) => _cache[key];

  @override
  Future<String?> readString(String key) async {
    final value = await _storage.read(key: key);
    if (value != null) {
      _cache[key] = value;
    } else {
      _cache.remove(key);
    }
    return value;
  }

  @override
  Future<void> writeString(String key, String value) async {
    await _storage.write(key: key, value: value);
    _cache[key] = value;
  }

  @override
  Future<bool?> readBool(String key) async {
    final raw = await readString(key);
    if (raw == null) {
      return null;
    }
    if (raw == 'true') {
      return true;
    }
    if (raw == 'false') {
      return false;
    }
    return null;
  }

  @override
  Future<void> writeBool(String key, {required bool value}) =>
      writeString(key, value ? 'true' : 'false');

  @override
  Future<int?> readInt(String key) async {
    final raw = await readString(key);
    return raw == null ? null : int.tryParse(raw);
  }

  @override
  Future<void> writeInt(String key, int value) =>
      writeString(key, value.toString());

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) =>
      writeString(key, jsonEncode(value));

  @override
  Future<bool> containsKey(String key) => _storage.containsKey(key: key);

  @override
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
    _cache.remove(key);
  }

  @override
  Future<void> clearAll() async {
    await _storage.deleteAll();
    _cache.clear();
  }

  @override
  Future<String?> readAccessToken() => readString(StorageKeys.accessToken);

  @override
  Future<void> writeAccessToken(String token) =>
      writeString(StorageKeys.accessToken, token);

  @override
  Future<String?> readRefreshToken() => readString(StorageKeys.refreshToken);

  @override
  Future<void> writeRefreshToken(String token) =>
      writeString(StorageKeys.refreshToken, token);

  @override
  Future<Map<String, dynamic>?> readUserSession() =>
      readJson(StorageKeys.cachedUser);

  @override
  Future<void> writeUserSession(Map<String, dynamic> session) =>
      writeJson(StorageKeys.cachedUser, session);

  @override
  Future<void> clearAuthSession() async {
    await delete(StorageKeys.accessToken);
    await delete(StorageKeys.refreshToken);
    await delete(StorageKeys.cachedUser);
  }
}

/// Deterministic in-memory [SecureLocalStorage] implementation for tests.
class InMemorySecureLocalStorage implements SecureLocalStorage {
  InMemorySecureLocalStorage([Map<String, String>? initialValues]) {
    if (initialValues != null) {
      _store.addAll(initialValues);
    }
  }

  final Map<String, String> _store = <String, String>{};

  @override
  Future<void> init() async {}

  @override
  String? getCachedString(String key) => _store[key];

  @override
  Future<String?> readString(String key) async => _store[key];

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<bool?> readBool(String key) async {
    final raw = _store[key];
    if (raw == 'true') {
      return true;
    }
    if (raw == 'false') {
      return false;
    }
    return null;
  }

  @override
  Future<void> writeBool(String key, {required bool value}) async {
    _store[key] = value ? 'true' : 'false';
  }

  @override
  Future<int?> readInt(String key) async {
    final raw = _store[key];
    return raw == null ? null : int.tryParse(raw);
  }

  @override
  Future<void> writeInt(String key, int value) async {
    _store[key] = value.toString();
  }

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final raw = _store[key];
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    _store[key] = jsonEncode(value);
  }

  @override
  Future<bool> containsKey(String key) async => _store.containsKey(key);

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clearAll() async {
    _store.clear();
  }

  @override
  Future<String?> readAccessToken() => readString(StorageKeys.accessToken);

  @override
  Future<void> writeAccessToken(String token) =>
      writeString(StorageKeys.accessToken, token);

  @override
  Future<String?> readRefreshToken() => readString(StorageKeys.refreshToken);

  @override
  Future<void> writeRefreshToken(String token) =>
      writeString(StorageKeys.refreshToken, token);

  @override
  Future<Map<String, dynamic>?> readUserSession() =>
      readJson(StorageKeys.cachedUser);

  @override
  Future<void> writeUserSession(Map<String, dynamic> session) =>
      writeJson(StorageKeys.cachedUser, session);

  @override
  Future<void> clearAuthSession() async {
    await delete(StorageKeys.accessToken);
    await delete(StorageKeys.refreshToken);
    await delete(StorageKeys.cachedUser);
  }
}
