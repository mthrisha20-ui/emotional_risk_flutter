import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    required this.nextScreen,
  });

  final Widget nextScreen;

  static const Color purple = Color(0xFF4036C9);

  void startJourney(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => nextScreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 25),

                      // LOGO AND APP NAME
                      Column(
                        children: [
                          Container(
                            width: 125,
                            height: 125,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: purple.withValues(alpha: 0.12),
                                  blurRadius: 25,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  Icons.psychology_alt_rounded,
                                  size: 88,
                                  color: purple,
                                ),
                                Positioned(
                                  right: 13,
                                  bottom: 20,
                                  child: Icon(
                                    Icons.favorite,
                                    size: 35,
                                    color: Color(0xFF5144D8),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          const Text(
                            'MindCare AI',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF17164D),
                            ),
                          ),

                          const SizedBox(height: 15),

                          const Text(
                            "You're not alone.\n"
                            'Your journey to feeling better starts here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              height: 1.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF29245D),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // UPDATED MEDITATION ILLUSTRATION
                      Container(
                        height: 280,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFEDEBFF),
                              Color(0xFFDCD9FF),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 28,
                              left: 35,
                              child: Icon(
                                Icons.auto_awesome_rounded,
                                color: purple.withValues(alpha: 0.45),
                                size: 25,
                              ),
                            ),

                            Positioned(
                              top: 45,
                              right: 40,
                              child: Icon(
                                Icons.favorite_rounded,
                                color: const Color(0xFF9B8DE8)
                                    .withValues(alpha: 0.65),
                                size: 25,
                              ),
                            ),

                            Positioned(
                              bottom: 40,
                              left: 38,
                              child: Icon(
                                Icons.spa_rounded,
                                color: const Color(0xFF6D9C91)
                                    .withValues(alpha: 0.65),
                                size: 30,
                              ),
                            ),

                            Positioned(
                              bottom: 48,
                              right: 40,
                              child: Icon(
                                Icons.star_rounded,
                                color: const Color(0xFF9B8DE8)
                                    .withValues(alpha: 0.7),
                                size: 22,
                              ),
                            ),

                            // PERSON ILLUSTRATION
                            const CustomPaint(
                              size: Size(300, 230),
                              painter: MeditationPainter(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // START YOUR JOURNEY BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          onPressed: () => startJourney(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor:
                                purple.withValues(alpha: 0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Start Your Journey',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// CUSTOM MEDITATION ILLUSTRATION
class MeditationPainter extends CustomPainter {
  const MeditationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.translate(
      (size.width - 300) / 2,
      (size.height - 230) / 2,
    );

    // Soft circular background
    final haloPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.55);

    canvas.drawCircle(
      const Offset(150, 103),
      91,
      haloPaint,
    );

    // Inner decorative circle
    final innerPaint = Paint()
      ..color = const Color(0xFFD6D1FA).withValues(alpha: 0.55);

    canvas.drawCircle(
      const Offset(150, 103),
      76,
      innerPaint,
    );

    // Ground shadow
    final shadowPaint = Paint()
      ..color = const Color(0xFF4036C9).withValues(alpha: 0.13);

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(150, 196),
        width: 145,
        height: 17,
      ),
      shadowPaint,
    );

    // Legs - cross-legged sitting position
    final legPaint = Paint()
      ..color = const Color(0xFF5144C8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftLeg = Path()
      ..moveTo(145, 155)
      ..cubicTo(125, 160, 90, 170, 101, 185)
      ..cubicTo(112, 198, 139, 189, 150, 179);

    canvas.drawPath(leftLeg, legPaint);

    final rightLeg = Path()
      ..moveTo(155, 155)
      ..cubicTo(175, 160, 210, 170, 199, 185)
      ..cubicTo(188, 198, 161, 189, 150, 179);

    canvas.drawPath(rightLeg, legPaint);

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFF7569D9)
      ..style = PaintingStyle.fill;

    final body = Path()
      ..moveTo(128, 94)
      ..quadraticBezierTo(150, 83, 172, 94)
      ..quadraticBezierTo(183, 116, 177, 151)
      ..quadraticBezierTo(150, 165, 123, 151)
      ..quadraticBezierTo(117, 116, 128, 94)
      ..close();

    canvas.drawPath(body, bodyPaint);

    // Neck
    final skinPaint = Paint()
      ..color = const Color(0xFFE9B9A5);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(142, 77, 16, 24),
        const Radius.circular(7),
      ),
      skinPaint,
    );

    // Arms
    final armPaint = Paint()
      ..color = const Color(0xFFE9B9A5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final arms = Path()
      ..moveTo(128, 103)
      ..cubicTo(119, 120, 128, 135, 150, 139)
      ..cubicTo(172, 135, 181, 120, 172, 103);

    canvas.drawPath(arms, armPaint);

    // Hands
    canvas.drawCircle(
      const Offset(150, 139),
      6,
      skinPaint,
    );

    // Head
    canvas.drawCircle(
      const Offset(150, 60),
      20,
      skinPaint,
    );

    // Hair
    final hairPaint = Paint()
      ..color = const Color(0xFF302A58);

    final hair = Path()
      ..moveTo(130, 62)
      ..quadraticBezierTo(128, 34, 151, 34)
      ..quadraticBezierTo(175, 34, 170, 61)
      ..quadraticBezierTo(165, 48, 154, 47)
      ..quadraticBezierTo(141, 48, 130, 62)
      ..close();

    canvas.drawPath(hair, hairPaint);

    // Small peaceful face details
    final faceDetailPaint = Paint()
      ..color = const Color(0xFF76504B)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final leftEye = Path()
      ..moveTo(140, 63)
      ..quadraticBezierTo(143, 66, 146, 63);

    final rightEye = Path()
      ..moveTo(154, 63)
      ..quadraticBezierTo(157, 66, 160, 63);

    canvas.drawPath(leftEye, faceDetailPaint);
    canvas.drawPath(rightEye, faceDetailPaint);

    // Decorative sparkles
    final sparklePaint = Paint()
      ..color = const Color(0xFF8A7DE0)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    void drawSparkle(double x, double y, double radius) {
      canvas.drawLine(
        Offset(x - radius, y),
        Offset(x + radius, y),
        sparklePaint,
      );

      canvas.drawLine(
        Offset(x, y - radius),
        Offset(x, y + radius),
        sparklePaint,
      );
    }

    drawSparkle(85, 85, 5);
    drawSparkle(215, 100, 5);
    drawSparkle(105, 145, 4);
    drawSparkle(195, 145, 4);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MeditationPainter oldDelegate) {
    return false;
  }
}