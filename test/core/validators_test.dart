import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/core/validators/app_validators.dart';

void main() {
  group('AppValidators', () {
    test('requiredText rejects empty and whitespace-only strings', () {
      expect(
        AppValidators.requiredText('', message: 'Required'),
        'Required',
      );
      expect(
        AppValidators.requiredText('   ', message: 'Required'),
        'Required',
      );
      expect(
        AppValidators.requiredText('Kochi', message: 'Required'),
        isNull,
      );
    });

    test('indianPhone supports Malayalam and Arabic-Indic digits', () {
      // 9876543210 in Malayalam digits: ൯൮࿇ -> ൯൮൭൬൫൪൩൨൧൦
      const malayalamPhone = '൯൮൭൬൫൪൩൨൧൦';
      // 9876543210 in Arabic-Indic digits: ٩٨٧٦٥٤٣٢١٠
      const arabicPhone = '٩٨٧٦٥٤٣٢١٠';

      expect(
        AppValidators.indianPhone(
          malayalamPhone,
          requiredMessage: 'Required',
          invalidMessage: 'Invalid',
        ),
        isNull,
      );
      expect(
        AppValidators.indianPhone(
          arabicPhone,
          requiredMessage: 'Required',
          invalidMessage: 'Invalid',
        ),
        isNull,
      );
      expect(
        AppValidators.indianPhone(
          '12345',
          requiredMessage: 'Required',
          invalidMessage: 'Invalid',
        ),
        'Invalid',
      );
    });

    test('strongPassword and confirmPassword enforce rules', () {
      expect(
        AppValidators.strongPassword(
          'abc',
          requiredMessage: 'Required',
          weakMessage: 'Weak',
        ),
        'Weak',
      );
      expect(
        AppValidators.strongPassword(
          'Shuttle1',
          requiredMessage: 'Required',
          weakMessage: 'Weak',
        ),
        isNull,
      );
      expect(
        AppValidators.confirmPassword(
          'Shuttle2',
          password: 'Shuttle1',
          requiredMessage: 'Required',
          mismatchMessage: 'Mismatch',
        ),
        'Mismatch',
      );
      expect(
        AppValidators.confirmPassword(
          'Shuttle1',
          password: 'Shuttle1',
          requiredMessage: 'Required',
          mismatchMessage: 'Mismatch',
        ),
        isNull,
      );
    });
  });
}
