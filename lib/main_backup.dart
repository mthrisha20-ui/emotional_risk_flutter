import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'face_camera_screen.dart'
    if (dart.library.html) 'face_camera_screen_stub.dart';

import 'voice_record_screen.dart';
import 'emotion_history.dart';
import 'assessment_data.dart';
import 'personalized_support.dart';
import 'questionnaire_screen.dart';
import 'questionnaire_history_screen.dart';
import 'progress_report_screen.dart';
import 'clinical_parameters_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MindCareApp());
}

const Color background = Color(0xFF0D0E20);
const Color panel = Color(0xFF191A31);
const Color purple = Color(0xFF6558D3);
const Color cyan = Color(0xFF08B9E9);
const Color orange = Color(0xFFFF9C25);
const Color coral = Color(0xFFFF563F);
const Color green = Color(0xFF21B99A);
const Color white = Colors.white;
const Color muted = Color(0xFF9A9BB5);

class MindCareApp extends StatelessWidget {
  const MindCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MindCare AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        primaryColor: purple,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeDashboard(),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  int selectedIndex = 0;

  List<Map<String, dynamic>> emotionRecords = [];
  List<Map<String, dynamic>> questionnaireRecords = [];
  List<Map<String, dynamic>> clinicalRecords = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  // Load all saved information from the common data manager.
  Future<void> loadHistory() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final data = await AssessmentData.load();

      if (!mounted) return;

      setState(() {
        emotionRecords = data.emotionHistory;
        questionnaireRecords = data.questionnaireHistory;
        clinicalRecords = data.clinicalHistory;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Dashboard loading error: $e');
    }
  }

  Future<void> openFaceModel() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FaceCameraScreen(),
      ),
    );

    await loadHistory();
  }

  Future<void> openVoiceScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const VoiceRecordScreen(),
      ),
    );

    await loadHistory();
  }

  Future<void> openQuestionnaire() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const QuestionnaireScreen(),
      ),
    );

    await loadHistory();
  }

  Future<void> openQuestionnaireHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const QuestionnaireHistoryScreen(),
      ),
    );

    await loadHistory();
  }

  Future<void> openClinicalParameters() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ClinicalParametersScreen(),
      ),
    );

    await loadHistory();
  }

  Future<void> openProgressReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProgressReportScreen(),
      ),
    );

    await loadHistory();
  }

  Map<String, int> getEmotionCounts() {
    final Map<String, int> counts = {};

    for (final record in emotionRecords) {
      final emotion =
          (record['emotion'] ?? 'Unknown').toString();

      counts[emotion] = (counts[emotion] ?? 0) + 1;
    }

    return counts;
  }

  int getSourceCount(String source) {
    return emotionRecords.where((record) {
      return (record['source'] ?? '')
              .toString()
              .toLowerCase() ==
          source.toLowerCase();
    }).length;
  }

  IconData emotionIcon(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':
        return Icons.sentiment_very_satisfied;
      case 'sad':
        return Icons.sentiment_dissatisfied;
      case 'angry':
        return Icons.sentiment_very_dissatisfied;
      case 'fear':
      case 'fearful':
        return Icons.sentiment_dissatisfied;
      case 'surprise':
      case 'surprised':
        return Icons.sentiment_very_satisfied;
      case 'disgust':
        return Icons.sentiment_neutral;
      case 'neutral':
      case 'calm':
        return Icons.sentiment_neutral;
      default:
        return Icons.mood;
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Unknown date';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');

      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');

      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$day/$month/${date.year}  $hour:$minute $period';
    } catch (_) {
      return value.toString();
    }
  }

  Widget sectionHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: white,
      ),
    );
  }

  Widget analysisCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: color.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 23,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              title,
              style: const TextStyle(
                color: white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget featureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: muted,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  // Dashboard statistics for all four modules.
  Widget buildAssessmentStatistics() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: statCard(
                'Face Records',
                getSourceCount('Face').toString(),
                Icons.face,
                purple,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: statCard(
                'Voice Records',
                getSourceCount('Voice').toString(),
                Icons.mic,
                cyan,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: statCard(
                'Questionnaires',
                questionnaireRecords.length.toString(),
                Icons.quiz,
                orange,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: statCard(
                'Clinical Records',
                clinicalRecords.length.toString(),
                Icons.health_and_safety,
                green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Show the latest saved questionnaire and clinical information.
  Widget buildLatestAssessment() {
    final questionnaire = questionnaireRecords.isNotEmpty
        ? questionnaireRecords.first
        : null;

    final clinical = clinicalRecords.isNotEmpty
        ? clinicalRecords.first
        : null;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Latest Saved Assessment',
            style: TextStyle(
              color: white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),

          if (questionnaire == null)
            const Text(
              'No questionnaire completed yet.',
              style: TextStyle(color: muted, fontSize: 12),
            )
          else ...[
            const Text(
              'Questionnaire',
              style: TextStyle(
                color: cyan,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Score: ${questionnaire['totalScore'] ?? '-'} / '
              '${questionnaire['maximumScore'] ?? '-'}',
              style: const TextStyle(
                color: white,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              (questionnaire['summary'] ?? 'Assessment completed')
                  .toString(),
              style: const TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              formatDate(questionnaire['date']),
              style: const TextStyle(
                color: muted,
                fontSize: 10,
              ),
            ),
          ],

          const Divider(height: 28, color: muted),

          if (clinical == null)
            const Text(
              'No clinical measurements saved yet.',
              style: TextStyle(color: muted, fontSize: 12),
            )
          else ...[
            const Text(
              'Clinical Measurements',
              style: TextStyle(
                color: green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            measurementRow(
              'Heart Rate',
              clinical['heartRate'],
              'bpm',
            ),
            measurementRow(
              'SpO₂',
              clinical['spo2'],
              '%',
            ),
            measurementRow(
              'Blood Pressure',
              '${clinical['systolic'] ?? '-'} / '
                  '${clinical['diastolic'] ?? '-'}',
              'mmHg',
            ),
            measurementRow(
              'Sleep',
              clinical['sleepDuration'],
              'hours',
            ),
            const SizedBox(height: 5),
            Text(
              'Recorded: ${formatDate(clinical['date'])}',
              style: const TextStyle(
                color: muted,
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget measurementRow(
    String title,
    dynamic value,
    String unit,
  ) {
    if (value == null || value.toString().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
          Text(
            '$value $unit',
            style: const TextStyle(
              color: white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHomePage() {
    final counts = getEmotionCounts();

    return RefreshIndicator(
      onRefresh: loadHistory,
      color: cyan,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF6558D3),
                  Color(0xFF34316F),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to MindCare AI',
                  style: TextStyle(
                    color: white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Understand emotional patterns through facial '
                  'analysis, voice analysis and self-assessment.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          sectionHeading('Emotion Analysis'),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: analysisCard(
                  title: 'Face Analysis',
                  subtitle: 'Detect emotions using camera',
                  icon: Icons.face_retouching_natural,
                  color: purple,
                  onTap: openFaceModel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: analysisCard(
                  title: 'Voice Analysis',
                  subtitle: 'Analyze emotions from voice',
                  icon: Icons.mic,
                  color: cyan,
                  onTap: openVoiceScreen,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          sectionHeading('Self Assessment'),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: analysisCard(
                  title: 'Questionnaire',
                  subtitle: 'Complete self-assessment',
                  icon: Icons.quiz_outlined,
                  color: cyan,
                  onTap: openQuestionnaire,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: analysisCard(
                  title: 'Questionnaire History',
                  subtitle: 'View saved responses',
                  icon: Icons.assignment_outlined,
                  color: orange,
                  onTap: openQuestionnaireHistory,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          sectionHeading('Clinical Parameters'),

          const SizedBox(height: 15),

          analysisCard(
            title: 'Clinical Measurements',
            subtitle:
                'Record heart rate, blood pressure, SpO₂, sleep, height and weight',
            icon: Icons.health_and_safety_outlined,
            color: green,
            onTap: openClinicalParameters,
          ),

          const SizedBox(height: 28),

          sectionHeading('Progress Report'),

          const SizedBox(height: 15),

          analysisCard(
            title: 'Download Progress Report',
            subtitle: 'Generate and manually save your PDF report',
            icon: Icons.picture_as_pdf_rounded,
            color: orange,
            onTap: openProgressReport,
          ),

          const SizedBox(height: 28),

          sectionHeading('Assessment Analytics'),

          const SizedBox(height: 15),

          statCard(
            'Total Saved Records',
            (emotionRecords.length +
                    questionnaireRecords.length +
                    clinicalRecords.length)
                .toString(),
            Icons.analytics,
            purple,
          ),

          const SizedBox(height: 12),

          buildAssessmentStatistics(),

          const SizedBox(height: 28),

          sectionHeading('Latest Assessment'),

          const SizedBox(height: 15),

          buildLatestAssessment(),

          const SizedBox(height: 28),

          sectionHeading('Emotion Distribution'),

          const SizedBox(height: 15),

          buildEmotionChart(counts),

          const SizedBox(height: 28),

          sectionHeading('Recent Emotion Activity'),

          const SizedBox(height: 15),

          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: cyan),
            )
          else if (emotionRecords.isEmpty)
            emptyMessage('No emotion records available yet.')
          else
            ...emotionRecords.take(5).map(
                  (record) => recentActivityCard(record),
                ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: cyan),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'MindCare AI provides informational '
                    'emotional pattern analysis. It does not '
                    'provide a medical diagnosis.',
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

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: muted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmotionChart(Map<String, int> counts) {
    if (counts.isEmpty) {
      return emptyMessage(
        'No emotion data available for the chart.',
      );
    }

    final colors = [
      purple,
      cyan,
      orange,
      green,
      coral,
      Colors.blue,
      Colors.pink,
    ];

    final total = counts.values.fold<int>(
      0,
      (sum, value) => sum + value,
    );

    final sections = <PieChartSectionData>[];

    int index = 0;

    for (final entry in counts.entries) {
      final percentage = entry.value / total * 100;

      sections.add(
        PieChartSectionData(
          value: entry.value.toDouble(),
          color: colors[index % colors.length],
          title: '${percentage.toStringAsFixed(0)}%',
          radius: 65,
          titleStyle: const TextStyle(
            color: white,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      );

      index++;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 38,
                sectionsSpace: 3,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 15,
            runSpacing: 12,
            children: List.generate(
              counts.length,
              (i) {
                final entry = counts.entries.elementAt(i);

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${entry.key} (${entry.value})',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget recentActivityCard(Map<String, dynamic> record) {
    final emotion =
        (record['emotion'] ?? 'Unknown').toString();

    final source =
        (record['source'] ?? 'Unknown').toString();

    final date = formatDate(record['date']);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: purple.withValues(alpha: 0.2),
            child: Icon(
              emotionIcon(emotion),
              color: cyan,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  emotion,
                  style: const TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$source Analysis',
                  style: const TextStyle(
                    color: cyan,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: muted,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget buildHistoryPage() {
    return RefreshIndicator(
      onRefresh: loadHistory,
      color: cyan,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Emotion History',
            style: TextStyle(
              color: white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your previous facial and voice analysis records.',
            style: TextStyle(
              color: muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: cyan),
            )
          else if (emotionRecords.isEmpty)
            emptyMessage('No emotion history available.')
          else
            ...emotionRecords.map(
              (record) => recentActivityCard(record),
            ),
        ],
      ),
    );
  }

  Widget buildSupportPage() {
    return const PersonalizedSupportPage();
  }

  Widget buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 48,
          backgroundColor: purple,
          child: Icon(
            Icons.person,
            size: 55,
            color: white,
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'MindCare AI User',
            style: TextStyle(
              color: white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Emotional Analysis and Support System',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 35),
        featureCard(
          title: 'Questionnaire History',
          subtitle: 'View previous self-assessments',
          icon: Icons.assignment_outlined,
          color: cyan,
          onTap: openQuestionnaireHistory,
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Clinical Parameters',
          subtitle: 'View and record clinical measurements',
          icon: Icons.health_and_safety_outlined,
          color: green,
          onTap: openClinicalParameters,
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Progress Report',
          subtitle: 'Generate and save your PDF report',
          icon: Icons.picture_as_pdf,
          color: orange,
          onTap: openProgressReport,
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Emotion History',
          subtitle: 'View saved face and voice records',
          icon: Icons.history,
          color: green,
          onTap: () {
            setState(() {
              selectedIndex = 1;
            });
          },
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Refresh Data',
          subtitle: 'Reload all saved assessment records',
          icon: Icons.refresh,
          color: purple,
          onTap: loadHistory,
        ),
      ],
    );
  }

  Widget getSelectedPage() {
    switch (selectedIndex) {
      case 0:
        return buildHomePage();
      case 1:
        return buildHistoryPage();
      case 2:
        return buildSupportPage();
      case 3:
        return buildProfilePage();
      default:
        return buildHomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'MindCare AI',
      'Emotion History',
      'Personalized Support',
      'Profile',
    ];

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: Text(
          titles[selectedIndex],
          style: const TextStyle(
            color: white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadHistory,
            icon: const Icon(
              Icons.refresh,
              color: cyan,
            ),
          ),
        ],
      ),
      body: getSelectedPage(),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: purple.withValues(alpha: 0.3),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });

          loadHistory();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Support',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}