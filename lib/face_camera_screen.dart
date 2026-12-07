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

  static const Color background = Color(0xFFF7F5FF);
  static const Color purple = Color(0xFF6558D3);
  static const Color lavender = Color(0xFFEDEAFF);
  static const Color darkText = Color(0xFF292641);
  static const Color mutedText = Color(0xFF85819C);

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
      final picture = await cameraController!.takePicture();

      debugPrint('\n========== CAMERA CAPTURE ==========');
      debugPrint('Image path: ${picture.path}');

      final bytes = await File(picture.path).readAsBytes();

      final decodedImage = img.decodeImage(bytes);

      if (decodedImage == null) {
        throw Exception('Unable to decode camera image');
      }

      debugPrint(
        'Original image: ${decodedImage.width} x ${decodedImage.height}',
      );

      final uprightImage = img.bakeOrientation(decodedImage);

      debugPrint(
        'Upright image: ${uprightImage.width} x ${uprightImage.height}',
      );

      uprightImagePath = '${picture.path}.upright.jpg';

      final uprightBytes = img.encodeJpg(
        uprightImage,
        quality: 95,
      );

      await File(uprightImagePath).writeAsBytes(
        uprightBytes,
        flush: true,
      );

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

      final faceImage = cropDetectedFace(
        uprightImage,
        faceBox,
      );

      final input = prepareModelInput(faceImage);

      debugPrint('Model input prepared: 1 x 48 x 48 x 1');

      final output = List.generate(
        1,
        (_) => List<double>.filled(7, 0),
      );

      faceModel.interpreter!.run(input, output);

      final scores = output[0];

      debugPrint('========== EMOTION SCORES ==========');

      for (int i = 0; i < emotions.length; i++) {
        debugPrint(
          '${emotions[i]}: ${(scores[i] * 100).toStringAsFixed(2)}%',
        );
      }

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

  Color getEmotionColor() {
    switch (result.toLowerCase()) {
      case 'happy':
        return const Color(0xFF21A67A);
      case 'sad':
      case 'angry':
      case 'fear':
        return const Color(0xFFE18A66);
      case 'surprise':
        return const Color(0xFFDA9B37);
      case 'disgust':
        return const Color(0xFF799B70);
      case 'neutral':
        return purple;
      case 'no face detected':
        return const Color(0xFFE16C78);
      default:
        return mutedText;
    }
  }

  IconData getEmotionIcon() {
    switch (result.toLowerCase()) {
      case 'happy':
        return Icons.sentiment_very_satisfied_rounded;
      case 'sad':
        return Icons.sentiment_dissatisfied_rounded;
      case 'angry':
        return Icons.mood_bad_rounded;
      case 'fear':
        return Icons.sentiment_neutral_rounded;
      case 'surprise':
        return Icons.sentiment_very_satisfied_rounded;
      case 'disgust':
        return Icons.sentiment_dissatisfied_rounded;
      case 'neutral':
        return Icons.sentiment_neutral_rounded;
      case 'no face detected':
        return Icons.face_retouching_off_rounded;
      default:
        return Icons.face_rounded;
    }
  }

  Widget buildCameraCard() {
    return Container(
      width: double.infinity,
      height: 330,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFEAE7F3)),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: const Color(0xFF171629)),

            if (cameraReady && cameraController != null)
              CameraPreview(cameraController!)
            else
              const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),

            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cameraReady
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      cameraReady ? 'CAMERA READY' : 'INITIALIZING',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              bottom: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.flip_camera_android_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildResultCard() {
    final emotionColor = getEmotionColor();

    final hasPrediction = confidence > 0 &&
        emotions.any(
          (emotion) => emotion.toLowerCase() == result.toLowerCase(),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFFEAE7F3)),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: purple,
                size: 20,
              ),
              const SizedBox(width: 9),
              const Text(
                'YOUR EMOTION RESULT',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Row(
            children: [
              Container(
                width: 57,
                height: 57,
                decoration: BoxDecoration(
                  color: emotionColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  getEmotionIcon(),
                  color: emotionColor,
                  size: 32,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analysing ? 'Analysing...' : result,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: emotionColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasPrediction
                          ? 'Face emotion prediction completed'
                          : analysing
                              ? 'Please wait while we analyse your face'
                              : 'Your result will appear here',
                      style: const TextStyle(
                        fontSize: 12,
                        color: mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (analysing) ...[
            const SizedBox(height: 17),
            const LinearProgressIndicator(
              color: purple,
              backgroundColor: lavender,
            ),
          ],

          if (hasPrediction) ...[
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Model confidence',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${confidence.toStringAsFixed(2)}%',
                  style: const TextStyle(
                    color: purple,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 9),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: (confidence / 100).clamp(0.0, 1.0),
                minHeight: 9,
                backgroundColor: lavender,
                color: purple,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildDetectButton() {
    final canDetect = cameraReady && modelReady && !analysing;

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: canDetect ? detectEmotion : null,
        icon: analysing
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.face_retouching_natural_rounded),
        label: Text(
          analysing ? 'Analysing your face...' : 'Detect Emotion',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFB9B3E4),
          disabledForegroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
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
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Face Analysis',
              style: TextStyle(
                color: darkText,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            Text(
              'Understand your facial expressions',
              style: TextStyle(
                color: mutedText,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Let's understand your emotions",
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Look straight at the camera and keep your face visible.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: mutedText,
                ),
              ),

              const SizedBox(height: 20),

              buildCameraCard(),

              const SizedBox(height: 20),

              buildResultCard(),

              const SizedBox(height: 20),

              buildDetectButton(),

              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: purple,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'For better results, make sure your face is clearly visible and the lighting is sufficient. This is an AI-generated facial expression estimate, not a clinical diagnosis.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: darkText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}