import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/core/theme/app_colors.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    required this.isOffline,
    required this.message,
    super.key,
  });

  final bool isOffline;
  final String message;

  @override
  Widget build(BuildContext context) {
    if (!isOffline) {
      return const SizedBox.shrink();
    }
    return Material(
      color: AppColors.warning,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.spaceLg,
            vertical: DesignTokens.spaceSm,
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: DesignTokens.spaceSm),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
