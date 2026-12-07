import 'package:flutter/material.dart';
import 'overall_prediction.dart';

class OverallPredictionCard extends StatelessWidget {
  final List<Map<String, dynamic>> emotionRecords;
  final List<Map<String, dynamic>> questionnaireRecords;
  final List<Map<String, dynamic>> clinicalRecords;

  const OverallPredictionCard({
    super.key,
    required this.emotionRecords,
    required this.questionnaireRecords,
    required this.clinicalRecords,
  });

  static const Color purple = Color(0xFF6558D3);
  static const Color textColor = Color(0xFF29263D);
  static const Color mutedColor = Color(0xFF77748D);

  @override
  Widget build(BuildContext context) {
    final result = OverallPrediction.calculate(
      emotionRecords: emotionRecords,
      questionnaireRecords: questionnaireRecords,
      clinicalRecords: clinicalRecords,
    );

    Color levelColor;

    switch (result.level) {
      case 'Low':
        levelColor = const Color(0xFF159D83);
        break;
      case 'Moderate':
        levelColor = const Color(0xFFDB8518);
        break;
      case 'High':
        levelColor = const Color(0xFFE45D54);
        break;
      default:
        levelColor = mutedColor;
    }

    final missing = <String>[];

    if (!result.hasFace) missing.add('Face analysis');
    if (!result.hasVoice) missing.add('Voice analysis');
    if (!result.hasQuestionnaire) missing.add('Questionnaire');
    if (!result.hasClinical) missing.add('Clinical parameters');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEAE7F3)),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEAFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.analytics_outlined,
                  color: purple,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Assessment',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Combined emotional difficulty indicator',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          if (result.isComplete) ...[
            Center(
              child: Column(
                children: [
                  Text(
                    '${result.score.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: levelColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: levelColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${result.level} Indicator',
                      style: TextStyle(
                        color: levelColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: result.score / 100,
                minHeight: 9,
                backgroundColor: const Color(0xFFEAE7F5),
                valueColor: AlwaysStoppedAnimation<Color>(levelColor),
              ),
            ),
          ] else ...[
            const Text(
              'Your combined assessment is not ready yet.',
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Complete the following assessments to calculate your overall indicator:',
              style: TextStyle(
                color: mutedColor,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            ...missing.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  children: [
                    const Icon(
                      Icons.radio_button_unchecked,
                      color: purple,
                      size: 17,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      item,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),
          const Divider(color: Color(0xFFEAE7F3)),
          const SizedBox(height: 12),

          const Text(
            'Assessment Inputs',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),

          const SizedBox(height: 14),

          _inputRow(
            Icons.face_retouching_natural,
            'Face',
            result.faceEmotion,
            result.hasFace,
          ),

          _inputRow(
            Icons.mic_none,
            'Voice',
            result.voiceEmotion,
            result.hasVoice,
          ),

          _inputRow(
            Icons.quiz_outlined,
            'Questionnaire',
            result.questionnaireResult,
            result.hasQuestionnaire,
          ),

          _inputRow(
            Icons.bedtime_outlined,
            'Sleep duration',
            result.sleepResult,
            result.hasClinical,
          ),

          const SizedBox(height: 12),

          const Text(
            'Weights: Questionnaire 40% • Face 25% • Voice 25% • Sleep 10%',
            style: TextStyle(
              color: mutedColor,
              fontSize: 10,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'This is an experimental project indicator, not a medical diagnosis.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputRow(
    IconData icon,
    String title,
    String value,
    bool available,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Icon(icon, size: 19, color: purple),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: textColor,
                fontSize: 12,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: available ? textColor : mutedColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}