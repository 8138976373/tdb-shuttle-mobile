import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('language switch updates booking label and date formatting', (
    tester,
  ) async {
    final localeCubit = LocaleCubit(InMemorySecureLocalStorage());
    addTearDown(localeCubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: localeCubit,
        child: BlocBuilder<LocaleCubit, Locale>(
          builder:
              (context, locale) => MaterialApp(
                locale: locale,
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: LocaleCubit.supportedLocales,
                home: Builder(
                  builder: (context) {
                    final strings = AppLocalizations.of(context);
                    return Scaffold(
                      body: Column(
                        children: <Widget>[
                          Semantics(
                            key: const ValueKey<String>(
                              'travel_date_semantics',
                            ),
                            label: strings.selectTravelDate(
                              DateTimeUtil.formatShort(
                                DateTime(2026, 12, 23),
                                locale: locale.toLanguageTag(),
                              ),
                            ),
                            button: true,
                            child: const Text('date selector'),
                          ),
                          Text(strings.bookSeats),
                          TextButton(
                            onPressed:
                                () => LanguagePickerSheet.show(
                                  context,
                                  title: strings.languageEnglish,
                                ),
                            child: const Text('Language'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
        ),
      ),
    );

    expect(find.text('Book Seats'), findsOneWidget);
    final dateButton = find.byKey(
      const ValueKey<String>('travel_date_semantics'),
    );
    expect(dateButton, findsOneWidget);
    final englishDateLabel =
        tester.widget<Semantics>(dateButton).properties.label;
    expect(englishDateLabel, contains('23 Dec 2026'));

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('മലയാളം (Malayalam)'));
    await tester.pumpAndSettle();

    expect(find.text('സീറ്റുകൾ ബുക്ക് ചെയ്യുക'), findsOneWidget);
    final malayalamDateLabel =
        tester.widget<Semantics>(dateButton).properties.label;
    expect(malayalamDateLabel, contains('23'));
    expect(malayalamDateLabel, isNot(englishDateLabel));
  });
}
