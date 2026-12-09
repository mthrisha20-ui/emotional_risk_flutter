import 'dart:convert';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ProgressReportScreen extends StatefulWidget {
  const ProgressReportScreen({super.key});

  @override
  State<ProgressReportScreen> createState() => _ProgressReportScreenState();
}

class _ProgressReportScreenState extends State<ProgressReportScreen> {
  static const Color background = Color(0xFFF7F5FF);
  static const Color white = Colors.white;
  static const Color purple = Color(0xFF6558D3);
  static const Color lavender = Color(0xFFEDEAFF);
  static const Color darkText = Color(0xFF292641);
  static const Color muted = Color(0xFF85819C);
  static const Color green = Color(0xFF21B99A);
  static const Color cyan = Color(0xFF08B9E9);
  static const Color orange = Color(0xFFFF9C25);

  static const String clinicalKey = 'clinical_parameters_history';

  List<Map<String, dynamic>> emotionHistory = [];
  List<Map<String, dynamic>> questionnaireHistory = [];
  List<Map<String, dynamic>> clinicalHistory = [];

  bool loading = true;
  bool generating = false;
  int selectedDays = 7;

  @override
  void initState() {
    super.initState();
    loadReportData();
  }

  Future<void> loadReportData() async {
    if (mounted) setState(() => loading = true);
    final prefs = await SharedPreferences.getInstance();
    final emotions = decodeRecords(prefs.getStringList('emotion_history') ?? []);
    final questionnaires =
        decodeRecords(prefs.getStringList('questionnaire_history') ?? []);
    final clinical = decodeRecords(prefs.getStringList(clinicalKey) ?? []);
    if (!mounted) return;
    setState(() {
      emotionHistory = emotions;
      questionnaireHistory = questionnaires;
      clinicalHistory = clinical;
      loading = false;
    });
  }

  List<Map<String, dynamic>> decodeRecords(List<String> records) {
    final result = <Map<String, dynamic>>[];
    for (final item in records) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map) result.add(Map<String, dynamic>.from(decoded));
      } catch (_) {}
    }
    return result;
  }

  DateTime? recordDate(Map<String, dynamic> record) {
    final raw = record['date'] ?? record['timestamp'] ?? record['createdAt'];
    if (raw == null) return null;
    try {
      if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw).toLocal();
      return DateTime.parse(raw.toString()).toLocal();
    } catch (_) {
      return null;
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Unavailable';
    try {
      final date = DateTime.parse(value.toString()).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      return '$day/$month/${date.year} $hour:$minute ${date.hour >= 12 ? 'PM' : 'AM'}';
    } catch (_) {
      return value.toString();
    }
  }

  String displayValue(dynamic value, {String fallback = 'N/A'}) {
    if (value == null || value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  int get faceCount => emotionHistory.where((r) =>
      r['source']?.toString().toLowerCase() == 'face').length;

  int get voiceCount => emotionHistory.where((r) =>
      r['source']?.toString().toLowerCase() == 'voice').length;

  int get totalRecords =>
      emotionHistory.length + questionnaireHistory.length + clinicalHistory.length;

  Map<String, int> get emotionCounts {
    final counts = <String, int>{};
    for (final record in emotionHistory) {
      final emotion = (record['emotion'] ?? 'Unknown').toString();
      counts[emotion] = (counts[emotion] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, dynamic>? get latestFace => _latestEmotion('face');
  Map<String, dynamic>? get latestVoice => _latestEmotion('voice');
  Map<String, dynamic>? _latestEmotion(String source) {
    for (final record in emotionHistory) {
      if (record['source']?.toString().toLowerCase() == source) return record;
    }
    return null;
  }

  Map<String, dynamic>? get latestQuestionnaire =>
      questionnaireHistory.isEmpty ? null : questionnaireHistory.first;
  Map<String, dynamic>? get latestClinical =>
      clinicalHistory.isEmpty ? null : clinicalHistory.first;

  // The indicator measures saved-input completeness, NOT emotional or clinical risk.
  bool get hasQuestionnaire => questionnaireHistory.isNotEmpty;
  bool get hasFace => faceCount > 0;
  bool get hasVoice => voiceCount > 0;
  bool get hasSleep => clinicalHistory.any((r) =>
      r['sleepDuration'] != null &&
      r['sleepDuration'].toString().trim().isNotEmpty);

  int get assessmentCompleteness =>
      (hasQuestionnaire ? 40 : 0) +
      (hasFace ? 25 : 0) +
      (hasVoice ? 25 : 0) +
      (hasSleep ? 10 : 0);

  List<Map<String, dynamic>> get filteredEmotions =>
      _filterRecords(emotionHistory);
  List<Map<String, dynamic>> get filteredQuestionnaires =>
      _filterRecords(questionnaireHistory);
  List<Map<String, dynamic>> get filteredClinical =>
      _filterRecords(clinicalHistory);

  List<Map<String, dynamic>> _filterRecords(
      List<Map<String, dynamic>> records) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: selectedDays - 1));
    return records.where((r) {
      final date = recordDate(r);
      return date != null && !date.isBefore(start) &&
          date.isBefore(DateTime(now.year, now.month, now.day + 1));
    }).toList();
  }

  List<int> get dailyEmotionCounts {
    final now = DateTime.now();
    return List<int>.generate(selectedDays, (index) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: selectedDays - 1 - index));
      return emotionHistory.where((r) {
        final d = recordDate(r);
        return d != null && d.year == day.year &&
            d.month == day.month && d.day == day.day;
      }).length;
    });
  }

  int get filteredTotal =>
      filteredEmotions.length +
      filteredQuestionnaires.length +
      filteredClinical.length;

  String get weeklySummary {
    if (filteredTotal == 0) {
      return 'No records were saved in the selected period. Complete an assessment to begin tracking your progress.';
    }
    final counts = <String, int>{};
    for (final r in filteredEmotions) {
      final emotion = (r['emotion'] ?? 'Unknown').toString();
      counts[emotion] = (counts[emotion] ?? 0) + 1;
    }
    final mostCommon = counts.entries.isEmpty
        ? 'No emotion predictions'
        : counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    final scores = filteredQuestionnaires
        .map((r) => r['totalScore'])
        .whereType<num>()
        .toList();
    final average = scores.isEmpty
        ? null
        : scores.reduce((a, b) => a + b) / scores.length;
    final sleepValues = filteredClinical
        .map((r) => r['sleepDuration'])
        .whereType<num>()
        .toList();
    final averageSleep = sleepValues.isEmpty
        ? null
        : sleepValues.reduce((a, b) => a + b) / sleepValues.length;
    return 'During the selected ${selectedDays}-day period, $filteredTotal records were saved: '
        '${filteredEmotions.length} face/voice emotion records, '
        '${filteredQuestionnaires.length} questionnaire assessments and '
        '${filteredClinical.length} clinical entries. '
        'The most frequently recorded emotion was $mostCommon. '
        '${average == null ? 'No numeric questionnaire scores were available.' : 'The average questionnaire score was ${average.toStringAsFixed(1)}.'} '
        '${averageSleep == null ? 'No sleep-duration values were available.' : 'Average recorded sleep duration was ${averageSleep.toStringAsFixed(1)} hours.'}';
  }

  Future<Uint8List> generatePdf() async {
    final doc = pw.Document();
    final counts = emotionCounts;
    final filtered = _filterRecords(emotionHistory);
    final filteredQuestionnaires = _filterRecords(questionnaireHistory);
    final filteredClinical = _filterRecords(clinicalHistory);

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (_) => pw.Container(
        alignment: pw.Alignment.centerRight,
        margin: const pw.EdgeInsets.only(bottom: 12),
        child: pw.Text('MINDCARE AI',
            style: pw.TextStyle(
                color: PdfColors.deepPurple,
                fontWeight: pw.FontWeight.bold,
                fontSize: 10)),
      ),
      footer: (context) => pw.Center(
        child: pw.Text('Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
      ),
      build: (_) => [
        pw.Center(
          child: pw.Text('EMOTIONAL PROGRESS REPORT',
              style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.deepPurple)),
        ),
        pw.SizedBox(height: 5),
        pw.Center(
            child: pw.Text('Generated ${formatDate(DateTime.now().toIso8601String())}',
                style: const pw.TextStyle(fontSize: 9))),
        pw.Divider(),
        pw.Text('1. OVERALL ASSESSMENT INDICATOR',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        pw.SizedBox(height: 6),
        pw.Text('Saved-input completeness: $assessmentCompleteness%'),
        pw.Text('Questionnaire 40%: ${hasQuestionnaire ? 'Available' : 'Not available'}'),
        pw.Text('Face 25%: ${hasFace ? 'Available' : 'Not available'}'),
        pw.Text('Voice 25%: ${hasVoice ? 'Available' : 'Not available'}'),
        pw.Text('Sleep 10%: ${hasSleep ? 'Available' : 'Not available'}'),
        pw.Text('This is a data-availability indicator, not a mental-health risk score or diagnosis.',
            style: const pw.TextStyle(fontSize: 8)),
        pw.SizedBox(height: 14),
        pw.Text('2. INPUT RATIO',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        pw.TableHelper.fromTextArray(
          headers: ['Input', 'Configured weight', 'Saved data'],
          data: [
            ['Questionnaire', '40%', hasQuestionnaire ? 'Yes' : 'No'],
            ['Face', '25%', hasFace ? 'Yes' : 'No'],
            ['Voice', '25%', hasVoice ? 'Yes' : 'No'],
            ['Sleep', '10%', hasSleep ? 'Yes' : 'No'],
          ],
          headerStyle: pw.TextStyle(
              color: PdfColors.white, fontWeight: pw.FontWeight.bold),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.deepPurple),
          cellStyle: const pw.TextStyle(fontSize: 9),
          cellPadding: const pw.EdgeInsets.all(6),
        ),
        pw.SizedBox(height: 14),
        pw.Text('3. TRENDS — LAST $selectedDays DAYS',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        pw.Text('Emotion records in selected period: ${filtered.length}'),
        pw.Text('Questionnaire records: ${filteredQuestionnaires.length}'),
        pw.Text('Clinical records: ${filteredClinical.length}'),
        pw.SizedBox(height: 10),
        pw.Text('4. ${selectedDays == 7 ? 'WEEKLY' : 'PERIOD'} SUMMARY',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        pw.Text(weeklySummary, style: const pw.TextStyle(fontSize: 9, lineSpacing: 3)),
        pw.SizedBox(height: 14),
        pw.Text('5. OVERALL SAVED RECORD COUNTS',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        pw.TableHelper.fromTextArray(
          headers: ['Category', 'Records'],
          data: [
            ['Face analysis', faceCount.toString()],
            ['Voice analysis', voiceCount.toString()],
            ['Emotion records', emotionHistory.length.toString()],
            ['Questionnaire assessments', questionnaireHistory.length.toString()],
            ['Clinical measurements', clinicalHistory.length.toString()],
          ],
          headerStyle: pw.TextStyle(
              color: PdfColors.white, fontWeight: pw.FontWeight.bold),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.deepPurple),
          cellPadding: const pw.EdgeInsets.all(6),
        ),
        pw.SizedBox(height: 14),
        pw.Text('6. EMOTION DISTRIBUTION',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        if (counts.isEmpty)
          pw.Text('No emotion records available.')
        else
          ...counts.entries.map((e) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(
                    '${e.key}: ${e.value} (${(e.value / emotionHistory.length * 100).toStringAsFixed(1)}%)'),
              )),
        pw.SizedBox(height: 12),
        pw.Text('7. FACIAL AND VOICE HISTORY',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        if (emotionHistory.isEmpty)
          pw.Text('No emotion records available.')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Source', 'Emotion', 'Confidence'],
            data: emotionHistory.map((r) => [
              formatDate(r['date']),
              displayValue(r['source']),
              displayValue(r['emotion']),
              displayValue(r['confidence'], fallback: 'Unavailable')
            ]).toList(),
            headerStyle: pw.TextStyle(
                color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 8),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.deepPurple),
            cellStyle: const pw.TextStyle(fontSize: 7),
            cellPadding: const pw.EdgeInsets.all(5),
          ),
        pw.SizedBox(height: 12),
        pw.Text('8. QUESTIONNAIRE HISTORY',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        if (questionnaireHistory.isEmpty)
          pw.Text('No questionnaire assessments available.')
        else
          ...questionnaireHistory.map((r) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 8),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400)),
                child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Date: ${formatDate(r['date'])}'),
                      pw.Text('Score: ${r['totalScore'] ?? 'N/A'} / ${r['maximumScore'] ?? 'N/A'}'),
                      pw.Text('Summary: ${r['summary'] ?? 'Unavailable'}'),
                    ]),
              )),
        pw.SizedBox(height: 12),
        pw.Text('9. CLINICAL MEASUREMENTS HISTORY',
            style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple)),
        if (clinicalHistory.isEmpty)
          pw.Text('No clinical measurements available.')
        else
          ...clinicalHistory.map((r) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 8),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400)),
                child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Date: ${formatDate(r['date'])}'),
                      pw.Text('Heart rate: ${r['heartRate'] ?? 'N/A'} BPM'),
                      pw.Text('Blood pressure: ${r['systolic'] ?? 'N/A'}/${r['diastolic'] ?? 'N/A'} mmHg'),
                      pw.Text('SpO₂: ${r['spo2'] ?? 'N/A'}%'),
                      pw.Text('Sleep: ${r['sleepDuration'] ?? 'N/A'} hours'),
                      pw.Text('Height: ${r['height'] ?? 'N/A'} cm; Weight: ${r['weight'] ?? 'N/A'} kg'),
                    ]),
              )),
        pw.SizedBox(height: 14),
        pw.Text('IMPORTANT NOTE',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Text(
            'Face and voice outputs are emotion-pattern observations only. Questionnaire scores and manually entered clinical measurements are shown as recorded. This report is for information and progress monitoring; it is not a diagnosis or a substitute for professional assessment.',
            style: const pw.TextStyle(fontSize: 8, lineSpacing: 3)),
      ],
    ));
    return doc.save();
  }

  Future<void> downloadReport() async {
    if (totalRecords == 0) {
      showMessage('No records available. Complete an assessment first.');
      return;
    }
    setState(() => generating = true);
    try {
      await Printing.layoutPdf(
        name: 'MindCare_AI_Progress_Report.pdf',
        onLayout: (_) => generatePdf(),
      );
    } catch (e) {
      if (mounted) showMessage('Could not generate report: $e');
    } finally {
      if (mounted) setState(() => generating = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: darkText,
    ));
  }

  Widget sectionHeading(String title, String subtitle) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: darkText, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(subtitle,
              style: const TextStyle(color: muted, fontSize: 12)),
        ],
      );

  Widget panel({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) =>
      Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: lavender),
          boxShadow: [
            BoxShadow(
                color: purple.withValues(alpha: .035),
                blurRadius: 9,
                offset: const Offset(0, 3))
          ],
        ),
        child: child,
      );

  Widget summaryCard(String title, String value, IconData icon, Color color) =>
      Expanded(
        child: panel(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 10),
              Text(value,
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(title,
                  style: const TextStyle(
                      color: muted, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );

  Widget detailRow(String label, String value, {Color valueColor = darkText}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
                child: Text(label,
                    style: const TextStyle(color: muted, fontSize: 12))),
            Flexible(
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      color: valueColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  Widget latestCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Map<String, dynamic>? record,
    required List<Widget> details,
  }) =>
      panel(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(
                  backgroundColor: color.withValues(alpha: .12),
                  child: Icon(icon, color: color)),
              const SizedBox(width: 11),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: const TextStyle(
                            color: darkText,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    Text(subtitle,
                        style: const TextStyle(color: muted, fontSize: 11)),
                  ])),
              Text(record == null ? 'No data' : 'Latest',
                  style: TextStyle(
                      color: record == null ? muted : color,
                      fontWeight: FontWeight.bold,
                      fontSize: 10)),
            ]),
            const SizedBox(height: 12),
            if (record == null)
              const Text('No assessment has been recorded yet.',
                  style: TextStyle(color: muted, fontSize: 12))
            else
              ...details,
          ],
        ),
      );

  Widget overallIndicator() => panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Input completeness',
                style: TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 14)),
            Text('$assessmentCompleteness%',
                style: const TextStyle(
                    color: purple, fontWeight: FontWeight.bold, fontSize: 23)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
                value: assessmentCompleteness / 100,
                minHeight: 12,
                backgroundColor: lavender,
                color: purple),
          ),
          const SizedBox(height: 9),
          const Text(
            'Shows which weighted input types have saved data. It is not a mental-health risk score, diagnosis, or measure of emotional wellbeing.',
            style: TextStyle(color: muted, fontSize: 11, height: 1.5),
          ),
        ]),
      );

  Widget inputRatioCard() => panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Configured input weights',
              style: TextStyle(
                  color: darkText, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Row(children: [
            SizedBox(
              width: 132,
              height: 132,
              child: CustomPaint(
                painter: _DonutPainter(),
                child: const Center(
                  child: Text('100%',
                      style: TextStyle(
                          color: darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                children: [
                  _legendRow('Questionnaire', '40%', purple, hasQuestionnaire),
                  _legendRow('Face', '25%', cyan, hasFace),
                  _legendRow('Voice', '25%', green, hasVoice),
                  _legendRow('Sleep', '10%', orange, hasSleep),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 10),
          const Text(
            'Percentages are configured weights, not the proportion of records collected. “Available” indicates at least one saved record.',
            style: TextStyle(color: muted, fontSize: 10, height: 1.45),
          ),
        ]),
      );

  Widget _legendRow(String label, String weight, Color color, bool available) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 7),
          Expanded(
              child: Text(label,
                  style: const TextStyle(color: darkText, fontSize: 11))),
          Text(weight,
              style: const TextStyle(
                  color: darkText, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(width: 5),
          Icon(available ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 13, color: available ? green : muted),
        ]),
      );

  Widget trendsCard() {
    final values = dailyEmotionCounts;
    final maxValue = values.fold<int>(0, math.max);
    return panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Saved emotion records by day',
            style: TextStyle(
                color: darkText, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 5),
        Text('Last $selectedDays days',
            style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 14),
        SizedBox(
          height: 155,
          width: double.infinity,
          child: CustomPaint(
            painter: _TrendPainter(values: values, maxValue: maxValue),
          ),
        ),
        const SizedBox(height: 7),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_shortDate(DateTime.now().subtract(Duration(days: selectedDays - 1))),
              style: const TextStyle(color: muted, fontSize: 9)),
          Text(_shortDate(DateTime.now()),
              style: const TextStyle(color: muted, fontSize: 9)),
        ]),
        const SizedBox(height: 9),
        Text(
          'In this period: ${filteredEmotions.length} emotion, ${filteredQuestionnaires.length} questionnaire and ${filteredClinical.length} clinical records.',
          style: const TextStyle(color: muted, fontSize: 10),
        ),
      ]),
    );
  }

  String _shortDate(DateTime d) => '${d.day}/${d.month}';

  Widget dateFilter() => Wrap(
        spacing: 8,
        children: [
          _filterChip('Last 7 Days', 7),
          _filterChip('Last 30 Days', 30),
          _filterChip('Last 3 Months', 90),
        ],
      );

  Widget _filterChip(String label, int days) => ChoiceChip(
        label: Text(label),
        selected: selectedDays == days,
        selectedColor: lavender,
        backgroundColor: white,
        labelStyle: TextStyle(
            color: selectedDays == days ? purple : muted,
            fontWeight: FontWeight.w600,
            fontSize: 11),
        side: BorderSide(color: selectedDays == days ? purple : lavender),
        onSelected: (_) => setState(() => selectedDays = days),
      );

  Widget weeklySummaryCard() => panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.summarize_outlined, color: purple),
            SizedBox(width: 8),
            Text('Generated period summary',
                style: TextStyle(
                    color: darkText, fontWeight: FontWeight.bold, fontSize: 14)),
          ]),
          const SizedBox(height: 10),
          Text(weeklySummary,
              style: const TextStyle(
                  color: muted, fontSize: 12, height: 1.6)),
        ]),
      );

  Widget emotionDistributionCard() {
    final counts = emotionCounts;
    if (counts.isEmpty) return panel(child: const Text(
        'No emotion records available.',
        style: TextStyle(color: muted, fontSize: 12)));
    return panel(
      child: Column(
        children: counts.entries.map((entry) {
          final p = entry.value / emotionHistory.length;
          return Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(entry.key,
                    style: const TextStyle(
                        color: darkText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                Text('${entry.value} (${(p * 100).toStringAsFixed(1)}%)',
                    style: const TextStyle(color: muted, fontSize: 11)),
              ]),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                    value: p,
                    minHeight: 8,
                    backgroundColor: lavender,
                    color: purple),
              ),
            ]),
          );
        }).toList(),
      ),
    );
  }

  Widget clinicalCard() {
    final r = latestClinical;
    if (r == null) {
      return panel(child: const Text('No clinical measurements recorded yet.',
          style: TextStyle(color: muted, fontSize: 12)));
    }
    return panel(
      child: Column(children: [
        detailRow('Recorded on', formatDate(r['date'])),
        detailRow('Heart Rate', '${displayValue(r['heartRate'])} BPM'),
        detailRow('Blood Pressure',
            '${displayValue(r['systolic'])}/${displayValue(r['diastolic'])} mmHg'),
        detailRow('SpO₂', '${displayValue(r['spo2'])}%'),
        detailRow('Sleep Duration', '${displayValue(r['sleepDuration'])} hours'),
        detailRow('Height', '${displayValue(r['height'])} cm'),
        detailRow('Weight', '${displayValue(r['weight'])} kg'),
      ]),
    );
  }

  Widget reportCategory(String title, String description, int count, Color color,
          IconData icon) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: panel(
          padding: const EdgeInsets.all(13),
          child: Row(children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 11),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                    color: darkText, fontSize: 12, fontWeight: FontWeight.bold)),
                Text(description, style: const TextStyle(color: muted, fontSize: 10)),
              ],
            )),
            Text('$count', style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          ]),
        ),
      );

  Widget buildBody() {
    final face = latestFace;
    final voice = latestVoice;
    final questionnaire = latestQuestionnaire;
    return RefreshIndicator(
      onRefresh: loadReportData,
      color: purple,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF6558D3), Color(0xFF9488E9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(21),
            ),
            child: const Row(children: [
              Icon(Icons.analytics_outlined, size: 42, color: white),
              SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Overall Report',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: white)),
                  SizedBox(height: 6),
                  Text('A combined view of your saved face, voice, questionnaire and clinical records.',
                      style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
                ],
              )),
            ]),
          ),
          const SizedBox(height: 24),
          sectionHeading('Progress Overview', 'Your saved assessment records.'),
          const SizedBox(height: 13),
          Row(children: [
            summaryCard('Face Analysis', '$faceCount', Icons.face, purple),
            const SizedBox(width: 11),
            summaryCard('Voice Analysis', '$voiceCount', Icons.mic_none, cyan),
          ]),
          const SizedBox(height: 11),
          Row(children: [
            summaryCard('Emotion Records', '${emotionHistory.length}', Icons.mood, green),
            const SizedBox(width: 11),
            summaryCard('Questionnaires', '${questionnaireHistory.length}', Icons.assignment, orange),
          ]),
          const SizedBox(height: 11),
          panel(child: detailRow('Clinical Measurements', '${clinicalHistory.length} records')),
          const SizedBox(height: 25),
          sectionHeading('1. Overall Assessment Indicator',
              'Weighted availability of saved input types.'),
          const SizedBox(height: 12),
          overallIndicator(),
          const SizedBox(height: 23),
          sectionHeading('2. Input Ratio Doughnut Chart',
              'Configured contribution weights for each input type.'),
          const SizedBox(height: 12),
          inputRatioCard(),
          const SizedBox(height: 23),
          sectionHeading('3. Weekly Trends Graph',
              'Emotion-record activity over the selected period.'),
          const SizedBox(height: 10),
          dateFilter(),
          const SizedBox(height: 10),
          trendsCard(),
          const SizedBox(height: 23),
          sectionHeading('5. Weekly Summary',
              'Automatically generated from saved records.'),
          const SizedBox(height: 12),
          weeklySummaryCard(),
          const SizedBox(height: 23),
          sectionHeading('Latest Assessment Results',
              'Most recently saved result from each module.'),
          const SizedBox(height: 12),
          latestCard(
            title: 'Facial Emotion Analysis',
            subtitle: 'Latest recorded facial prediction',
            icon: Icons.face_retouching_natural,
            color: purple,
            record: face,
            details: [
              detailRow('Detected Emotion', displayValue(face?['emotion']), valueColor: purple),
              detailRow('Confidence', displayValue(face?['confidence'], fallback: 'Unavailable')),
              detailRow('Recorded Date', formatDate(face?['date'])),
            ],
          ),
          const SizedBox(height: 11),
          latestCard(
            title: 'Voice Emotion Analysis',
            subtitle: 'Latest recorded voice prediction',
            icon: Icons.mic_none,
            color: cyan,
            record: voice,
            details: [
              detailRow('Detected Emotion', displayValue(voice?['emotion']), valueColor: cyan),
              detailRow('Confidence', displayValue(voice?['confidence'], fallback: 'Unavailable')),
              detailRow('Recorded Date', formatDate(voice?['date'])),
            ],
          ),
          const SizedBox(height: 11),
          latestCard(
            title: 'Questionnaire Assessment',
            subtitle: 'Latest self-assessment result',
            icon: Icons.assignment_outlined,
            color: orange,
            record: questionnaire,
            details: [
              detailRow('Total Score',
                  '${questionnaire?['totalScore'] ?? 0} / ${questionnaire?['maximumScore'] ?? 20}',
                  valueColor: orange),
              detailRow('Percentage', displayValue(questionnaire?['percentage'])),
              detailRow('Summary', displayValue(questionnaire?['summary'])),
              detailRow('Assessment Date', formatDate(questionnaire?['date'])),
            ],
          ),
          const SizedBox(height: 23),
          sectionHeading('Latest Clinical Measurements',
              'Most recently saved clinical parameter entry.'),
          const SizedBox(height: 12),
          clinicalCard(),
          const SizedBox(height: 23),
          sectionHeading('Emotion Distribution',
              'Distribution of all saved face and voice emotion records.'),
          const SizedBox(height: 12),
          emotionDistributionCard(),
          const SizedBox(height: 23),
          sectionHeading('Report Contents', 'Records included in your PDF report.'),
          const SizedBox(height: 12),
          reportCategory('Facial Emotion Analysis', 'Recorded facial predictions',
              faceCount, purple, Icons.face),
          reportCategory('Voice Emotion Analysis', 'Recorded voice predictions',
              voiceCount, cyan, Icons.mic),
          reportCategory('Questionnaire Assessments', 'Saved scores and responses',
              questionnaireHistory.length, orange, Icons.assignment_outlined),
          reportCategory('Clinical Measurements', 'Saved manual measurements',
              clinicalHistory.length, green, Icons.health_and_safety_outlined),
          panel(child: detailRow('Total Saved Records', '$totalRecords')),
          const SizedBox(height: 23),
          panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.picture_as_pdf_outlined, color: purple, size: 25),
                SizedBox(width: 10),
                Expanded(child: Text('Download Overall Report',
                    style: TextStyle(color: darkText, fontSize: 16, fontWeight: FontWeight.bold))),
              ]),
              const SizedBox(height: 12),
              const Text(
                'The PDF includes the overall indicator, input ratio, selected-period trends and summary, plus your saved assessment and clinical histories.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.5),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: generating || totalRecords == 0 ? null : downloadReport,
                  icon: generating
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: white))
                      : const Icon(Icons.download_rounded),
                  label: Text(generating ? 'Preparing Report...' : 'Download Progress Report'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: white,
                    disabledBackgroundColor: purple.withValues(alpha: .4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                  ),
                ),
              ),
              if (totalRecords == 0) ...[
                const SizedBox(height: 9),
                const Text('Complete an assessment before generating a report.',
                    style: TextStyle(color: muted, fontSize: 11)),
              ],
            ]),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(13)),
            child: const Text(
              'Important: Face and voice predictions are emotion-pattern observations only. They are not diagnoses. The input indicator measures saved-data availability, not clinical risk. This report is for informational progress monitoring and is not a substitute for professional assessment.',
              style: TextStyle(color: muted, fontSize: 11, height: 1.5),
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
        elevation: 0,
        title: const Text('Overall Report',
            style: TextStyle(color: darkText, fontSize: 19, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: darkText),
        actions: [
          IconButton(
            onPressed: loading ? null : loadReportData,
            tooltip: 'Refresh report',
            icon: const Icon(Icons.refresh_rounded, color: purple),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: purple))
          : buildBody(),
    );
  }
}

class _DonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = math.min(size.width, size.height) / 2 - 8;
    final stroke = radius * .28;
    final values = [40.0, 25.0, 25.0, 10.0];
    final colors = [
      const Color(0xFF6558D3),
      const Color(0xFF08B9E9),
      const Color(0xFF21B99A),
      const Color(0xFFFF9C25),
    ];
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    double start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / 100 * math.pi * 2;
      paint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - stroke / 2),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrendPainter extends CustomPainter {
  final List<int> values;
  final int maxValue;
  _TrendPainter({required this.values, required this.maxValue});

  @override
  void paint(Canvas canvas, Size size) {
    const left = 22.0;
    const right = 8.0;
    const top = 10.0;
    const bottom = 18.0;
    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    final grid = Paint()
      ..color = const Color(0xFFEDEAFF)
      ..strokeWidth = 1;
    final line = Paint()
      ..color = const Color(0xFF6558D3)
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = const Color(0xFF6558D3).withValues(alpha: .10)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 4; i++) {
      final y = top + chartHeight * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
    }
    if (values.isEmpty) return;
    final denominator = math.max(maxValue, 1);
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (values.length - 1);
      final y = top + chartHeight -
          (values[i] / denominator) * chartHeight;
      points.add(Offset(x, y));
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    final area = Path.from(path)
      ..lineTo(points.last.dx, top + chartHeight)
      ..lineTo(points.first.dx, top + chartHeight)
      ..close();
    canvas.drawPath(area, fill);
    canvas.drawPath(path, line);
    final dot = Paint()..color = const Color(0xFF6558D3);
    for (final point in points) {
      canvas.drawCircle(point, 3.2, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.maxValue != maxValue;
}
