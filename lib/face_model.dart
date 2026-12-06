
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceModel {
  Interpreter? interpreter;

  final List<String> emotions = [
    'Angry',
    'Disgust',
    'Fear',
    'Happy',
    'Neutral',
    'Sad',
    'Surprise',
  ];

  Future<bool> loadModel() async {
    try {
      interpreter = await Interpreter.fromAsset(
        'assets/models/face_emotion_model.tflite',
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  void closeModel() {
    interpreter?.close();
    interpreter = null;
  }
}
