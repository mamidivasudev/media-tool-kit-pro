import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared purple-violet gradient wave header used by HomeScreen and SettingsScreen.
class PurpleWaveHeader extends StatelessWidget {
  final Widget child;
  final double bottomRadius;

  const PurpleWaveHeader({
    super.key,
    required this.child,
    this.bottomRadius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: ClipRRect(
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(bottomRadius),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF3B0764),
                    Color(0xFF5B21B6),
                    Color(0xFF7C3AED),
                  ],
                ),
              ),
              child: CustomPaint(painter: _WaveOverlayPainter()),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, topPad + 10, 16, 16),
            child: child,
          ),
        ],
      ),
    ),
    );
  }
}

class _WaveOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Path()
      ..moveTo(0, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.28,
        size.width * 0.68,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.78,
        size.width,
        size.height * 0.48,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      p1,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );

    final p2 = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.52,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      p2,
      Paint()..color = const Color(0xFFA78BFA).withValues(alpha: 0.14),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
