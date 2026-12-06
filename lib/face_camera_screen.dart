import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_model.dart';
import 'emotion_history.dart';

class FaceCameraScreen extends StatefulWidget {
  const FaceCameraScreen({super.key});

  @override
  State<FaceCameraScreen> createState() => _FaceCameraScreenState();
}

class _FaceCameraScreenState extends State<FaceCameraScreen> {
  CameraController? cameraController;

  final FaceModel faceModel = FaceModel();

  late final FaceDetector faceDetector;

  bool cameraReady = false;
  bool modelReady = false;
  bool analysing = false;

  String result = 'No emotion detected yet';
  double confidence = 0;

  final List<String> emotions = [
    'Angry',
    'Disgust',
    'Fear',
    'Happy',
    'Neutral',
    'Sad',
    'Surprise',
  ];

  @override
  void initState() {
    super.initState();

    faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableLandmarks: false,
        enableContours: false,
        enableClassification: false,
        minFaceSize: 0.08,
      ),
    );

    initializeCameraAndModel();
  }

  Future<void> initializeCameraAndModel() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera found');
      }

      final frontCamera = cameras.firstWhere(
        (camera) =>
            camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await cameraController!.initialize();

      modelReady = await faceModel.loadModel();

      if (!mounted) return;

      setState(() {
        cameraReady = true;

        result = modelReady
            ? 'Ready to detect face'
            : 'Emotion model could not be loaded';
      });

      debugPrint('========== FACE SYSTEM READY ==========');
      debugPrint('Camera: ${frontCamera.name}');
      debugPrint('Sensor orientation: ${frontCamera.sensorOrientation}');
      debugPrint('Model loaded: $modelReady');
    } catch (e) {
      debugPrint('Camera initialization error: $e');

      if (!mounted) return;

      setState(() {
        result = 'Camera or model error: $e';
      });
    }
  }

  // Crop face using coordinates from the upright image.
  img.Image cropDetectedFace(
    img.Image originalImage,
    Rect boundingBox,
  ) {
    final paddingX = boundingBox.width * 0.15;
    final paddingY = boundingBox.height * 0.15;

    final left = (boundingBox.left - paddingX)
        .floor()
        .clamp(0, originalImage.width - 1)
        .toInt();

    final top = (boundingBox.top - paddingY)
        .floor()
        .clamp(0, originalImage.height - 1)
        .toInt();

    final right = (boundingBox.right + paddingX)
        .ceil()
        .clamp(left + 1, originalImage.width)
        .toInt();

    final bottom = (boundingBox.bottom + paddingY)
        .ceil()
        .clamp(top + 1, originalImage.height)
        .toInt();

    debugPrint('========== FACE CROP ==========');
    debugPrint('Left: $left');
    debugPrint('Top: $top');
    debugPrint('Right: $right');
    debugPrint('Bottom: $bottom');

    return img.copyCrop(
      originalImage,
      x: left,
      y: top,
      width: right - left,
      height: bottom - top,
    );
  }

  // Convert the face to the model's expected input.
  List<List<List<List<double>>>> prepareModelInput(
    img.Image faceImage,
  ) {
    final resizedImage = img.copyResize(
      faceImage,
      width: 48,
      height: 48,
      interpolation: img.Interpolation.linear,
    );

    return List.generate(
      1,
      (_) => List.generate(
        48,
        (y) => List.generate(
          48,
          (x) {
            final pixel = resizedImage.getPixel(x, y);

            final gray = (
              0.299 * pixel.r.toDouble() +
              0.587 * pixel.g.toDouble() +
              0.114 * pixel.b.toDouble()
            ) / 255.0;

            return [gray];
          },
        ),
      ),
    );
  }

  Future<void> detectEmotion() async {
    if (cameraController == null ||
        !cameraReady ||
        !modelReady ||
        analysing) {
      return;
    }

    setState(() {
      analysing = true;
      confidence = 0;
      result = 'Checking for a face...';
    });

    String? uprightImagePath;

    try {
      // 1. Capture image from emulator camera.
      final picture = await cameraController!.takePicture();

      debugPrint('\n========== CAMERA CAPTURE ==========');
      debugPrint('Image path: ${picture.path}');

      // 2. Decode captured image.
      final bytes = await File(picture.path).readAsBytes();

      final decodedImage = img.decodeImage(bytes);

      if (decodedImage == null) {
        throw Exception('Unable to decode camera image');
      }

      debugPrint(
        'Original image: ${decodedImage.width} x ${decodedImage.height}',
      );

      // 3. Correct image orientation.
      final uprightImage = img.bakeOrientation(decodedImage);

      debugPrint(
        'Upright image: ${uprightImage.width} x ${uprightImage.height}',
      );

      // 4. Save an orientation-corrected JPEG without EXIF rotation.
      // ML Kit and cropping will now use the same image coordinates.
      uprightImagePath = '${picture.path}.upright.jpg';

      final uprightBytes = img.encodeJpg(
        uprightImage,
        quality: 95,
      );

      await File(uprightImagePath).writeAsBytes(
        uprightBytes,
        flush: true,
      );

      // 5. Detect faces on the corrected image.
      final inputImage = InputImage.fromFilePath(
        uprightImagePath,
      );

      final faces = await faceDetector.processImage(inputImage);

      debugPrint('Faces detected: ${faces.length}');

      if (!mounted) return;

      if (faces.isEmpty) {
        setState(() {
          result = 'No Face Detected';
          confidence = 0;
        });

        return;
      }

      // 6. Select the largest detected face.
      final largestFace = faces.reduce((a, b) {
        final areaA =
            a.boundingBox.width * a.boundingBox.height;

        final areaB =
            b.boundingBox.width * b.boundingBox.height;

        return areaA >= areaB ? a : b;
      });

      final faceBox = largestFace.boundingBox;

      debugPrint('========== DETECTED FACE ==========');
      debugPrint('Face box: $faceBox');
      debugPrint('Image width: ${uprightImage.width}');
      debugPrint('Image height: ${uprightImage.height}');

      // 7. Crop the face from the same upright image.
      final faceImage = cropDetectedFace(
        uprightImage,
        faceBox,
      );

      // 8. Prepare model input.
      final input = prepareModelInput(faceImage);

      debugPrint('Model input prepared: 1 x 48 x 48 x 1');

      // 9. Prepare model output.
      final output = List.generate(
        1,
        (_) => List<double>.filled(7, 0),
      );

      // 10. Run TFLite emotion prediction.
      faceModel.interpreter!.run(input, output);

      final scores = output[0];

      debugPrint('========== EMOTION SCORES ==========');

      for (int i = 0; i < emotions.length; i++) {
        debugPrint(
          '${emotions[i]}: ${(scores[i] * 100).toStringAsFixed(2)}%',
        );
      }

      // 11. Find highest-scoring emotion.
      int bestIndex = 0;

      for (int i = 1; i < scores.length; i++) {
        if (scores[i] > scores[bestIndex]) {
          bestIndex = i;
        }
      }

      final detectedEmotion = emotions[bestIndex];
      final detectedConfidence = scores[bestIndex] * 100;

      debugPrint('========== FINAL RESULT ==========');
      debugPrint('Emotion: $detectedEmotion');
      debugPrint('Confidence: $detectedConfidence');

      // 12. Save valid prediction.
      await EmotionHistory.savePrediction(
        emotion: detectedEmotion,
        confidence: detectedConfidence,
        source: 'Face',
      );

      if (!mounted) return;

      setState(() {
        result = detectedEmotion;
        confidence = detectedConfidence;
      });
    } catch (e, stackTrace) {
      debugPrint('FACE DETECTION ERROR: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        result = 'Detection error: $e';
        confidence = 0;
      });
    } finally {
      // Remove temporary corrected image.
      if (uprightImagePath != null) {
        try {
          final file = File(uprightImagePath);

          if (await file.exists()) {
            await file.delete();
          }
        } catch (e) {
          debugPrint('Temporary image cleanup error: $e');
        }
      }

      if (mounted) {
        setState(() {
          analysing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    cameraController?.dispose();
    faceModel.closeModel();
    faceDetector.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Facial Emotion Detection'),
        backgroundColor: const Color(0xFF5267D8),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Position your face inside the camera view',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                child: cameraReady && cameraController != null
                    ? CameraPreview(cameraController!)
                    : const Center(
                        child: CircularProgressIndicator(),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              result,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: result == 'No Face Detected'
                    ? Colors.red
                    : const Color(0xFF5267D8),
              ),
            ),

            const SizedBox(height: 8),

            if (confidence > 0)
              Text(
                'Model confidence: ${confidence.toStringAsFixed(2)}%',
                style: const TextStyle(fontSize: 15),
              ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: cameraReady &&
                        modelReady &&
                        !analysing
                    ? detectEmotion
                    : null,
                icon: const Icon(Icons.face),
                label: Text(
                  analysing ? 'Analysing...' : 'Detect Emotion',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5267D8),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}