import 'package:flutter/material.dart';

class HangmanBrandLogo extends StatelessWidget {
  const HangmanBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(64, 72),
      painter: _LogoPainter(),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradientPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF06B6D4), Color(0xFFA855F7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(8, size.height - 6)
      ..lineTo(42, size.height - 6)
      ..moveTo(20, size.height - 6)
      ..lineTo(20, 8)
      ..lineTo(52, 8)
      ..moveTo(20, 22)
      ..lineTo(34, 8)
      ..moveTo(46, 8)
      ..lineTo(46, 22);

    canvas.drawPath(path, gradientPaint);

    // Hanging 'H' Tag
    final tagRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(36, 22, 20, 24),
      const Radius.circular(5),
    );
    canvas.drawRRect(tagRect, gradientPaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'H',
        style: TextStyle(
          color: Color(0xFF38BDF8),
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, const Offset(41, 26));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HangmanCanvas extends StatelessWidget {
  final int wrongCount;
  final bool isGameOver;
  final bool isDark;

  const HangmanCanvas({
    super.key,
    required this.wrongCount,
    this.isGameOver = false,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(160, 145),
      painter: _HangmanPainter(
        wrongCount: wrongCount,
        isGameOver: isGameOver,
        isDark: isDark,
      ),
    );
  }
}

class _HangmanPainter extends CustomPainter {
  final int wrongCount;
  final bool isGameOver;
  final bool isDark;

  _HangmanPainter({
    required this.wrongCount,
    required this.isGameOver,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gallowsShader = isGameOver
        ? const LinearGradient(colors: [Color(0xFFEF4444), Color(0xFFF87171)])
        : const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF8B5CF6)]);

    final gallowsPaint = Paint()
      ..shader = gallowsShader.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(22, size.height - 8)
      ..lineTo(95, size.height - 8)
      ..moveTo(42, size.height - 8)
      ..lineTo(42, 12)
      ..lineTo(116, 12)
      ..moveTo(42, 34)
      ..lineTo(64, 12)
      ..moveTo(116, 12)
      ..lineTo(116, 30);

    canvas.drawPath(path, gallowsPaint);

    // Noose loop when 0 wrong
    if (wrongCount == 0 && !isGameOver) {
      canvas.drawCircle(const Offset(116, 38), 8, gallowsPaint);
      return;
    }

    final activeColor = isGameOver ? const Color(0xFFF87171) : const Color(0xFF38BDF8);
    final fadedColor = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);

    Paint partPaint(int stage) => Paint()
      ..color = wrongCount >= stage ? activeColor : fadedColor
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 1. Head
    canvas.drawCircle(const Offset(116, 42), 12, partPaint(1));
    // 2. Torso
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(106, 56, 20, 34), const Radius.circular(9)),
      partPaint(2),
    );
    // 3. Left Arm
    canvas.drawLine(const Offset(106, 62), const Offset(92, 82), partPaint(3));
    // 4. Right Arm
    canvas.drawLine(const Offset(126, 62), const Offset(140, 82), partPaint(4));
    // 5. Left Leg
    canvas.drawLine(const Offset(111, 90), const Offset(102, 118), partPaint(5));
    // 6. Right Leg
    canvas.drawLine(const Offset(121, 90), const Offset(130, 118), partPaint(6));
  }

  @override
  bool shouldRepaint(covariant _HangmanPainter oldDelegate) =>
      oldDelegate.wrongCount != wrongCount ||
      oldDelegate.isGameOver != isGameOver ||
      oldDelegate.isDark != isDark;
}