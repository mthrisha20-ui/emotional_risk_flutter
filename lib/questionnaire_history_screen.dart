import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuestionnaireHistoryScreen extends StatefulWidget {
  const QuestionnaireHistoryScreen({super.key});

  @override
  State<QuestionnaireHistoryScreen> createState() =>
      _QuestionnaireHistoryScreenState();
}

class _QuestionnaireHistoryScreenState
    extends State<QuestionnaireHistoryScreen> {
  static const Color background = Color(0xFF0D0E20);
  static const Color panel = Color(0xFF191A31);
  static const Color cyan = Color(0xFF08B9E9);
  static const Color purple = Color(0xFF6558D3);
  static const Color orange = Color(0xFFFF9C25);

  List<Map<String, dynamic>> history = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();

    final savedHistory =
        prefs.getStringList('questionnaire_history') ?? [];

    final List<Map<String, dynamic>> records = [];

    for (final item in savedHistory) {
      try {
        final decoded = jsonDecode(item);

        if (decoded is Map) {
          records.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {
        // Skip any invalid saved record.
      }
    }

    if (!mounted) return;

    setState(() {
      history = records;
      isLoading = false;
    });
  }

  String formatDate(String date) {
    try {
      final parsed = DateTime.parse(date).toLocal();

      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year;

      final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
      final minute = parsed.minute.toString().padLeft(2, '0');
      final period = parsed.hour >= 12 ? 'PM' : 'AM';

      return '$day/$month/$year  $hour:$minute $period';
    } catch (_) {
      return 'Date unavailable';
    }
  }

  Future<void> clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: panel,
          title: const Text('Clear Questionnaire History?'),
          content: const Text(
            'All saved questionnaire responses will be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Clear',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('questionnaire_history');

      await loadHistory();
    }
  }

  void showDetails(Map<String, dynamic> record) {
    final responses = record['responses'] is List
        ? record['responses'] as List
        : [];

    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Assessment Details',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatDate((record['date'] ?? '').toString()),
                    style: const TextStyle(color: Colors.white54),
                  ),
                  const SizedBox(height: 20),

                  ...responses.map((item) {
                    if (item is! Map) {
                      return const SizedBox.shrink();
                    }

                    final response =
                        Map<String, dynamic>.from(item);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (response['category'] ?? '').toString(),
                            style: const TextStyle(
                              color: cyan,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            (response['question'] ?? '').toString(),
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Answer: ${(response['answer'] ?? '').toString()}',
                            style: const TextStyle(
                              color: orange,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Questionnaire History'),
        actions: [
          IconButton(
            onPressed: history.isEmpty ? null : clearHistory,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear history',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: cyan),
            )
          : history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.assignment_outlined,
                        size: 65,
                        color: Colors.white38,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'No questionnaire history yet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Complete an assessment to see your results here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadHistory,
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Text(
                        '${history.length} completed assessment(s)',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 18),

                      ...history.map((record) {
                        final score =
                            (record['totalScore'] as num?)?.toInt() ?? 0;

                        final maximum =
                            (record['maximumScore'] as num?)?.toInt() ?? 40;

                        final percentage =
                            (record['percentage'] as num?)?.toDouble() ?? 0;

                        final summary =
                            (record['summary'] ?? '').toString();

                        final date =
                            (record['date'] ?? '').toString();

                        return InkWell(
                          onTap: () => showDetails(record),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: panel,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: purple.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      backgroundColor: Color(0x336558D3),
                                      child: Icon(
                                        Icons.assignment_rounded,
                                        color: cyan,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Self Assessment',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            formatDate(date),
                                            style: const TextStyle(
                                              color: Colors.white54,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white54,
                                      size: 15,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                Text(
                                  '$score / $maximum',
                                  style: const TextStyle(
                                    fontSize: 27,
                                    color: cyan,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: (percentage / 100)
                                        .clamp(0.0, 1.0),
                                    minHeight: 7,
                                    backgroundColor: background,
                                    color: orange,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  summary,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  'Tap to view all answers',
                                  style: TextStyle(
                                    color: cyan,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
    );
  }
}