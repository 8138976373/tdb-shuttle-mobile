import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';

void main() {
  group('SecureLocalStorage', () {
    test('stores and clears tokens, user session JSON, and primitives', () async {
      final storage = InMemorySecureLocalStorage();
      await storage.init();

      await storage.writeAccessToken('jwt-access-123');
      await storage.writeRefreshToken('jwt-refresh-456');
      await storage.writeUserSession(<String, dynamic>{
        'id': 'usr_1',
        'role': 'driver',
      });
      await storage.writeBool('onboarding_done', value: true);
      await storage.writeInt('route_count', 8);

      expect(await storage.readAccessToken(), 'jwt-access-123');
      expect(await storage.readRefreshToken(), 'jwt-refresh-456');
      expect((await storage.readUserSession())?['role'], 'driver');
      expect(await storage.readBool('onboarding_done'), isTrue);
      expect(await storage.readInt('route_count'), 8);

      await storage.clearAuthSession();
      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
      expect(await storage.readUserSession(), isNull);
      // Non-auth settings remain intact after clearAuthSession.
      expect(await storage.readBool('onboarding_done'), isTrue);
    });

    test('ThemeCubit and LocaleCubit persist into SecureLocalStorage', () async {
      final storage = InMemorySecureLocalStorage();
      final themeCubit = ThemeCubit(storage);
      final localeCubit = LocaleCubit(storage);

      await themeCubit.setThemeMode(ThemeMode.dark);
      await localeCubit.setLocale(const Locale('ml'));

      expect(storage.getCachedString(StorageKeys.themeMode), 'dark');
      expect(storage.getCachedString(StorageKeys.localeCode), 'ml');

      // Re-instantiating cubits reads initial state from SecureLocalStorage cache.
      final reloadedTheme = ThemeCubit(storage);
      final reloadedLocale = LocaleCubit(storage);
      expect(reloadedTheme.state, ThemeMode.dark);
      expect(reloadedLocale.state, const Locale('ml'));

      await themeCubit.close();
      await localeCubit.close();
      await reloadedTheme.close();
      await reloadedLocale.close();
    });
  });
}
