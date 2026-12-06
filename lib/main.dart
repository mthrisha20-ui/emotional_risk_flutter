import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'auth_gate.dart';

import 'face_camera_screen.dart'
    if (dart.library.html) 'face_camera_screen_stub.dart';

import 'voice_record_screen.dart';
import 'assessment_data.dart';
import 'personalized_support.dart';
import 'questionnaire_screen.dart';
import 'questionnaire_history_screen.dart';
import 'progress_report_screen.dart';
import 'clinical_parameters_screen.dart';

// ============================================================
// APP COLORS
// ============================================================

class AppColors {
  static const background = Color(0xFF0D0E20);
  static const panel = Color(0xFF191A31);
  static const panelLight = Color(0xFF22243F);

  static const purple = Color(0xFF6558D3);
  static const cyan = Color(0xFF08B9E9);
  static const green = Color(0xFF21B99A);
  static const orange = Color(0xFFFF9C25);
  static const coral = Color(0xFFFF563F);

  static const white = Colors.white;
  static const muted = Color(0xFF9A9BB5);
}

// ============================================================
// MAIN APP
// ============================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MindCareApp());
}

class MindCareApp extends StatelessWidget {
  const MindCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MindCare AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.purple,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.purple,
          secondary: AppColors.cyan,
          surface: AppColors.panel,
        ),
        useMaterial3: true,
      ),
      home: AuthGate(
        child: const HomeDashboard(),
      ),
    );
  }
}

// ============================================================
// HOME DASHBOARD
// ============================================================

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  int selectedIndex = 0;

  bool isLoading = true;

  List<Map<String, dynamic>> emotionRecords = [];
  List<Map<String, dynamic>> questionnaireRecords = [];
  List<Map<String, dynamic>> clinicalRecords = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  // ==========================================================
  // LOAD SAVED DATA
  // ==========================================================

  Future<void> loadHistory() async {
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
    }
  }

  // ==========================================================
  // OPEN SCREENS
  // ==========================================================

  Future<void> openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

    await loadHistory();
  }

  Future<void> openFaceAnalysis() async {
    await openScreen(const FaceCameraScreen());
  }

  Future<void> openVoiceAnalysis() async {
    await openScreen(const VoiceRecordScreen());
  }

  Future<void> openQuestionnaire() async {
    await openScreen(const QuestionnaireScreen());
  }

  Future<void> openQuestionnaireHistory() async {
    await openScreen(const QuestionnaireHistoryScreen());
  }

  Future<void> openClinicalParameters() async {
    await openScreen(const ClinicalParametersScreen());
  }

  Future<void> openProgressReport() async {
    await openScreen(const ProgressReportScreen());
  }

  // ==========================================================
  // DATA HELPERS
  // ==========================================================

  int get totalRecords {
    return emotionRecords.length +
        questionnaireRecords.length +
        clinicalRecords.length;
  }

  int get faceCount {
    return emotionRecords.where((record) {
      return (record['source'] ?? '')
          .toString()
          .toLowerCase()
          .contains('face');
    }).length;
  }

  int get voiceCount {
    return emotionRecords.where((record) {
      return (record['source'] ?? '')
          .toString()
          .toLowerCase()
          .contains('voice');
    }).length;
  }

  Map<String, int> getEmotionCounts() {
    final Map<String, int> counts = {};

    for (final record in emotionRecords) {
      final emotion = (record['emotion'] ?? 'Unknown').toString();
      counts[emotion] = (counts[emotion] ?? 0) + 1;
    }

    return counts;
  }

  String latestEmotion() {
    if (emotionRecords.isEmpty) {
      return 'No analysis yet';
    }

    return (emotionRecords.first['emotion'] ?? 'Unknown').toString();
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Unknown date';

    try {
      final date = DateTime.parse(value.toString());
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  String getEmotionIcon(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':
        return '😊';
      case 'sad':
        return '😢';
      case 'angry':
        return '😠';
      case 'fear':
      case 'fearful':
        return '😨';
      case 'surprise':
      case 'surprised':
        return '😮';
      case 'disgust':
        return '😖';
      case 'neutral':
        return '😐';
      default:
        return '🙂';
    }
  }

  // ==========================================================
  // PAGE SELECTION
  // ==========================================================

  Widget getSelectedPage() {
    switch (selectedIndex) {
      case 0:
        return buildHomePage();
      case 1:
        return buildAnalysisPage();
      case 2:
        return buildAnalyticsPage();
      case 3:
        return const PersonalizedSupportPage();
      case 4:
        return buildProfilePage();
      default:
        return buildHomePage();
    }
  }

  String get pageTitle {
    switch (selectedIndex) {
      case 0:
        return 'MindCare AI';
      case 1:
        return 'Analysis';
      case 2:
        return 'Analytics';
      case 3:
        return 'Intelligent Support';
      case 4:
        return 'My Profile';
      default:
        return 'MindCare AI';
    }
  }

  // ==========================================================
  // MAIN BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          pageTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadHistory,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.purple,
              ),
            )
          : SafeArea(
              child: RefreshIndicator(
                color: AppColors.purple,
                onRefresh: loadHistory,
                child: getSelectedPage(),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.panel,
        indicatorColor: AppColors.purple.withValues(alpha: 0.25),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index == 2) {
            loadHistory();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analysis',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Analytics',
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

  // ==========================================================
  // COMMON WIDGETS
  // ==========================================================

  Widget sectionHeading(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget appCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: child,
    );
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.panel,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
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
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppColors.panel,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 25),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.muted,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // HOME PAGE
  // ==========================================================

  Widget buildHomePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.purple,
                Color(0xFF393078),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome to MindCare AI',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Understand your emotional patterns and take a step towards better well-being.',
                style: TextStyle(
                  color: Colors.white70,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    selectedIndex = 1;
                  });
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Analysis'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.purple,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        sectionHeading('Your Overview'),
        Row(
          children: [
            statCard(
              title: 'Total Records',
              value: totalRecords.toString(),
              icon: Icons.folder_open,
              color: AppColors.cyan,
            ),
            const SizedBox(width: 10),
            statCard(
              title: 'Face Analysis',
              value: faceCount.toString(),
              icon: Icons.face,
              color: AppColors.purple,
            ),
            const SizedBox(width: 10),
            statCard(
              title: 'Voice Analysis',
              value: voiceCount.toString(),
              icon: Icons.mic,
              color: AppColors.green,
            ),
          ],
        ),
        const SizedBox(height: 22),
        sectionHeading('Quick Analysis'),
        featureCard(
          title: 'Facial Emotion Analysis',
          subtitle: 'Analyse facial expressions using camera',
          icon: Icons.face_retouching_natural,
          color: AppColors.purple,
          onTap: openFaceAnalysis,
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Voice Emotion Analysis',
          subtitle: 'Analyse emotion through voice recordings',
          icon: Icons.mic,
          color: AppColors.cyan,
          onTap: openVoiceAnalysis,
        ),
        const SizedBox(height: 22),
        sectionHeading('Latest Emotion'),
        appCard(
          child: Row(
            children: [
              Text(
                getEmotionIcon(latestEmotion()),
                style: const TextStyle(fontSize: 40),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Latest detected emotion',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      latestEmotion(),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (emotionRecords.isNotEmpty)
                      Text(
                        formatDate(emotionRecords.first['date']),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        sectionHeading('Other Features'),
        featureCard(
          title: 'Questionnaire',
          subtitle: 'Complete an emotional assessment',
          icon: Icons.assignment_outlined,
          color: AppColors.orange,
          onTap: openQuestionnaire,
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Clinical Parameters',
          subtitle: 'Record your clinical measurements',
          icon: Icons.monitor_heart_outlined,
          color: AppColors.coral,
          onTap: openClinicalParameters,
        ),
        const SizedBox(height: 20),
        appCard(
          child: const Text(
            'MindCare AI provides supportive insights based on recorded information. It is not a medical diagnosis or a replacement for professional mental health care.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ==========================================================
  // ANALYSIS PAGE
  // ==========================================================

  Widget buildAnalysisPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Choose an analysis method',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 18),
        featureCard(
          title: 'Face Emotion Detection',
          subtitle: 'Detect facial emotions using the camera',
          icon: Icons.face_retouching_natural,
          color: AppColors.purple,
          onTap: openFaceAnalysis,
        ),
        const SizedBox(height: 14),
        featureCard(
          title: 'Voice Emotion Detection',
          subtitle: 'Detect emotions from voice recordings',
          icon: Icons.mic,
          color: AppColors.cyan,
          onTap: openVoiceAnalysis,
        ),
        const SizedBox(height: 14),
        featureCard(
          title: 'Emotional Questionnaire',
          subtitle: 'Answer questions about your emotional state',
          icon: Icons.assignment,
          color: AppColors.orange,
          onTap: openQuestionnaire,
        ),
        const SizedBox(height: 14),
        featureCard(
          title: 'Clinical Parameters',
          subtitle: 'Add heart rate, SpO2 and other measurements',
          icon: Icons.monitor_heart,
          color: AppColors.coral,
          onTap: openClinicalParameters,
        ),
        const SizedBox(height: 25),
        sectionHeading('Saved Assessments'),
        appCard(
          child: Column(
            children: [
              measurementRow(
                'Face records',
                faceCount.toString(),
                Icons.face,
              ),
              const Divider(color: AppColors.panelLight),
              measurementRow(
                'Voice records',
                voiceCount.toString(),
                Icons.mic,
              ),
              const Divider(color: AppColors.panelLight),
              measurementRow(
                'Questionnaire records',
                questionnaireRecords.length.toString(),
                Icons.assignment,
              ),
              const Divider(color: AppColors.panelLight),
              measurementRow(
                'Clinical records',
                clinicalRecords.length.toString(),
                Icons.monitor_heart,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        featureCard(
          title: 'Questionnaire History',
          subtitle: 'View your previous questionnaire responses',
          icon: Icons.history,
          color: AppColors.green,
          onTap: openQuestionnaireHistory,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget measurementRow(
    String title,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: AppColors.cyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // ANALYTICS PAGE
  // ==========================================================

  Widget buildAnalyticsPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        sectionHeading(
          'Assessment Analytics',
          subtitle: 'Overview of your saved assessment records',
        ),
        Row(
          children: [
            statCard(
              title: 'Total',
              value: totalRecords.toString(),
              icon: Icons.dataset,
              color: AppColors.cyan,
            ),
            const SizedBox(width: 10),
            statCard(
              title: 'Questionnaires',
              value: questionnaireRecords.length.toString(),
              icon: Icons.assignment,
              color: AppColors.orange,
            ),
            const SizedBox(width: 10),
            statCard(
              title: 'Clinical',
              value: clinicalRecords.length.toString(),
              icon: Icons.monitor_heart,
              color: AppColors.green,
            ),
          ],
        ),
        const SizedBox(height: 24),
        sectionHeading('Emotion Distribution'),
        buildEmotionChart(),
        const SizedBox(height: 24),
        sectionHeading('Face and Voice Comparison'),
        buildSourceComparison(),
        const SizedBox(height: 24),
        sectionHeading('Recent Emotion Activity'),
        buildRecentActivity(),
        const SizedBox(height: 24),
        sectionHeading('Questionnaire Records'),
        appCard(
          child: Text(
            'Total questionnaire assessments: ${questionnaireRecords.length}',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 18),
        sectionHeading('Clinical Records'),
        appCard(
          child: Text(
            'Total clinical parameter records: ${clinicalRecords.length}',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  // ==========================================================
  // EMOTION PIE CHART
  // ==========================================================

  Widget buildEmotionChart() {
    final counts = getEmotionCounts();

    if (counts.isEmpty) {
      return appCard(
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'No emotion records available yet.',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
        ),
      );
    }

    final colors = [
      AppColors.purple,
      AppColors.cyan,
      AppColors.green,
      AppColors.orange,
      AppColors.coral,
      Colors.blue,
      Colors.pink,
    ];

    final sections = <PieChartSectionData>[];

    int index = 0;

    counts.forEach((emotion, count) {
      sections.add(
        PieChartSectionData(
          value: count.toDouble(),
          title: '$count',
          color: colors[index % colors.length],
          radius: 65,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      index++;
    });

    return appCard(
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 38,
                sectionsSpace: 3,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 14,
            runSpacing: 12,
            children: counts.entries.map((entry) {
              final colorIndex =
                  counts.keys.toList().indexOf(entry.key);

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colors[colorIndex % colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${entry.key} (${entry.value})',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // FACE VS VOICE COMPARISON
  // ==========================================================

  Widget buildSourceComparison() {
    final highest = faceCount > voiceCount ? faceCount : voiceCount;

    return appCard(
      child: Column(
        children: [
          SizedBox(
            height: 210,
            child: BarChart(
              BarChartData(
                maxY: highest.toDouble() + 5,
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: faceCount.toDouble(),
                        color: AppColors.purple,
                        width: 35,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: voiceCount.toDouble(),
                        color: AppColors.cyan,
                        width: 35,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ],
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        String label = '';

                        if (value.toInt() == 0) {
                          label = 'Face';
                        } else if (value.toInt() == 1) {
                          label = 'Voice';
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                'Face: $faceCount',
                style: const TextStyle(color: AppColors.purple),
              ),
              Text(
                'Voice: $voiceCount',
                style: const TextStyle(color: AppColors.cyan),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RECENT ACTIVITY
  // ==========================================================

  Widget buildRecentActivity() {
    if (emotionRecords.isEmpty) {
      return appCard(
        child: const Center(
          child: Text(
            'No recent activity available.',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }

    final records = emotionRecords.take(5).toList();

    return Column(
      children: records.map((record) {
        final emotion =
            (record['emotion'] ?? 'Unknown').toString();

        final source =
            (record['source'] ?? 'Unknown').toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.panel,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Text(
                getEmotionIcon(emotion),
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emotion,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$source • ${formatDate(record['date'])}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ==========================================================
  // PROFILE PAGE
  // ==========================================================

  Widget buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.panel,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.purple,
                child: Icon(
                  Icons.person,
                  size: 45,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'MindCare User',
                style: TextStyle(
                  fontSize: 20,
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Your personal dashboard',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        sectionHeading('My Records'),
        featureCard(
          title: 'Emotion History',
          subtitle: 'View your face and voice analysis history',
          icon: Icons.history,
          color: AppColors.purple,
          onTap: () {
            setState(() {
              selectedIndex = 2;
            });
          },
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Questionnaire History',
          subtitle: 'View previous questionnaire assessments',
          icon: Icons.assignment_outlined,
          color: AppColors.orange,
          onTap: openQuestionnaireHistory,
        ),
        const SizedBox(height: 12),
        featureCard(
          title: 'Clinical Parameters',
          subtitle: 'View and add clinical measurements',
          icon: Icons.monitor_heart_outlined,
          color: AppColors.coral,
          onTap: openClinicalParameters,
        ),
        const SizedBox(height: 25),
        sectionHeading('Reports'),
        featureCard(
          title: 'Progress Report',
          subtitle: 'Generate and save your PDF report',
          icon: Icons.picture_as_pdf,
          color: AppColors.green,
          onTap: openProgressReport,
        ),
        const SizedBox(height: 25),
        sectionHeading('Account'),
        featureCard(
          title: 'Refresh Data',
          subtitle: 'Reload your saved records',
          icon: Icons.refresh,
          color: AppColors.cyan,
          onTap: loadHistory,
        ),
        const SizedBox(height: 25),
        const Center(
          child: Text(
            'MindCare AI • Emotional Support System',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}