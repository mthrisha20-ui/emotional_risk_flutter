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

  final String apiUrl = 'http://10.0.2.2:5000/predict';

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

      setState(() {
        isRecording = true;
        recordingPath = null;
        predictedEmotion = null;
        status = 'Recording... Speak clearly';
      });
    } catch (e) {
      setState(() {
        status = 'Recording error: $e';
      });
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await recorder.stop();

      setState(() {
        isRecording = false;
        recordingPath = path;
        status = path != null
            ? 'Recording saved! Ready for analysis.'
            : 'Recording was not saved';
      });
    } catch (e) {
      setState(() {
        isRecording = false;
        status = 'Error stopping recording: $e';
      });
    }
  }

  Future<void> analyzeVoice() async {
    if (recordingPath == null) return;

    setState(() {
      isAnalyzing = true;
      predictedEmotion = null;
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
        // Get predicted emotion from Python API.
        final rawEmotion = data['emotion'].toString();

        // Convert sad to Sad, happy to Happy, etc.
        final emotion = rawEmotion.isNotEmpty
            ? rawEmotion[0].toUpperCase() +
                rawEmotion.substring(1).toLowerCase()
            : 'Unknown';

        // Save voice prediction into shared emotion history.
        await EmotionHistory.savePrediction(
          emotion: emotion,
          confidence:
              (data['confidence'] as num?)?.toDouble() ?? 0.0,
              source: 'Voice',
        );

        if (!mounted) return;

        setState(() {
          predictedEmotion = emotion;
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

  @override
  void dispose() {
    recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E20),
      appBar: AppBar(
        backgroundColor: const Color(0xFF191A31),
        foregroundColor: Colors.white,
        title: const Text('Voice Emotion Analysis'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.graphic_eq,
                  size: 100,
                  color: Color(0xFF08B9E9),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Voice Recording',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF08B9E9),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 35),

                if (isRecording)
                  ElevatedButton.icon(
                    onPressed: stopRecording,
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop Recording'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 16,
                      ),
                    ),
                  )
                else if (!isAnalyzing)
                  ElevatedButton.icon(
                    onPressed: startRecording,
                    icon: const Icon(Icons.mic),
                    label: const Text('Start Recording'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6558D3),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 16,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                if (recordingPath != null && !isRecording)
                  ElevatedButton.icon(
                    onPressed: isAnalyzing ? null : analyzeVoice,
                    icon: const Icon(Icons.psychology),
                    label: const Text('Analyse My Voice'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF08B9E9),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 16,
                      ),
                    ),
                  ),

                if (isAnalyzing) ...[
                  const SizedBox(height: 25),
                  const CircularProgressIndicator(
                    color: Color(0xFF08B9E9),
                  ),
                ],

                if (predictedEmotion != null) ...[
                  const SizedBox(height: 30),
                  const Text(
                    'Predicted Voice Emotion',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    predictedEmotion!.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF08B9E9),
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'This is an experimental AI prediction, '
                    'not a clinical assessment.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}