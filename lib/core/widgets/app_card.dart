import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/core/extensions/string_extensions.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';

/// Standard clean surface card.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.onTap,
    this.padding = const EdgeInsets.all(DesignTokens.spaceLg),
    this.margin = const EdgeInsets.only(bottom: DesignTokens.spaceMd),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: margin,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          side: BorderSide(color: colors.outline),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Circular Royal Navy avatar with metallic gold ring and initials.
class AppInitialsAvatar extends StatelessWidget {
  const AppInitialsAvatar({
    required this.name,
    super.key,
    this.radius = 21,
  });

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[DesignTokens.goldLight, DesignTokens.goldRich],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: DesignTokens.goldRich.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: DesignTokens.navyDark,
        foregroundColor: DesignTokens.goldLight,
        child: Text(
          name.initials,
          style: TextStyle(
            fontSize: radius * 0.64,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

/// Premium PaperBala/Tailors-inspired row card with left accent bar and gold border.
class AppLuxuryRowCard extends StatelessWidget {
  const AppLuxuryRowCard({
    required this.child,
    super.key,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgGradient = isDark
        ? const LinearGradient(
            colors: <Color>[Color(0xFF1D233D), Color(0xFF171C33)],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFFFFEFA), Color(0xFFFAF2DA)],
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: bgGradient,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: DesignTokens.goldRich.withValues(
                  alpha: isDark ? 0.45 : 0.65,
                ),
                width: 1.1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: DesignTokens.navyDark.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 4,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            DesignTokens.navyDark,
                            DesignTokens.goldRich,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(padding: padding, child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft-tinted status pill badge.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({required this.status, super.key});

  final String status;

  (Color bg, Color fg) _palette() {
    return switch (status.toLowerCase()) {
      'new' || 'scheduled' => (
        const Color(0xFFDCE8FF),
        const Color(0xFF2855B8),
      ),
      'pending' || 'in_progress' => (
        const Color(0xFFFFECC2),
        const Color(0xFF8C5E00),
      ),
      'active' || 'ready' || 'healthy' || 'completed' => (
        const Color(0xFFD9F3E4),
        const Color(0xFF156E46),
      ),
      'failed' || 'cancelled' || 'error' => (
        const Color(0xFFFEE2E2),
        const Color(0xFFB91C1C),
      ),
      _ => (const Color(0xFFE9ECF4), const Color(0xFF4F566F)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _palette();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Section header with icon, title, optional count badge, and gold `+` button.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.badgeText,
    this.onAdd,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spaceMd),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(icon, size: 20, color: colors.onSurface),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Flexible(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badgeText != null) ...<Widget>[
                      const SizedBox(width: DesignTokens.spaceSm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusPill,
                          ),
                        ),
                        child: Text(
                          badgeText!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onAdd != null)
            IconButton(
              onPressed: onAdd,
              style: IconButton.styleFrom(
                backgroundColor: DesignTokens.goldLight,
                foregroundColor: DesignTokens.navyDark,
                minimumSize: const Size(
                  DesignTokens.minTapTarget,
                  DesignTokens.minTapTarget,
                ),
              ),
              icon: const Icon(Icons.add_rounded),
            ),
        ],
      ),
    );
  }
}
