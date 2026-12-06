import 'package:flutter/material.dart';

import '../core/theme/koteyo_tokens.dart';

/// Triangle de lecture arrondi en dégradé, symbole de KOTEYO.
class KoteyoLogoMark extends StatelessWidget {
  const KoteyoLogoMark({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shader = KoteyoGradients.logo.createShader(rect);
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.26, h * 0.16)
      ..lineTo(w * 0.26, h * 0.84)
      ..lineTo(w * 0.84, h * 0.5)
      ..close();

    final fill = Paint()
      ..shader = shader
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.16
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logo complet : symbole + mot-symbole « KOTEYO » (+ signature optionnelle).
class KoteyoLogo extends StatelessWidget {
  const KoteyoLogo({
    super.key,
    this.markSize = 44,
    this.wordmarkSize = 30,
    this.showTagline = false,
  });

  final double markSize;
  final double wordmarkSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'KOTEYO',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KoteyoLogoMark(size: markSize),
          SizedBox(width: markSize * 0.25),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KOTEYO',
                style: TextStyle(
                  fontSize: wordmarkSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: KoteyoColors.textPrimary,
                  height: 1.05,
                ),
              ),
              if (showTagline)
                const Text(
                  'Connect. Share. Anywhere.',
                  style: TextStyle(
                    fontSize: 12,
                    color: KoteyoColors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
