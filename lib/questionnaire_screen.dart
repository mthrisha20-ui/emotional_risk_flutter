import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() =>
      _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final Map<int, int> answers = {};

  final List<Map<String, String>> questions = [
    {
      'category': 'Mood',
      'question': 'How often have you felt sad or low recently?',
    },
    {
      'category': 'Stress',
      'question': 'How often have you felt stressed or overwhelmed?',
    },
    {
      'category': 'Sleep',
      'question': 'How often have you experienced difficulty sleeping?',
    },
    {
      'category': 'Energy',
      'question': 'How often have you felt tired or lacking energy?',
    },
    {
      'category': 'Concentration',
      'question': 'How often have you had difficulty concentrating?',
    },
    {
      'category': 'Anxiety',
      'question': 'How often have you felt worried or anxious?',
    },
    {
      'category': 'Interest',
      'question': 'How often have you lost interest in activities?',
    },
    {
      'category': 'Social Connection',
      'question': 'How often have you felt socially disconnected?',
    },
    {
      'category': 'Relaxation',
      'question': 'How often have you found it difficult to relax?',
    },
    {
      'category': 'Emotional Control',
      'question': 'How often have you struggled to manage emotions?',
    },
  ];

  final List<String> options = [
    'Never',
    'Rarely',
    'Sometimes',
    'Often',
    'Almost Always',
  ];

  static const Color background = Color(0xFF0D0E20);
  static const Color panel = Color(0xFF191A31);
  static const Color purple = Color(0xFF6558D3);
  static const Color cyan = Color(0xFF08B9E9);

  Future<void> submitQuestionnaire() async {
    if (answers.length != questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all questions before submitting.'),
        ),
      );
      return;
    }

    int totalScore = 0;

    for (final score in answers.values) {
      totalScore += score;
    }

    final int maximumScore = questions.length * 4;
    final double percentage = (totalScore / maximumScore) * 100;

    String summary;

    if (totalScore <= 10) {
      summary = 'Low frequency of reported difficulties';
    } else if (totalScore <= 20) {
      summary = 'Some emotional difficulties reported';
    } else if (totalScore <= 30) {
      summary = 'Moderate frequency of reported difficulties';
    } else {
      summary = 'High frequency of reported difficulties';
    }

    final responses = <Map<String, dynamic>>[];

    for (int i = 0; i < questions.length; i++) {
      responses.add({
        'category': questions[i]['category'],
        'question': questions[i]['question'],
        'answer': options[answers[i]!],
        'score': answers[i],
      });
    }

    final record = {
      'date': DateTime.now().toIso8601String(),
      'totalScore': totalScore,
      'maximumScore': maximumScore,
      'percentage': percentage,
      'summary': summary,
      'responses': responses,
    };

    final prefs = await SharedPreferences.getInstance();

    final savedHistory =
        prefs.getStringList('questionnaire_history') ?? [];

    savedHistory.insert(0, jsonEncode(record));

    if (savedHistory.length > 100) {
      savedHistory.removeRange(100, savedHistory.length);
    }

    await prefs.setStringList(
      'questionnaire_history',
      savedHistory,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: panel,
          title: const Text(
            'Assessment Completed',
            style: TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$totalScore / $maximumScore',
                style: const TextStyle(
                  fontSize: 30,
                  color: cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                summary,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              const Text(
                'This is an informational self-assessment result, '
                'not a medical diagnosis.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context, true);
              },
              child: const Text(
                'Done',
                style: TextStyle(color: cyan),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = answers.length / questions.length;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Emotional Self Assessment'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Questionnaire',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${answers.length} of ${questions.length} questions answered',
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: panel,
                  color: cyan,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final question = questions[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: purple.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QUESTION ${index + 1}',
                        style: const TextStyle(
                          color: cyan,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        question['category']!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        question['question']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 15),

                      ...List.generate(options.length, (optionIndex) {
                        final isSelected =
                            answers[index] == optionIndex;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                answers[index] = optionIndex;
                              });
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? purple.withValues(alpha: 0.25)
                                    : background,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? cyan : Colors.white12,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: isSelected ? cyan : Colors.white54,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    options[optionIndex],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: submitQuestionnaire,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Submit Assessment',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}