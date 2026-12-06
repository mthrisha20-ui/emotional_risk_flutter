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

class _ProgressReportScreenState
    extends State<ProgressReportScreen> {
  static const Color background = Color(0xFF0D0E20);
  static const Color panel = Color(0xFF191A31);
  static const Color purple = Color(0xFF6558D3);
  static const Color cyan = Color(0xFF08B9E9);
  static const Color green = Color(0xFF21B99A);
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

  // GENERATE PDF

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

            // SECTION 1: SUMMARY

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

            // SECTION 2: EMOTION DISTRIBUTION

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

            // SECTION 3: FACE AND VOICE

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

            // SECTION 4: QUESTIONNAIRE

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

            // SECTION 5: CLINICAL PARAMETERS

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

            // DISCLAIMER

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No records available. Complete an analysis, questionnaire or clinical entry first.',
          ),
        ),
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not generate report: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          generating = false;
        });
      }
    }
  }

  Widget summaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Progress Report'),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: cyan),
            )
          : RefreshIndicator(
              onRefresh: loadReportData,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Your Progress Report',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Review your saved emotional analysis, '
                    'questionnaire and clinical records.',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: summaryCard(
                          'Face Analysis',
                          faceCount.toString(),
                          Icons.face,
                          purple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: summaryCard(
                          'Voice Analysis',
                          voiceCount.toString(),
                          Icons.mic,
                          cyan,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: summaryCard(
                          'Emotion Records',
                          emotionHistory.length.toString(),
                          Icons.analytics,
                          green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: summaryCard(
                          'Questionnaires',
                          questionnaireHistory.length.toString(),
                          Icons.assignment,
                          orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  summaryCard(
                    'Clinical Measurements',
                    clinicalHistory.length.toString(),
                    Icons.health_and_safety_outlined,
                    green,
                  ),

                  const SizedBox(height: 25),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manual PDF Download',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Tap the button below whenever you want '
                          'to create a report. The Android print '
                          'window will open. Select Save as PDF '
                          'and choose your preferred location.',
                          style: TextStyle(
                            color: Colors.white60,
                            height: 1.6,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed:
                          generating ? null : downloadReport,
                      icon: generating
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.download_rounded),
                      label: Text(
                        generating
                            ? 'Preparing Report...'
                            : 'Download Progress Report',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Center(
                    child: Text(
                      'Your report is generated only when you press '
                      'the download button.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}