import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(strokeWidth: 2.6),
          if (message != null && message!.isNotEmpty) ...<Widget>[
            const SizedBox(height: DesignTokens.spaceMd),
            Text(
              message!,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AppSkeletonBox extends StatefulWidget {
  const AppSkeletonBox({
    super.key,
    this.height = 68,
    this.width = double.infinity,
    this.borderRadius = DesignTokens.radiusMd,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  State<AppSkeletonBox> createState() => _AppSkeletonBoxState();
}

class _AppSkeletonBoxState extends State<AppSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 0.85).animate(_controller),
      child: Container(
        height: widget.height,
        width: widget.width,
        margin: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
        decoration: BoxDecoration(
          color: colors.outline.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      ),
    );
  }
}
