import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() =>
      _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final Map<int, int> answers = {};

  int currentQuestion = 0;
  bool isLoading = true;

  List<Map<String, String>> selectedQuestions = [];

  static const String historyKey = 'questionnaire_history';
  static const String usedCombinationsKey =
      'questionnaire_used_combinations';

  static const Color background = Color(0xFFF7F5FF);
  static const Color purple = Color(0xFF6558D3);
  static const Color lavender = Color(0xFFEDEAFF);
  static const Color darkText = Color(0xFF292641);
  static const Color muted = Color(0xFF85819C);
  static const Color green = Color(0xFF21B99A);

  final List<Map<String, String>> questionBank = [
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
    {
      'category': 'Confidence',
      'question': 'How often have you doubted your abilities?',
    },
    {
      'category': 'Motivation',
      'question': 'How often have you struggled to stay motivated?',
    },
    {
      'category': 'Irritability',
      'question': 'How often have you felt easily irritated?',
    },
    {
      'category': 'Loneliness',
      'question': 'How often have you experienced feelings of loneliness?',
    },
    {
      'category': 'Decision Making',
      'question': 'How often have you struggled to make decisions?',
    },
    {
      'category': 'Worry',
      'question': 'How often have you worried about things beyond your control?',
    },
    {
      'category': 'Physical Tension',
      'question': 'How often have you experienced physical tension?',
    },
    {
      'category': 'Daily Activities',
      'question': 'How often have daily activities felt difficult to manage?',
    },
    {
      'category': 'Positive Thinking',
      'question': 'How often have you struggled to think positively?',
    },
    {
      'category': 'Emotional Balance',
      'question': 'How often have your emotions felt difficult to balance?',
    },
    {
      'category': 'Rest',
      'question': 'How often have you felt unable to get proper rest?',
    },
    {
      'category': 'Memory',
      'question': 'How often have you experienced difficulty remembering things?',
    },
    {
      'category': 'Overthinking',
      'question': 'How often have you found yourself overthinking situations?',
    },
    {
      'category': 'Well-being',
      'question': 'How often have you felt emotionally exhausted?',
    },
  ];

  final List<String> options = [
    'Never',
    'Rarely',
    'Sometimes',
    'Often',
    'Almost Always',
  ];

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    final prefs = await SharedPreferences.getInstance();

    final usedCombinations =
        prefs.getStringList(usedCombinationsKey) ?? [];

    final random = Random();

    final indices = List.generate(
      questionBank.length,
      (index) => index,
    );

    List<int> chosenIndices = [];

    for (int attempt = 0; attempt < 500; attempt++) {
      indices.shuffle(random);

      chosenIndices = indices.take(5).toList();

      final sortedIndices = List<int>.from(chosenIndices)..sort();

      final combination = sortedIndices.join(',');

      if (!usedCombinations.contains(combination)) {
        break;
      }

      if (attempt == 499) {
        usedCombinations.clear();
      }
    }

    selectedQuestions = chosenIndices
        .map((index) => questionBank[index])
        .toList();

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> submitQuestionnaire() async {
    if (answers.length != 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all 5 questions.'),
        ),
      );
      return;
    }

    int totalScore = 0;

    for (final score in answers.values) {
      totalScore += score;
    }

    const int maximumScore = 20;

    final double percentage =
        (totalScore / maximumScore) * 100;

    String summary;

    if (totalScore <= 5) {
      summary = 'Low frequency of reported difficulties';
    } else if (totalScore <= 10) {
      summary = 'Some emotional difficulties reported';
    } else if (totalScore <= 15) {
      summary = 'Moderate frequency of reported difficulties';
    } else {
      summary = 'High frequency of reported difficulties';
    }

    final responses = <Map<String, dynamic>>[];

    for (int i = 0; i < selectedQuestions.length; i++) {
      responses.add({
        'category': selectedQuestions[i]['category'],
        'question': selectedQuestions[i]['question'],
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
        prefs.getStringList(historyKey) ?? [];

    savedHistory.insert(0, jsonEncode(record));

    if (savedHistory.length > 100) {
      savedHistory.removeRange(100, savedHistory.length);
    }

    await prefs.setStringList(historyKey, savedHistory);

    final usedCombinations =
        prefs.getStringList(usedCombinationsKey) ?? [];

    final selectedIndices = selectedQuestions
        .map((question) => questionBank.indexOf(question))
        .toList()
      ..sort();

    final combination = selectedIndices.join(',');

    if (!usedCombinations.contains(combination)) {
      usedCombinations.add(combination);
    }

    await prefs.setStringList(
      usedCombinationsKey,
      usedCombinations,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Assessment Completed',
            style: TextStyle(
              color: darkText,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$totalScore / $maximumScore',
                style: const TextStyle(
                  fontSize: 32,
                  color: purple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                summary,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'This is an informational self-assessment result, '
                'not a medical diagnosis.',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  void nextQuestion() {
    if (!answers.containsKey(currentQuestion)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an answer first.'),
        ),
      );
      return;
    }

    if (currentQuestion < 4) {
      setState(() {
        currentQuestion++;
      });
    } else {
      submitQuestionnaire();
    }
  }

  void previousQuestion() {
    if (currentQuestion > 0) {
      setState(() {
        currentQuestion--;
      });
    }
  }

  Widget buildOption(int index) {
    final bool isSelected =
        answers[currentQuestion] == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: InkWell(
        onTap: () {
          setState(() {
            answers[currentQuestion] = index;
          });
        },
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            color: isSelected ? lavender : Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isSelected ? purple : const Color(0xFFE8E5F1),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSelected ? purple : muted,
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  options[index],
                  style: TextStyle(
                    color: darkText,
                    fontSize: 14,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: purple,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(
          child: CircularProgressIndicator(color: purple),
        ),
      );
    }

    final question = selectedQuestions[currentQuestion];

    final progress = (currentQuestion + 1) / 5;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: darkText,
        elevation: 0,
        title: const Text(
          'Emotional Self Assessment',
          style: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Questionnaire',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Take a moment to reflect on how you feel.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question ${currentQuestion + 1} of 5',
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}% completed',
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: lavender,
                      color: purple,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: purple.withValues(alpha: 0.10),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withValues(alpha: 0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'QUESTION ${currentQuestion + 1}',
                          style: const TextStyle(
                            color: purple,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        question['category']!,
                        style: const TextStyle(
                          color: purple,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        question['question']!,
                        style: const TextStyle(
                          color: darkText,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 28),

                      const Text(
                        'Choose your answer',
                        style: TextStyle(
                          color: muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ...List.generate(
                        options.length,
                        (index) => buildOption(index),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Row(
                children: [
                  if (currentQuestion > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: previousQuestion,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: purple,
                          side: const BorderSide(color: purple),
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text(
                          'Previous',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  Expanded(
                    child: ElevatedButton(
                      onPressed: nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        currentQuestion == 4
                            ? 'Submit Assessment'
                            : 'Next',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}