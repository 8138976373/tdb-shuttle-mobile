import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/core/widgets/app_date_picker.dart';

void main() {
  testWidgets(
    'AppDatePicker opens compact calendar and selects date immediately without OK button',
    (tester) async {
      DateTime? selected;
      final initial = DateTime(2026, 5, 10);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDatePicker(
              label: 'Trip Date',
              selectedDate: initial,
              onDateSelected: (date) => selected = date,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AppDatePicker));
      await tester.pumpAndSettle();

      // No OK / Cancel action buttons exist in the compact dialog.
      expect(find.text('OK'), findsNothing);
      expect(find.text('Cancel'), findsNothing);

      await tester.tap(find.byKey(const ValueKey<String>('calendar_day_2026_5_15')));
      await tester.pumpAndSettle();

      expect(selected, DateTime(2026, 5, 15));
    },
  );
}
