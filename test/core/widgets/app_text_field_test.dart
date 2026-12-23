import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/core/validators/app_validators.dart';
import 'package:tdb_shuttle_mobile/core/widgets/app_button.dart';
import 'package:tdb_shuttle_mobile/core/widgets/app_text_field.dart';

void main() {
  testWidgets(
    'AppTextField validates live, blocks Enter on invalid, skips eye icon, and revalidates confirm password',
    (tester) async {
      final formKey = GlobalKey<FormState>();
      final confirmFieldKey = GlobalKey<FormFieldState<String>>();
      final nameFocus = FocusNode();
      final passwordFocus = FocusNode();
      final confirmFocus = FocusNode();
      final nameController = TextEditingController();
      final passwordController = TextEditingController();
      final confirmController = TextEditingController();
      var submitted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: ListView(
                children: <Widget>[
                  AppTextField(
                    label: 'Name',
                    focusNode: nameFocus,
                    controller: nameController,
                    validator: (v) => AppValidators.requiredText(
                      v,
                      message: 'Name is required',
                      minLength: 3,
                    ),
                  ),
                  AppTextField(
                    label: 'Password',
                    focusNode: passwordFocus,
                    controller: passwordController,
                    obscureText: true,
                    onChanged: (_) {
                      if (confirmController.text.isNotEmpty) {
                        confirmFieldKey.currentState?.validate();
                      }
                    },
                    validator: (v) => AppValidators.strongPassword(
                      v,
                      requiredMessage: 'Password required',
                      weakMessage: 'Weak password',
                    ),
                  ),
                  AppTextField(
                    label: 'Confirm Password',
                    fieldKey: confirmFieldKey,
                    focusNode: confirmFocus,
                    controller: confirmController,
                    obscureText: true,
                    onSubmitted: () {
                      if (formKey.currentState!.validate()) {
                        submitted = true;
                      }
                    },
                    validator: (v) => AppValidators.confirmPassword(
                      v,
                      password: passwordController.text,
                      requiredMessage: 'Confirm required',
                      mismatchMessage: 'Passwords do not match',
                    ),
                  ),
                  AppButton(
                    label: 'Save',
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        submitted = true;
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // 1. Save on empty form shows errors on untouched fields & does not submit.
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Password required'), findsOneWidget);
      expect(submitted, isFalse);

      // 2. Live validation while typing without pressing Save.
      await tester.enterText(find.byType(TextFormField).at(0), 'Ab');
      await tester.pump();
      expect(find.text('Name is required'), findsOneWidget);

      // 3. Enter on invalid field keeps focus on field 1.
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(nameFocus.hasFocus, isTrue);

      // 4. Validating field 1 and pressing Enter moves focus to Password field.
      await tester.enterText(find.byType(TextFormField).at(0), 'Safvan');
      await tester.pump();
      expect(find.text('Name is required'), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(passwordFocus.hasFocus, isTrue);

      // 5. Enter on valid Password moves directly to Confirm Password (skipping eye icon!).
      await tester.enterText(find.byType(TextFormField).at(1), 'Shuttle1');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(confirmFocus.hasFocus, isTrue);

      // 6. Confirm mismatch shows error; fixing password clears confirm error.
      await tester.enterText(find.byType(TextFormField).at(2), 'Shuttle2');
      await tester.pump();
      expect(find.text('Passwords do not match'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(1), 'Shuttle2');
      await tester.pump();
      expect(find.text('Passwords do not match'), findsNothing);

      // 7. Enter (Done) on last field submits.
      confirmFocus.requestFocus();
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, isTrue);

      nameFocus.dispose();
      passwordFocus.dispose();
      confirmFocus.dispose();
      nameController.dispose();
      passwordController.dispose();
      confirmController.dispose();
    },
  );
}
