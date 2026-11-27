import 'package:flutter/material.dart';

/// A card representing a tool, supporting both horizontal (2-column Home)
/// and compact vertical (3-column All Tools) layouts.
class FeatureCard extends StatefulWidget {
  final IconData? icon;
  final String? emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isFavorite;
  final bool compact;

  const FeatureCard({
    super.key,
    this.icon,
    this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.onLongPress,
    this.isFavorite = false,
    this.compact = false,
  }) : assert(icon != null || emoji != null);

  @override
  State<FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<FeatureCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 110),
    vsync: this,
  );
  late final Animation<double> _scale = Tween<double>(begin: 1.0, end: 0.96)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = isDark
        ? Color.lerp(widget.color, Colors.white, 0.25)!
        : widget.color;

    final badge = Container(
      width: widget.compact ? 38 : 38,
      height: widget.compact ? 38 : 38,
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Center(
        child: widget.icon != null
            ? Icon(widget.icon, size: 20, color: iconColor)
            : Text(widget.emoji!, style: const TextStyle(fontSize: 18)),
      ),
    );

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      onLongPress: widget.onLongPress,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerLow : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? cs.outlineVariant.withValues(alpha: 0.35)
                  : const Color(0xFFE7DFF8),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF6D28D9).withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 9 : 10,
            vertical: widget.compact ? 9 : 8,
          ),
          child: widget.compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        badge,
                        if (widget.isFavorite)
                          Icon(
                            Icons.favorite_rounded,
                            size: 14,
                            color: Colors.pink.shade400,
                          ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      widget.title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 12,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: cs.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )
              : Row(
                  children: [
                    badge,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontSize: 12.5,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: cs.onSurface,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 10.8,
                              height: 1.15,
                              color: cs.onSurface.withValues(alpha: 0.62),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      widget.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.chevron_right_rounded,
                      size: widget.isFavorite ? 14 : 16,
                      color: widget.isFavorite
                          ? Colors.pink.shade400
                          : cs.onSurface.withValues(alpha: 0.45),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
