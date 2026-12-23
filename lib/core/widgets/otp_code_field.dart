import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tdb_shuttle_mobile/core/utils/digit_normalizer.dart';

/// Compact 6-digit OTP input widget normalizing regional digits automatically.
class OtpCodeField extends StatelessWidget {
  const OtpCodeField({
    required this.label,
    required this.onCompleted,
    super.key,
    this.controller,
    this.validator,
    this.length = 6,
  });

  final String label;
  final int length;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final ValueChanged<String> onCompleted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: length,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 10,
      ),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(
          RegExp(r'[0-9\u0660-\u0669\u06F0-\u06F9\u0966-\u096F\u0D66-\u0D6F]'),
        ),
        LengthLimitingTextInputFormatter(length),
      ],
      onChanged: (value) {
        final normalized = DigitNormalizer.normalize(value);
        if (normalized.length == length) {
          onCompleted(normalized);
        }
      },
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
      ),
    );
  }
}
