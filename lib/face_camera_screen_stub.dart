import 'package:flutter/material.dart';

class FaceCameraScreen extends StatelessWidget {
  const FaceCameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E20),
      appBar: AppBar(
        backgroundColor: const Color(0xFF191A31),
        foregroundColor: Colors.white,
        title: const Text('Facial Emotion Analysis'),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.face_retouching_natural,
                size: 90,
                color: Color(0xFF08B9E9),
              ),
              SizedBox(height: 25),
              Text(
                'Facial Analysis',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Camera-based facial analysis is not '
                'available on this platform.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}