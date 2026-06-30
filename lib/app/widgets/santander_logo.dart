import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Marca Santander dibujada por código: círculo rojo + llama blanca + wordmark.
class SantanderLogo extends StatelessWidget {
  const SantanderLogo({
    super.key,
    this.iconSize = 48,
    this.showWordmark = true,
    this.inverted = false,
    this.wordmark = 'Santander',
  });

  /// Diámetro del círculo del ícono.
  final double iconSize;

  final bool showWordmark;

  /// En fondos rojos (dashboard): llama y texto en blanco, sin círculo rojo.
  final bool inverted;

  final String wordmark;

  @override
  Widget build(BuildContext context) {
    final icon = inverted ? _InvertedMark(size: iconSize) : _BrandMark(size: iconSize);

    if (!showWordmark) {
      return icon;
    }

    final textColor = inverted ? AppColors.white : AppColors.santanderRed;
    final fontSize = iconSize * 0.42;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        icon,
        SizedBox(width: iconSize * 0.22),
        Text(
          wordmark,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
            height: 1,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.santanderRed,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.52, size * 0.62),
          painter: const _SantanderFlamePainter(color: AppColors.white),
        ),
      ),
    );
  }
}

class _InvertedMark extends StatelessWidget {
  const _InvertedMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.52, size * 0.62),
          painter: const _SantanderFlamePainter(color: AppColors.white),
        ),
      ),
    );
  }
}

/// Llama estilizada (marca Santander simplificada).
class _SantanderFlamePainter extends CustomPainter {
  const _SantanderFlamePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.5, h * 0.02)
      ..cubicTo(w * 0.78, h * 0.38, w * 0.72, h * 0.62, w * 0.5, h * 0.98)
      ..cubicTo(w * 0.28, h * 0.62, w * 0.22, h * 0.38, w * 0.5, h * 0.02)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SantanderFlamePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
