class OverallPrediction {
  final double score;
  final String level;

  final String faceEmotion;
  final String voiceEmotion;
  final String questionnaireResult;
  final String sleepResult;

  final bool hasFace;
  final bool hasVoice;
  final bool hasQuestionnaire;
  final bool hasClinical;

  OverallPrediction({
    required this.score,
    required this.level,
    required this.faceEmotion,
    required this.voiceEmotion,
    required this.questionnaireResult,
    required this.sleepResult,
    required this.hasFace,
    required this.hasVoice,
    required this.hasQuestionnaire,
    required this.hasClinical,
  });

  bool get isComplete =>
      hasFace && hasVoice && hasQuestionnaire && hasClinical;

  static double? emotionScore(String emotion) {
    switch (emotion.toLowerCase().trim()) {
      case 'happy':
        return 10;
      case 'neutral':
        return 25;
      case 'surprise':
      case 'surprised':
        return 35;
      case 'sad':
        return 70;
      case 'disgust':
        return 75;
      case 'angry':
        return 80;
      case 'fear':
      case 'fearful':
        return 85;
      default:
        return null;
    }
  }

  static OverallPrediction calculate({
    required List<Map<String, dynamic>> emotionRecords,
    required List<Map<String, dynamic>> questionnaireRecords,
    required List<Map<String, dynamic>> clinicalRecords,
  }) {
    Map<String, dynamic>? latestFace;
    Map<String, dynamic>? latestVoice;

    // Find the latest face and voice records.
    for (final record in emotionRecords) {
      final source =
          (record['source'] ?? '').toString().toLowerCase();

      if (latestFace == null && source.contains('face')) {
        latestFace = record;
      }

      if (latestVoice == null && source.contains('voice')) {
        latestVoice = record;
      }

      if (latestFace != null && latestVoice != null) {
        break;
      }
    }

    final questionnaire = questionnaireRecords.isNotEmpty
        ? questionnaireRecords.first
        : null;

    final clinical =
        clinicalRecords.isNotEmpty ? clinicalRecords.first : null;

    final faceEmotion =
        (latestFace?['emotion'] ?? 'Not available').toString();

    final voiceEmotion =
        (latestVoice?['emotion'] ?? 'Not available').toString();

    final faceValue = latestFace == null
        ? null
        : emotionScore(faceEmotion);

    final voiceValue = latestVoice == null
        ? null
        : emotionScore(voiceEmotion);

    // Questionnaire score: current maximum is 20.
    double? questionnaireValue;

    if (questionnaire != null) {
      final total = double.tryParse(
        (questionnaire['totalScore'] ?? '').toString(),
      );

      final maximum = double.tryParse(
            (questionnaire['maximumScore'] ?? 20).toString(),
          ) ??
          20;

      if (total != null && maximum > 0) {
        questionnaireValue =
            ((total / maximum) * 100).clamp(0, 100).toDouble();
      }
    }

    // Sleep duration indicator.
    double? sleepValue;

    if (clinical != null) {
      final sleep = double.tryParse(
        (clinical['sleepDuration'] ?? '').toString(),
      );

      if (sleep != null && sleep >= 0 && sleep <= 24) {
        if (sleep < 5) {
          sleepValue = 90;
        } else if (sleep < 6) {
          sleepValue = 75;
        } else if (sleep < 7) {
          sleepValue = 55;
        } else if (sleep <= 9) {
          sleepValue = 15;
        } else {
          sleepValue = 35;
        }
      }
    }

    final complete = faceValue != null &&
        voiceValue != null &&
        questionnaireValue != null &&
        sleepValue != null;

    double combinedScore = 0;
    String level = 'Assessment Incomplete';

    if (complete) {
      combinedScore = (faceValue * 0.25) +
          (voiceValue * 0.25) +
          (questionnaireValue * 0.40) +
          (sleepValue * 0.10);

      if (combinedScore <= 33) {
        level = 'Low';
      } else if (combinedScore <= 66) {
        level = 'Moderate';
      } else {
        level = 'High';
      }
    }

    return OverallPrediction(
      score: combinedScore,
      level: level,
      faceEmotion: faceEmotion,
      voiceEmotion: voiceEmotion,
      questionnaireResult: questionnaire == null
          ? 'Not completed'
          : '${questionnaire['totalScore'] ?? 'Unknown'}/'
              '${questionnaire['maximumScore'] ?? 20}',
      sleepResult: clinical == null
          ? 'Not recorded'
          : '${clinical['sleepDuration'] ?? 'Unknown'} hours',
      hasFace: faceValue != null,
      hasVoice: voiceValue != null,
      hasQuestionnaire: questionnaireValue != null,
      hasClinical: sleepValue != null,
    );
  }
}