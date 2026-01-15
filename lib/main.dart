import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const SolarClockApp());
}

class SolarClockApp extends StatelessWidget {
  const SolarClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SolarClock(),
    );
  }
}

class SolarClock extends StatefulWidget {
  const SolarClock({super.key});

  @override
  State<SolarClock> createState() => _SolarClockState();
}

class _SolarClockState extends State<SolarClock> {
  late Timer timer;
  double angle = 0;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        angle += pi / 43200; // rotation sur 24h
      });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: CustomPaint(
          size: const Size(300, 300),
          painter: ClockPainter(angle),
        ),
      ),
    );
  }
}

class ClockPainter extends CustomPainter {
  final double angle;
  ClockPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paintCircle = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, radius, paintCircle);

    // Chiffres 1 à 12
    for (int i = 1; i <= 12; i++) {
      final a = (i / 12) * 2 * pi - pi / 2;
      final offset = Offset(
        center.dx + cos(a) * (radius - 25),
        center.dy + sin(a) * (radius - 25),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: i.toString(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        offset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    // Soleil (jour)
    final sunAngle = angle - pi / 2;
    final sunOffset = Offset(
      center.dx + cos(sunAngle) * (radius - 40),
      center.dy + sin(sunAngle) * (radius - 40),
    );

    final sunPaint = Paint()..color = Colors.orange;
    canvas.drawCircle(sunOffset, 12, sunPaint);

    // Lune (nuit, opposée)
    final moonAngle = sunAngle + pi;
    final moonOffset = Offset(
      center.dx + cos(moonAngle) * (radius - 40),
      center.dy + sin(moonAngle) * (radius - 40),
    );

    final moonPaint = Paint()..color = Colors.grey;
    canvas.drawCircle(moonOffset, 10, moonPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
