import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:http/http.dart' as http;

import 'emotion_history.dart';

class VoiceRecordScreen extends StatefulWidget {
  const VoiceRecordScreen({super.key});

  @override
  State<VoiceRecordScreen> createState() => _VoiceRecordScreenState();
}

class _VoiceRecordScreenState extends State<VoiceRecordScreen> {
  final AudioRecorder recorder = AudioRecorder();

  bool isRecording = false;
  bool isAnalyzing = false;

  String status = 'Ready to record your voice';
  String? recordingPath;
  String? predictedEmotion;

  double confidence = 0;

  Duration recordingDuration = Duration.zero;
  Timer? recordingTimer;

  final String apiUrl ='http://192.168.10.114:5000/predict';

  static const Color background = Color(0xFFF7F5FF);
  static const Color purple = Color(0xFF6558D3);
  static const Color lavender = Color(0xFFEDEAFF);
  static const Color darkText = Color(0xFF292641);
  static const Color mutedText = Color(0xFF85819C);

  Future<void> startRecording() async {
    try {
      final permission = await recorder.hasPermission();

      if (!permission) {
        setState(() {
          status = 'Microphone permission denied';
        });
        return;
      }

      final directory = Directory.systemTemp;

      final filePath =
          '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.wav';

      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 22050,
          numChannels: 1,
        ),
        path: filePath,
      );

      if (!mounted) return;

      setState(() {
        isRecording = true;
        recordingPath = null;
        predictedEmotion = null;
        confidence = 0;
        recordingDuration = Duration.zero;
        status = 'Recording... Speak clearly';
      });

      recordingTimer?.cancel();

      recordingTimer = Timer.periodic(
        const Duration(seconds: 1),
        (timer) {
          if (!mounted || !isRecording) return;

          setState(() {
            recordingDuration += const Duration(seconds: 1);
          });
        },
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        status = 'Recording error: $e';
      });
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await recorder.stop();

      recordingTimer?.cancel();

      if (!mounted) return;

      setState(() {
        isRecording = false;
        recordingPath = path;
        status = path != null
            ? 'Recording saved! Ready for analysis.'
            : 'Recording was not saved';
      });
    } catch (e) {
      recordingTimer?.cancel();

      if (!mounted) return;

      setState(() {
        isRecording = false;
        status = 'Error stopping recording: $e';
      });
    }
  }

  Future<void> analyzeVoice() async {
    if (recordingPath == null || isAnalyzing) return;

    setState(() {
      isAnalyzing = true;
      predictedEmotion = null;
      confidence = 0;
      status = 'AI is analysing your voice...';
    });

    try {
      final file = File(recordingPath!);

      if (!await file.exists()) {
        throw Exception('Audio file not found');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(apiUrl),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'audio',
          recordingPath!,
        ),
      );

      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final rawEmotion = data['emotion'].toString();

        final emotion = rawEmotion.isNotEmpty
            ? rawEmotion[0].toUpperCase() +
                rawEmotion.substring(1).toLowerCase()
            : 'Unknown';

        final predictedConfidence =
            (data['confidence'] as num?)?.toDouble() ?? 0.0;

        await EmotionHistory.savePrediction(
          emotion: emotion,
          confidence: predictedConfidence,
          source: 'Voice',
        );

        if (!mounted) return;

        setState(() {
          predictedEmotion = emotion;
          confidence = predictedConfidence;
          status = 'Voice analysis completed and saved successfully!';
        });
      } else {
        throw Exception(data['error'] ?? 'Prediction failed');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        status = 'Analysis error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isAnalyzing = false;
        });
      }
    }
  }

  String get formattedDuration {
    final minutes = recordingDuration.inMinutes;
    final seconds = recordingDuration.inSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Color getEmotionColor() {
    switch (predictedEmotion?.toLowerCase()) {
      case 'happy':
        return const Color(0xFF21A67A);
      case 'sad':
      case 'angry':
      case 'fearful':
      case 'fear':
        return const Color(0xFFE18A66);
      case 'surprised':
      case 'surprise':
        return const Color(0xFFDA9B37);
      case 'disgust':
        return const Color(0xFF799B70);
      case 'neutral':
      case 'calm':
        return purple;
      default:
        return mutedText;
    }
  }

  IconData getEmotionIcon() {
    switch (predictedEmotion?.toLowerCase()) {
      case 'happy':
        return Icons.sentiment_very_satisfied_rounded;
      case 'sad':
        return Icons.sentiment_dissatisfied_rounded;
      case 'angry':
        return Icons.mood_bad_rounded;
      case 'fear':
      case 'fearful':
        return Icons.sentiment_neutral_rounded;
      case 'surprise':
      case 'surprised':
        return Icons.sentiment_very_satisfied_rounded;
      case 'disgust':
        return Icons.sentiment_dissatisfied_rounded;
      case 'neutral':
      case 'calm':
        return Icons.sentiment_neutral_rounded;
      default:
        return Icons.graphic_eq_rounded;
    }
  }

  Widget buildRecordingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFFEAE7F3),
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 145,
            width: 145,
            decoration: BoxDecoration(
              color: isRecording
                  ? const Color(0xFFFFEEEE)
                  : lavender,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                height: 112,
                width: 112,
                decoration: BoxDecoration(
                  color: isRecording
                      ? const Color(0xFFFFE0E0)
                      : const Color(0xFFE2DDFF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isRecording
                      ? Icons.mic_rounded
                      : Icons.graphic_eq_rounded,
                  color: isRecording
                      ? Colors.redAccent
                      : purple,
                  size: 58,
                ),
              ),
            ),
          ),

          const SizedBox(height: 23),

          Text(
            isRecording
                ? 'Listening to your voice'
                : 'Voice Recording',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            status,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: isRecording
                  ? Colors.redAccent
                  : mutedText,
            ),
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isRecording
                  ? const Color(0xFFFFEEEE)
                  : lavender,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_outlined,
                  color: isRecording
                      ? Colors.redAccent
                      : purple,
                  size: 20,
                ),
                const SizedBox(width: 9),
                Text(
                  formattedDuration,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: isRecording
                        ? Colors.redAccent
                        : purple,
                  ),
                ),
              ],
            ),
          ),

          if (isRecording) ...[
            const SizedBox(height: 22),
            const LinearProgressIndicator(
              backgroundColor: Color(0xFFFFE0E0),
              color: Colors.redAccent,
            ),
          ],
        ],
      ),
    );
  }

  Widget buildResultCard() {
    final emotionColor = getEmotionColor();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFEAE7F3),
        ),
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
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: purple,
                size: 20,
              ),
              SizedBox(width: 9),
              Text(
                'YOUR VOICE RESULT',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          if (isAnalyzing)
            const Row(
              children: [
                SizedBox(
                  height: 30,
                  width: 30,
                  child: CircularProgressIndicator(
                    color: purple,
                    strokeWidth: 3,
                  ),
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Text(
                    'AI is analysing your voice...',
                    style: TextStyle(
                      color: purple,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            )
          else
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
                    predictedEmotion != null
                        ? getEmotionIcon()
                        : Icons.graphic_eq_rounded,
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
                        predictedEmotion ?? 'Waiting for analysis',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: predictedEmotion != null
                              ? emotionColor
                              : darkText,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        predictedEmotion != null
                            ? 'Voice prediction completed'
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

          if (predictedEmotion != null && confidence > 0) ...[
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

  Widget buildActionButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 57,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFB9B3E4),
          disabledForegroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    recordingTimer?.cancel();
    recorder.dispose();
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
              'Voice Analysis',
              style: TextStyle(
                color: darkText,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            Text(
              'Understand your voice patterns',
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
                'Let your voice express itself',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Record your voice clearly so the AI can analyse its emotional patterns.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: mutedText,
                ),
              ),

              const SizedBox(height: 22),

              buildRecordingCard(),

              const SizedBox(height: 20),

              if (isRecording)
                buildActionButton(
                  onPressed: stopRecording,
                  icon: Icons.stop_circle_rounded,
                  label: 'Stop Recording',
                  color: const Color(0xFFE15F70),
                )
              else if (!isAnalyzing && recordingPath == null)
                buildActionButton(
                  onPressed: startRecording,
                  icon: Icons.mic_rounded,
                  label: 'Start Recording',
                  color: purple,
                ),

              if (recordingPath != null &&
                  !isRecording &&
                  !isAnalyzing) ...[
                buildActionButton(
                  onPressed: analyzeVoice,
                  icon: Icons.psychology_rounded,
                  label: 'Analyse My Voice',
                  color: purple,
                ),

                const SizedBox(height: 12),

                buildActionButton(
                  onPressed: startRecording,
                  icon: Icons.refresh_rounded,
                  label: 'Record Again',
                  color: const Color(0xFF8B83D9),
                ),
              ],

              if (isAnalyzing) ...[
                const SizedBox(height: 10),
                const LinearProgressIndicator(
                  color: purple,
                  backgroundColor: lavender,
                ),
              ],

              const SizedBox(height: 20),

              buildResultCard(),

              const SizedBox(height: 18),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: purple,
                      size: 21,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Speak naturally in a quiet environment. The AI analyses audio patterns to estimate an emotion. This is an experimental prediction, not a clinical assessment.',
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