import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AssessmentData {
  final List<Map<String, dynamic>> emotionHistory;
  final List<Map<String, dynamic>> questionnaireHistory;
  final List<Map<String, dynamic>> clinicalHistory;

  AssessmentData({
    required this.emotionHistory,
    required this.questionnaireHistory,
    required this.clinicalHistory,
  });

  // Load all saved data from SharedPreferences.
  static Future<AssessmentData> load() async {
    final prefs = await SharedPreferences.getInstance();

    return AssessmentData(
      emotionHistory: _decodeRecords(
        prefs.getStringList('emotion_history'),
      ),
      questionnaireHistory: _decodeRecords(
        prefs.getStringList('questionnaire_history'),
      ),
      clinicalHistory: _decodeRecords(
        prefs.getStringList('clinical_parameters_history'),
      ),
    );
  }

  // Decode stored JSON records safely.
  static List<Map<String, dynamic>> _decodeRecords(
    List<String>? storedRecords,
  ) {
    if (storedRecords == null) {
      return [];
    }

    final List<Map<String, dynamic>> records = [];

    for (final item in storedRecords) {
      try {
        final decoded = jsonDecode(item);

        if (decoded is Map) {
          records.add(
            Map<String, dynamic>.from(decoded),
          );
        }
      } catch (e) {
        // Skip invalid records.
      }
    }

    return records;
  }

  // Face analysis count.
  int get faceCount {
    return emotionHistory.where((record) {
      return record['source']
              ?.toString()
              .toLowerCase() ==
          'face';
    }).length;
  }

  // Voice analysis count.
  int get voiceCount {
    return emotionHistory.where((record) {
      return record['source']
              ?.toString()
              .toLowerCase() ==
          'voice';
    }).length;
  }

  // Questionnaire count.
  int get questionnaireCount {
    return questionnaireHistory.length;
  }

  // Clinical parameter count.
  int get clinicalCount {
    return clinicalHistory.length;
  }

  // Latest emotion record.
  Map<String, dynamic>? get latestEmotion {
    if (emotionHistory.isEmpty) {
      return null;
    }

    return emotionHistory.first;
  }

  // Latest questionnaire record.
  Map<String, dynamic>? get latestQuestionnaire {
    if (questionnaireHistory.isEmpty) {
      return null;
    }

    return questionnaireHistory.first;
  }

  // Latest clinical record.
  Map<String, dynamic>? get latestClinical {
    if (clinicalHistory.isEmpty) {
      return null;
    }

    return clinicalHistory.first;
  }

  // Total records from all modules.
  int get totalRecords {
    return emotionHistory.length +
        questionnaireHistory.length +
        clinicalHistory.length;
  }

  // Check whether any assessment data exists.
  bool get hasData {
    return totalRecords > 0;
  }
}