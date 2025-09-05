import 'dart:math' as math;
import 'package:flutter/material.dart';

enum Cute3DIconType {
  books,
  star,
  magnifier,
  heart,
  notebook,
}

class Cute3DIcon extends StatelessWidget {
  final Cute3DIconType type;
  final double size;

  const Cute3DIcon({super.key, required this.type, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _Cute3DPainter(type),
      ),
    );
  }
}

class _Cute3DPainter extends CustomPainter {
  final Cute3DIconType type;

  _Cute3DPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case Cute3DIconType.books:
        _paintBooks(canvas, size);
        break;
      case Cute3DIconType.star:
        _paintStar(canvas, size);
        break;
      case Cute3DIconType.magnifier:
        _paintMagnifier(canvas, size);
        break;
      case Cute3DIconType.heart:
        _paintHeart(canvas, size);
        break;
      case Cute3DIconType.notebook:
        _paintNotebook(canvas, size);
        break;
    }
  }

  void _paintBooks(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Drop shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.1, h * 0.22, w * 0.65, h * 0.56),
        Radius.circular(w * 0.12),
      ),
      shadowPaint,
    );

    // Back book (purple)
    final backRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.2, h * 0.18, w * 0.55, h * 0.6),
      Radius.circular(w * 0.12),
    );
    final backPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8A7DFF), Color(0xFF6C63FF)],
      ).createShader(backRect.outerRect);
    canvas.drawRRect(backRect, backPaint);

    // Front book (orange)
    final frontRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.28, w * 0.55, h * 0.6),
      Radius.circular(w * 0.12),
    );
    final frontPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFC371), Color(0xFFFF974D)],
      ).createShader(frontRect.outerRect);
    canvas.drawRRect(frontRect, frontPaint);

    // Book highlights
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.6, -0.7),
        radius: 1.0,
        colors: [Colors.white.withOpacity(0.7), Colors.white.withOpacity(0.0)],
      ).createShader(frontRect.outerRect);
    canvas.drawRRect(frontRect, highlightPaint);

    // Spine line
    final spinePaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = w * 0.03
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.22, h * 0.3), Offset(w * 0.22, h * 0.8), spinePaint);
  }

  void _paintStar(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final center = Offset(w / 2, h / 2);
    final outerR = w * 0.42;
    final innerR = w * 0.18;

    Path star = Path();
    for (int i = 0; i < 10; i++) {
      double r = i.isEven ? outerR : innerR;
  double angle = (i * 36 - 90) * 3.14159265 / 180;
  Offset p = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();

    // Shadow
    final shadow = Paint()
      ..color = Colors.black.withOpacity(0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.save();
    canvas.translate(2, 3);
    canvas.drawPath(star, shadow);
    canvas.restore();

    // Star body
    final starPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFEB99), Color(0xFFFFC94D)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(star, starPaint);

    // Highlight
    final hiPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.6),
        radius: 0.8,
        colors: [Colors.white.withOpacity(0.8), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(star, hiPaint);
  }

  void _paintMagnifier(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Lens
    final lensRect = Rect.fromCircle(center: Offset(w * 0.45, h * 0.45), radius: w * 0.28);
    final lensPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD2F1FF), Color(0xFF9BD7F5)],
      ).createShader(lensRect);
    canvas.drawCircle(lensRect.center, lensRect.width / 2, lensPaint);

    // Lens rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8AA6B8), Color(0xFF5E7488)],
      ).createShader(lensRect.inflate(w * 0.06));
    canvas.drawCircle(lensRect.center, lensRect.width / 2, rimPaint);

    // Handle
    final Path handle = Path();
    handle.moveTo(w * 0.66, h * 0.66);
    handle.lineTo(w * 0.92, h * 0.95);
    final handlePaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.12
      ..style = PaintingStyle.stroke
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFC371), Color(0xFFFF974D)],
      ).createShader(Rect.fromLTWH(w * 0.6, h * 0.6, w * 0.35, h * 0.35));
    canvas.drawPath(handle, handlePaint);

    // Glass highlight
    final hiPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.6, -0.6),
        radius: 1.0,
        colors: [Colors.white.withOpacity(0.8), Colors.transparent],
      ).createShader(lensRect);
    canvas.drawCircle(lensRect.center, lensRect.width / 2, hiPaint);
  }

  void _paintHeart(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    Path heart = Path();
    heart.moveTo(w * 0.5, h * 0.75);
    heart.cubicTo(w * 0.2, h * 0.55, w * 0.05, h * 0.35, w * 0.25, h * 0.22);
    heart.cubicTo(w * 0.38, h * 0.14, w * 0.52, h * 0.2, w * 0.5, h * 0.32);
    heart.cubicTo(w * 0.48, h * 0.2, w * 0.62, h * 0.14, w * 0.75, h * 0.22);
    heart.cubicTo(w * 0.95, h * 0.35, w * 0.8, h * 0.55, w * 0.5, h * 0.75);
    heart.close();

    // Shadow
    final shadow = Paint()
      ..color = Colors.black.withOpacity(0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.save();
    canvas.translate(2, 3);
    canvas.drawPath(heart, shadow);
    canvas.restore();

    // Body
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF8AA8), Color(0xFFFF5E78)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(heart, bodyPaint);

    // Highlight
    final hi = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.6),
        radius: 0.9,
        colors: [Colors.white.withOpacity(0.7), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(heart, hi);
  }

  void _paintNotebook(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Body
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.14, w * 0.64, h * 0.72),
      Radius.circular(w * 0.12),
    );
    final body = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB5E3FF), Color(0xFF7EC8F8)],
      ).createShader(rect.outerRect);
    canvas.drawRRect(rect, body);

    // Binding rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF5E7488);
    final x = w * 0.22;
    for (int i = 0; i < 4; i++) {
      canvas.drawLine(Offset(x, h * (0.28 + i * 0.16)), Offset(x, h * (0.36 + i * 0.16)), ringPaint);
    }

    // Page lines
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = w * 0.04;
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(Offset(w * 0.3, h * (0.35 + i * 0.18)), Offset(w * 0.72, h * (0.35 + i * 0.18)), linePaint);
    }

    // Pencil
    final pencilPath = Path();
    pencilPath.moveTo(w * 0.52, h * 0.68);
    pencilPath.lineTo(w * 0.82, h * 0.48);
    pencilPath.lineTo(w * 0.86, h * 0.55);
    pencilPath.lineTo(w * 0.56, h * 0.74);
    pencilPath.close();
    final pencilPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE082), Color(0xFFFFC04D)],
      ).createShader(Rect.fromLTWH(w * 0.5, h * 0.45, w * 0.4, h * 0.32));
    canvas.drawPath(pencilPath, pencilPaint);

    // Highlights
    final hi = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.5, -0.7),
        radius: 1.0,
        colors: [Colors.white.withOpacity(0.7), Colors.transparent],
      ).createShader(rect.outerRect);
    canvas.drawRRect(rect, hi);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

