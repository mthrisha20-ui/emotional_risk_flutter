import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ProgressReportScreen extends StatefulWidget {
  const ProgressReportScreen({super.key});

  @override
  State<ProgressReportScreen> createState() =>
      _ProgressReportScreenState();
}

class _ProgressReportScreenState extends State<ProgressReportScreen> {
  // Lavender theme
  static const Color background = Color(0xFFF7F5FF);
  static const Color white = Colors.white;
  static const Color purple = Color(0xFF6558D3);
  static const Color lavender = Color(0xFFEDEAFF);
  static const Color darkText = Color(0xFF292641);
  static const Color muted = Color(0xFF85819C);
  static const Color green = Color(0xFF21B99A);
  static const Color cyan = Color(0xFF08B9E9);
  static const Color orange = Color(0xFFFF9C25);

  static const String clinicalKey =
      'clinical_parameters_history';

  List<Map<String, dynamic>> emotionHistory = [];
  List<Map<String, dynamic>> questionnaireHistory = [];
  List<Map<String, dynamic>> clinicalHistory = [];

  bool loading = true;
  bool generating = false;

  @override
  void initState() {
    super.initState();
    loadReportData();
  }

  // LOAD ALL SAVED DATA

  Future<void> loadReportData() async {
    final prefs = await SharedPreferences.getInstance();

    final emotionRecords =
        prefs.getStringList('emotion_history') ?? [];

    final questionnaireRecords =
        prefs.getStringList('questionnaire_history') ?? [];

    final clinicalRecords =
        prefs.getStringList(clinicalKey) ?? [];

    final emotions = decodeRecords(emotionRecords);
    final questionnaires = decodeRecords(questionnaireRecords);
    final clinical = decodeRecords(clinicalRecords);

    if (!mounted) return;

    setState(() {
      emotionHistory = emotions;
      questionnaireHistory = questionnaires;
      clinicalHistory = clinical;
      loading = false;
    });
  }

  List<Map<String, dynamic>> decodeRecords(
    List<String> records,
  ) {
    final List<Map<String, dynamic>> result = [];

    for (final item in records) {
      try {
        final decoded = jsonDecode(item);

        if (decoded is Map) {
          result.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }

    return result;
  }

  // COUNTS

  int get faceCount {
    return emotionHistory.where((record) {
      return (record['source'] ?? '')
              .toString()
              .toLowerCase() ==
          'face';
    }).length;
  }

  int get voiceCount {
    return emotionHistory.where((record) {
      return (record['source'] ?? '')
              .toString()
              .toLowerCase() ==
          'voice';
    }).length;
  }

  Map<String, int> get emotionCounts {
    final Map<String, int> counts = {};

    for (final record in emotionHistory) {
      final emotion =
          (record['emotion'] ?? 'Unknown').toString();

      counts[emotion] = (counts[emotion] ?? 0) + 1;
    }

    return counts;
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Unavailable';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;

      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$day/$month/$year $hour:$minute $period';
    } catch (_) {
      return value.toString();
    }
  }

  // PDF GENERATION
  // Existing report sections and saved-data structure preserved.

  Future<Uint8List> generatePdf() async {
    final document = pw.Document();

    final emotions = emotionCounts;

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(35),

        header: (context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(bottom: 15),
            child: pw.Text(
              'MINDCARE AI',
              style: pw.TextStyle(
                fontSize: 11,
                color: PdfColors.deepPurple,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          );
        },

        footer: (context) {
          return pw.Container(
            alignment: pw.Alignment.center,
            margin: const pw.EdgeInsets.only(top: 15),
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.grey,
              ),
            ),
          );
        },

        build: (context) {
          return [
            pw.Center(
              child: pw.Text(
                'EMOTIONAL PROGRESS REPORT',
                style: pw.TextStyle(
                  fontSize: 19,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.deepPurple,
                ),
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                'AI-Based Emotional Difficulty Risk Detection '
                'and Support System',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                'Generated: ${formatDate(DateTime.now().toIso8601String())}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
            ),

            pw.Divider(),

            pw.SizedBox(height: 12),

            pw.Text(
              '1. OVERALL SUMMARY',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple,
              ),
            ),

            pw.SizedBox(height: 10),

            pw.TableHelper.fromTextArray(
              headers: ['Category', 'Total Records'],
              data: [
                ['Face Analysis', faceCount.toString()],
                ['Voice Analysis', voiceCount.toString()],
                [
                  'Total Emotion Records',
                  emotionHistory.length.toString(),
                ],
                [
                  'Questionnaire Assessments',
                  questionnaireHistory.length.toString(),
                ],
                [
                  'Clinical Measurements',
                  clinicalHistory.length.toString(),
                ],
              ],
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.deepPurple,
              ),
              cellPadding: const pw.EdgeInsets.all(8),
            ),

            pw.SizedBox(height: 22),

            pw.Text(
              '2. EMOTION DISTRIBUTION',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple,
              ),
            ),

            pw.SizedBox(height: 10),

            if (emotions.isEmpty)
              pw.Text('No emotion records available.')
            else
              ...emotions.entries.map((entry) {
                final percentage =
                    entry.value / emotionHistory.length;

                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 9),
                  child: pw.Column(
                    crossAxisAlignment:
                        pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment:
                            pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            entry.key,
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                          pw.Text(
                            '${entry.value} records '
                            '(${(percentage * 100).toStringAsFixed(1)}%)',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Container(
                        height: 8,
                        width: 250,
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey300,
                          borderRadius:
                              pw.BorderRadius.circular(3),
                        ),
                        child: pw.Align(
                          alignment: pw.Alignment.centerLeft,
                          child: pw.Container(
                            height: 8,
                            width: 250 * percentage,
                            decoration: pw.BoxDecoration(
                              color: PdfColors.deepPurple,
                              borderRadius:
                                  pw.BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

            pw.SizedBox(height: 20),

            pw.Text(
              '3. FACIAL AND VOICE ANALYSIS RECORDS',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple,
              ),
            ),

            pw.SizedBox(height: 10),

            if (emotionHistory.isEmpty)
              pw.Text(
                'No facial or voice analysis records available.',
              )
            else
              pw.TableHelper.fromTextArray(
                headers: [
                  'Date and Time',
                  'Source',
                  'Emotion',
                  'Confidence',
                ],
                data: emotionHistory.map((record) {
                  final confidence = record['confidence'];

                  return [
                    formatDate(record['date']),
                    (record['source'] ?? 'Unknown').toString(),
                    (record['emotion'] ?? 'Unknown').toString(),
                    confidence == null
                        ? 'Unavailable'
                        : confidence.toString(),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                  fontSize: 8,
                ),
                cellStyle: const pw.TextStyle(fontSize: 8),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.deepPurple,
                ),
                cellPadding: const pw.EdgeInsets.all(6),
              ),

            pw.SizedBox(height: 22),

            pw.Text(
              '4. QUESTIONNAIRE ASSESSMENT HISTORY',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple,
              ),
            ),

            pw.SizedBox(height: 10),

            if (questionnaireHistory.isEmpty)
              pw.Text('No questionnaire assessments available.')
            else
              ...questionnaireHistory.map((record) {
                final responses = record['responses'] is List
                    ? record['responses'] as List
                    : [];

                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 15),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(
                      color: PdfColors.grey400,
                    ),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment:
                        pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Assessment Date: ${formatDate(record['date'])}',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Score: ${record['totalScore'] ?? 0} / '
                        '${record['maximumScore'] ?? 40}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'Summary: ${record['summary'] ?? 'Unavailable'}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.SizedBox(height: 10),
                      if (responses.isNotEmpty)
                        pw.TableHelper.fromTextArray(
                          headers: [
                            'Category',
                            'Answer',
                            'Score',
                          ],
                          data: responses.map((item) {
                            if (item is! Map) {
                              return ['', '', ''];
                            }

                            return [
                              (item['category'] ?? '').toString(),
                              (item['answer'] ?? '').toString(),
                              (item['score'] ?? '').toString(),
                            ];
                          }).toList(),
                          headerStyle: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 8,
                          ),
                          cellStyle:
                              const pw.TextStyle(fontSize: 8),
                          cellPadding:
                              const pw.EdgeInsets.all(5),
                        ),
                    ],
                  ),
                );
              }),

            pw.SizedBox(height: 22),

            pw.Text(
              '5. CLINICAL PARAMETERS HISTORY',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple,
              ),
            ),

            pw.SizedBox(height: 10),

            if (clinicalHistory.isEmpty)
              pw.Text(
                'No clinical parameter records available.',
              )
            else
              ...clinicalHistory.map((record) {
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 12),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(
                      color: PdfColors.grey400,
                    ),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment:
                        pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Recorded: ${formatDate(record['date'])}',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 8),

                      pw.TableHelper.fromTextArray(
                        headers: [
                          'Parameter',
                          'Recorded Value',
                        ],
                        data: [
                          [
                            'Heart Rate',
                            '${record['heartRate'] ?? 'N/A'} BPM',
                          ],
                          [
                            'Blood Pressure',
                            '${record['systolic'] ?? 'N/A'}/'
                                '${record['diastolic'] ?? 'N/A'} mmHg',
                          ],
                          [
                            'SpO₂',
                            '${record['spo2'] ?? 'N/A'}%',
                          ],
                          [
                            'Sleep Duration',
                            '${record['sleepDuration'] ?? 'N/A'} hours',
                          ],
                          [
                            'Height',
                            '${record['height'] ?? 'N/A'} cm',
                          ],
                          [
                            'Weight',
                            '${record['weight'] ?? 'N/A'} kg',
                          ],
                        ],
                        headerStyle: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                          fontSize: 8,
                        ),
                        cellStyle:
                            const pw.TextStyle(fontSize: 9),
                        headerDecoration:
                            const pw.BoxDecoration(
                          color: PdfColors.deepPurple,
                        ),
                        cellPadding:
                            const pw.EdgeInsets.all(6),
                      ),
                    ],
                  ),
                );
              }),

            pw.SizedBox(height: 20),

            pw.Divider(),

            pw.Text(
              '6. IMPORTANT NOTE',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 6),

            pw.Text(
              'This report presents recorded facial emotion '
              'predictions, voice emotion predictions, questionnaire '
              'responses and manually entered clinical measurements. '
              'These results are intended for informational and '
              'progress-monitoring purposes only. They are not a '
              'clinical diagnosis or a substitute for assessment by '
              'a qualified healthcare professional.',
              style: const pw.TextStyle(
                fontSize: 9,
                lineSpacing: 3,
              ),
            ),
          ];
        },
      ),
    );

    return document.save();
  }

  // MANUAL PDF DOWNLOAD

  Future<void> downloadReport() async {
    if (emotionHistory.isEmpty &&
        questionnaireHistory.isEmpty &&
        clinicalHistory.isEmpty) {
      showMessage(
        'No records available. Complete an analysis, questionnaire or clinical entry first.',
      );
      return;
    }

    setState(() {
      generating = true;
    });

    try {
      await Printing.layoutPdf(
        name: 'MindCare_AI_Progress_Report.pdf',
        onLayout: (format) async {
          return generatePdf();
        },
      );
    } catch (error) {
      if (!mounted) return;

      showMessage('Could not generate report: $error');
    } finally {
      if (mounted) {
        setState(() {
          generating = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: darkText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // SUMMARY CARD

  Widget summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: lavender),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: darkText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: muted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget reportCategoryCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required int count,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: lavender),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: lavender),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.insert_chart_outlined,
            size: 45,
            color: purple,
          ),
          SizedBox(height: 12),
          Text(
            'No report data available yet.',
            style: TextStyle(
              color: darkText,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Complete an analysis or assessment to see your progress here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalRecords = emotionHistory.length +
        questionnaireHistory.length +
        clinicalHistory.length;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Progress Report',
          style: TextStyle(
            color: darkText,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: darkText),
        actions: [
          IconButton(
            onPressed: loadReportData,
            tooltip: 'Refresh report',
            icon: const Icon(
              Icons.refresh_rounded,
              color: purple,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: purple),
            )
          : RefreshIndicator(
              onRefresh: loadReportData,
              color: purple,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                children: [
                  // HEADER
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF6558D3),
                          Color(0xFF9488E9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 55,
                          width: 55,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.insert_chart_outlined_rounded,
                            size: 30,
                            color: white,
                          ),
                        ),
                        const SizedBox(width: 15),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Progress Report',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: white,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Review your saved emotional analysis, '
                                'questionnaire and clinical records.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  sectionHeading(
                    'Progress Overview',
                    'A summary of your saved assessment records.',
                  ),

                  const SizedBox(height: 15),

                  // SUMMARY CARDS
                  Row(
                    children: [
                      Expanded(
                        child: summaryCard(
                          title: 'Face Analysis',
                          value: faceCount.toString(),
                          icon: Icons.face_retouching_natural,
                          color: purple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: summaryCard(
                          title: 'Voice Analysis',
                          value: voiceCount.toString(),
                          icon: Icons.mic_none_rounded,
                          color: cyan,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: summaryCard(
                          title: 'Emotion Records',
                          value: emotionHistory.length.toString(),
                          icon: Icons.mood_outlined,
                          color: green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: summaryCard(
                          title: 'Questionnaires',
                          value: questionnaireHistory.length.toString(),
                          icon: Icons.assignment_outlined,
                          color: orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  summaryCard(
                    title: 'Clinical Measurements',
                    value: clinicalHistory.length.toString(),
                    icon: Icons.health_and_safety_outlined,
                    color: green,
                  ),

                  const SizedBox(height: 27),

                  // REPORT CONTENT
                  sectionHeading(
                    'Report Contents',
                    'The following records are included in your report.',
                  ),

                  const SizedBox(height: 15),

                  reportCategoryCard(
                    title: 'Facial Emotion Analysis',
                    description: 'Recorded facial emotion predictions',
                    icon: Icons.face,
                    color: purple,
                    count: faceCount,
                  ),

                  reportCategoryCard(
                    title: 'Voice Emotion Analysis',
                    description: 'Recorded voice emotion predictions',
                    icon: Icons.mic,
                    color: cyan,
                    count: voiceCount,
                  ),

                  reportCategoryCard(
                    title: 'Questionnaire Assessments',
                    description: 'Saved questions, answers and scores',
                    icon: Icons.assignment_outlined,
                    color: orange,
                    count: questionnaireHistory.length,
                  ),

                  reportCategoryCard(
                    title: 'Clinical Measurements',
                    description: 'Saved manually entered measurements',
                    icon: Icons.health_and_safety_outlined,
                    color: green,
                    count: clinicalHistory.length,
                  ),

                  const SizedBox(height: 12),

                  // TOTAL RECORDS
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.folder_open_outlined,
                          color: purple,
                          size: 25,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Total Saved Records',
                            style: TextStyle(
                              color: darkText,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          totalRecords.toString(),
                          style: const TextStyle(
                            color: purple,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 27),

                  // PDF DOWNLOAD SECTION
                  Container(
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: lavender),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 43,
                              width: 43,
                              decoration: BoxDecoration(
                                color: lavender,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.picture_as_pdf_outlined,
                                color: purple,
                                size: 23,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Manual PDF Download',
                                style: TextStyle(
                                  color: darkText,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 13),

                        const Text(
                          'Generate a complete report containing your '
                          'saved face and voice analysis, questionnaire '
                          'assessments and clinical measurements.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: lavender.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: purple,
                                size: 18,
                              ),
                              SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Tap Download Report to open the print '
                                  'window. Select Save as PDF and choose '
                                  'your preferred location.',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        SizedBox(
                          width: double.infinity,
                          height: 53,
                          child: ElevatedButton.icon(
                            onPressed:
                                generating ? null : downloadReport,
                            icon: generating
                                ? const SizedBox(
                                    height: 19,
                                    width: 19,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.download_rounded,
                                  ),
                            label: Text(
                              generating
                                  ? 'Preparing Report...'
                                  : 'Download Progress Report',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: purple,
                              foregroundColor: white,
                              disabledBackgroundColor:
                                  purple.withValues(alpha: 0.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  if (totalRecords == 0)
                    emptyState()
                  else
                    const Center(
                      child: Text(
                        'Your report is generated only when you press '
                        'the download button.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
                        ),
                      ),
                    ),

                  const SizedBox(height: 18),

                  // DISCLAIMER
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: lavender.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: purple,
                          size: 19,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This report is intended for informational '
                            'and progress-monitoring purposes only. '
                            'It does not provide a medical diagnosis.',
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                              height: 1.5,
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