import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/bloc/locale_cubit.dart';
import 'package:tdb_shuttle_mobile/core/widgets/app_bottom_sheet.dart';

abstract final class LanguagePickerSheet {
  static const List<({String code, String label})> _languages =
      <({String code, String label})>[
        (code: 'en', label: 'English'),
        (code: 'ml', label: 'മലയാളം (Malayalam)'),
        (code: 'hi', label: 'हिन्दी (Hindi)'),
      ];

  static Future<void> show(BuildContext context, {required String title}) {
    final currentCode = context.read<LocaleCubit>().state.languageCode;
    return AppBottomSheet.show<void>(
      context,
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _languages.map((lang) {
          final isSelected = lang.code == currentCode;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              lang.label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            trailing: isSelected
                ? Icon(
                    Icons.check_circle_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            onTap: () {
              context.read<LocaleCubit>().setLocale(Locale(lang.code));
              Navigator.of(context).pop();
            },
          );
        }).toList(),
      ),
    );
  }
}
