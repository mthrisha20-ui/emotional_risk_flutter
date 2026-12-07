import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  final VoidCallback onGetStarted;

  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
  });

  static const Color purple = Color(0xFF6558D3);
  static const Color lavender = Color(0xFFEDEAFF);
  static const Color background = Color(0xFFF8F7FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Spacer(),

              Container(
                height: 190,
                width: 190,
                decoration: const BoxDecoration(
                  color: lavender,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: purple,
                  size: 105,
                ),
              ),

              const SizedBox(height: 35),

              const Text(
                'MindCare AI',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: purple,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Your Emotional Well-being Companion',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF77758E),
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Understand your emotional patterns through '
                'facial expressions, voice analysis and '
                'emotional assessments.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.7,
                  color: Color(0xFF77758E),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: onGetStarted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'GET STARTED',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'AI-powered emotional support system',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9997AD),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}