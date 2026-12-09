import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'auth_gate.dart';
import 'auth_service.dart';
import 'splash_screen.dart';

import 'face_camera_screen.dart'
    if (dart.library.html) 'face_camera_screen_stub.dart';

import 'voice_record_screen.dart';
import 'assessment_data.dart';
import 'personalized_support.dart';
import 'questionnaire_screen.dart';
import 'questionnaire_history_screen.dart';
import 'progress_report_screen.dart';
import 'clinical_parameters_screen.dart';
import 'overall_prediction_card.dart';

// ============================================================
// LIGHT THEME COLORS
// ============================================================

class AppColors {
  static const background = Color(0xFFF7F5FF);
  static const panel = Colors.white;
  static const panelLight = Color(0xFFEAE7F5);

  static const purple = Color(0xFF6558D3);
  static const cyan = Color(0xFF079FC7);
  static const green = Color(0xFF159D83);
  static const orange = Color(0xFFDB8518);
  static const coral = Color(0xFFE45D54);

  static const white = Color(0xFF29263D);
  static const muted = Color(0xFF77748D);

  static const lavender = Color(0xFFEDEAFF);
  static const border = Color(0xFFEAE7F3);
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
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.purple,
        colorScheme: const ColorScheme.light(
          primary: AppColors.purple,
          secondary: AppColors.cyan,
          surface: AppColors.panel,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: SplashScreen(
        nextScreen: AuthGate(
          child: const HomeDashboard(),
        ),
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
  // PROFILE ACTIONS
  // ==========================================================

  Future<void> openMyHistory() async {
    await loadHistory();

    if (!mounted) return;

    await openScreen(
      MyHistoryScreen(
        emotionRecords: emotionRecords,
        questionnaireRecords: questionnaireRecords,
        clinicalRecords: clinicalRecords,
      ),
    );
  }

  Future<void> openSettings() async {
    await openScreen(const SettingsScreen());
  }

  Future<void> openAboutApp() async {
    await openScreen(const AboutAppScreen());
  }

  Future<void> confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout from MindCare AI?',
            style: TextStyle(color: AppColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => AuthGate(
          child: const HomeDashboard(),
        ),
      ),
      (route) => false,
    );
  }

  // ==========================================================
  // DATA HELPERS
  // ==========================================================

  int get totalRecords =>
      emotionRecords.length +
      questionnaireRecords.length +
      clinicalRecords.length;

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
      final emotion =
          (record['emotion'] ?? 'Unknown').toString();

      counts[emotion] = (counts[emotion] ?? 0) + 1;
    }

    return counts;
  }

  String latestEmotion() {
    if (emotionRecords.isEmpty) {
      return 'No analysis yet';
    }

    return (emotionRecords.first['emotion'] ?? 'Unknown')
        .toString();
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
        return buildOverallReportPage();
      case 2:
        return const PersonalizedSupportPage();
      case 3:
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
        return 'Overall Assessment';
      case 2:
        return 'Support';
      case 3:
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
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadHistory,
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.purple,
            ),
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
        backgroundColor: Colors.white,
        elevation: 8,
        indicatorColor: AppColors.lavender,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index == 1) {
            loadHistory();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: AppColors.purple,
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(
              Icons.assignment_rounded,
              color: AppColors.purple,
            ),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(
              Icons.favorite_rounded,
              color: AppColors.purple,
            ),
            label: 'Support',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: AppColors.purple,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // COMMON WIDGETS
  // ==========================================================

  Widget sectionHeading(
    String title, {
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 14,
        top: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 19,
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
    EdgeInsets padding = const EdgeInsets.all(17),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 13),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              maxLines: 2,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 10,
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
      borderRadius: BorderRadius.circular(19),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color, size: 26),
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
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.muted,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // HOME DASHBOARD GRID CARD
  // ==========================================================

  Widget homeFeatureCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 55,
              width: 55,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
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
    final emotion = latestEmotion();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 25),
      children: [
        Container(
          height: 190,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF5145C8),
                Color(0xFF7770E8),
                Color(0xFF9B8FEF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withValues(alpha: 0.20),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FutureBuilder<String>(
                      future: AuthService.getUserName(),
                      builder: (context, snapshot) {
                        final name = snapshot.data ?? 'User';

                        return Text(
                          'Hello, $name!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'A little for you 🌷',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      'Take a moment for yourself. You deserve care, peace and happiness.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Center(
                  child: Container(
                    height: 125,
                    width: 125,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 2,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.psychology_alt_rounded,
                          size: 88,
                          color: Colors.white,
                        ),
                        Positioned(
                          right: 12,
                          top: 15,
                          child: Container(
                            height: 38,
                            width: 38,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFD5E5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: Color(0xFFE75A91),
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Explore MindCare AI',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Choose a feature to get started',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 17),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 13,
          mainAxisSpacing: 13,
          childAspectRatio: 1.35,
          children: [
            homeFeatureCard(
              title: 'Face Analysis',
              icon: Icons.face_retouching_natural,
              color: AppColors.purple,
              onTap: openFaceAnalysis,
            ),
            homeFeatureCard(
              title: 'Voice Analysis',
              icon: Icons.mic_rounded,
              color: AppColors.cyan,
              onTap: openVoiceAnalysis,
            ),
            homeFeatureCard(
              title: 'Questionnaire',
              icon: Icons.assignment_rounded,
              color: const Color(0xFF6478DB),
              onTap: openQuestionnaire,
            ),
            homeFeatureCard(
              title: 'Clinical Parameters',
              icon: Icons.monitor_heart_rounded,
              color: AppColors.green,
              onTap: openClinicalParameters,
            ),
          ],
        ),

        const SizedBox(height: 27),

        const Text(
          'Your Emotional Status',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 62,
                width: 62,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2C9),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  getEmotionIcon(emotion),
                  style: const TextStyle(fontSize: 34),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Latest recorded emotion',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      emotion,
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      emotionRecords.isEmpty
                          ? 'Start your first analysis'
                          : 'Keep taking care of yourself!',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.show_chart_rounded,
                color: AppColors.purple,
                size: 32,
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Your Activity',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            statCard(
              title: 'Total Records',
              value: totalRecords.toString(),
              icon: Icons.folder_open_rounded,
              color: AppColors.cyan,
            ),
            const SizedBox(width: 10),
            statCard(
              title: 'Questionnaires',
              value: questionnaireRecords.length.toString(),
              icon: Icons.assignment_rounded,
              color: AppColors.orange,
            ),
            const SizedBox(width: 10),
            statCard(
              title: 'Clinical Records',
              value: clinicalRecords.length.toString(),
              icon: Icons.monitor_heart_rounded,
              color: AppColors.green,
            ),
          ],
        ),

        const SizedBox(height: 25),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Analysis',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  selectedIndex = 2;
                });
              },
              child: const Text(
                'View All',
                style: TextStyle(
                  color: AppColors.purple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (emotionRecords.isEmpty)
          appCard(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Your analysis records will appear here.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          )
        else
          ...emotionRecords.take(3).map((record) {
            final recordedEmotion =
                (record['emotion'] ?? 'Unknown').toString();
            final source =
                (record['source'] ?? 'Unknown').toString();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Text(
                    getEmotionIcon(recordedEmotion),
                    style: const TextStyle(fontSize: 27),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recordedEmotion,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          source,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatDate(record['date']),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            );
          }),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.favorite_rounded,
                color: AppColors.purple,
                size: 28,
              ),
              SizedBox(width: 13),
              Expanded(
                child: Text(
                  'You are not alone. Your mental health matters.',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  // ==========================================================
  // OVERALL ASSESSMENT / REPORT PAGE
  // ==========================================================

  Widget buildOverallReportPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        sectionHeading(
          'Your Overall Assessment',
          subtitle: 'Review the information saved from your assessments.',
        ),
        OverallPredictionCard(
          emotionRecords: emotionRecords,
          questionnaireRecords: questionnaireRecords,
          clinicalRecords: clinicalRecords,
        ),
        const SizedBox(height: 18),
        appCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.picture_as_pdf_rounded,
                color: AppColors.purple,
                size: 34,
              ),
              const SizedBox(height: 12),
              const Text(
                'Download Overall Report',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Generate a PDF containing your available assessment records and supportive guidance.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: openProgressReport,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Generate / Download PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        appCard(
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.cyan),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Only completed and saved assessments are included. Missing inputs should be shown as Not Completed.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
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
              const Divider(color: AppColors.border),
              measurementRow(
                'Voice records',
                voiceCount.toString(),
                Icons.mic,
              ),
              const Divider(color: AppColors.border),
              measurementRow(
                'Questionnaire records',
                questionnaireRecords.length.toString(),
                Icons.assignment,
              ),
              const Divider(color: AppColors.border),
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
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.purple, size: 21),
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
              color: AppColors.purple,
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
            const SizedBox(width: 9),
            statCard(
              title: 'Questionnaires',
              value: questionnaireRecords.length.toString(),
              icon: Icons.assignment,
              color: AppColors.orange,
            ),
            const SizedBox(width: 9),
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
    final highest =
        faceCount > voiceCount ? faceCount : voiceCount;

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
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                'Face: $faceCount',
                style: const TextStyle(
                  color: AppColors.purple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Voice: $voiceCount',
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontWeight: FontWeight.bold,
                ),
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
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  getEmotionIcon(emotion),
                  style: const TextStyle(fontSize: 26),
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
  // UPDATED PROFILE PAGE
  // ==========================================================

  Widget buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // USER PROFILE HEADER

        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF7669E8),
                Color(0xFF5142B4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 45,
                  color: AppColors.purple,
                ),
              ),
              const SizedBox(height: 14),

              FutureBuilder<String>(
                future: AuthService.getUserName(),
                builder: (context, snapshot) {
                  return Text(
                    snapshot.data ?? 'Loading...',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 21,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),

              const SizedBox(height: 5),

              FutureBuilder<String>(
                future: AuthService.getUserEmail(),
                builder: (context, snapshot) {
                  return Text(
                    snapshot.data ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  );
                },
              ),

              const SizedBox(height: 7),

              const Text(
                'Your personal dashboard',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        sectionHeading('My Account'),

        featureCard(
          title: 'My History',
          subtitle: 'View all your saved assessments and records',
          icon: Icons.history_rounded,
          color: AppColors.purple,
          onTap: openMyHistory,
        ),

        const SizedBox(height: 14),

        featureCard(
          title: 'Download Report',
          subtitle: 'View and save your assessment PDF report',
          icon: Icons.picture_as_pdf_rounded,
          color: AppColors.green,
          onTap: openProgressReport,
        ),

        const SizedBox(height: 25),

        sectionHeading('Application'),

        featureCard(
          title: 'Settings',
          subtitle: 'View application settings and information',
          icon: Icons.settings_rounded,
          color: AppColors.cyan,
          onTap: openSettings,
        ),

        const SizedBox(height: 14),

        featureCard(
          title: 'About App',
          subtitle: 'Learn more about MindCare AI',
          icon: Icons.info_outline_rounded,
          color: AppColors.orange,
          onTap: openAboutApp,
        ),

        const SizedBox(height: 25),

        sectionHeading('Account'),

        featureCard(
          title: 'Logout',
          subtitle: 'Securely sign out of your account',
          icon: Icons.logout_rounded,
          color: AppColors.coral,
          onTap: confirmLogout,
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

        const SizedBox(height: 15),
      ],
    );
  }
}

// ============================================================
// MY HISTORY SCREEN
// ============================================================

class MyHistoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> emotionRecords;
  final List<Map<String, dynamic>> questionnaireRecords;
  final List<Map<String, dynamic>> clinicalRecords;

  const MyHistoryScreen({
    super.key,
    required this.emotionRecords,
    required this.questionnaireRecords,
    required this.clinicalRecords,
  });

  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    try {
      final date = DateTime.parse(value.toString());
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  Widget historyCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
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
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My History'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // EMOTION HISTORY

          const Text(
            'Face and Voice Analysis',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 13),

          if (emotionRecords.isEmpty)
            historyCard(
              title: 'No emotion records',
              subtitle: 'Your face and voice results will appear here.',
              icon: Icons.face,
              color: AppColors.purple,
            )
          else
            ...emotionRecords.map((record) {
              final emotion =
                  (record['emotion'] ?? 'Unknown').toString();
              final source =
                  (record['source'] ?? 'Unknown').toString();
              final confidence = record['confidence'];

              return historyCard(
                title: '$source • $emotion',
                subtitle:
                    '${formatDate(record['date'])}'
                    '${confidence != null ? ' • Confidence: $confidence' : ''}',
                icon: source.toLowerCase().contains('voice')
                    ? Icons.mic
                    : Icons.face,
                color: AppColors.purple,
              );
            }),

          const SizedBox(height: 22),

          // QUESTIONNAIRE HISTORY

          const Text(
            'Questionnaire History',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 13),

          if (questionnaireRecords.isEmpty)
            historyCard(
              title: 'No questionnaire records',
              subtitle: 'Your completed assessments will appear here.',
              icon: Icons.assignment,
              color: AppColors.orange,
            )
          else
            ...questionnaireRecords.map((record) {
              final score =
                  record['totalScore'] ?? 'N/A';
              final maximum =
                  record['maximumScore'] ?? 'N/A';

              return historyCard(
                title: 'Questionnaire Assessment',
                subtitle:
                    'Score: $score / $maximum'
                    ' • ${formatDate(record['date'])}',
                icon: Icons.assignment_rounded,
                color: AppColors.orange,
              );
            }),

          const SizedBox(height: 22),

          // CLINICAL HISTORY

          const Text(
            'Clinical Parameters History',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 13),

          if (clinicalRecords.isEmpty)
            historyCard(
              title: 'No clinical records',
              subtitle: 'Your saved clinical measurements will appear here.',
              icon: Icons.monitor_heart,
              color: AppColors.green,
            )
          else
            ...clinicalRecords.map((record) {
              final details = record.entries
                  .where((entry) =>
                      entry.key.toLowerCase() != 'date')
                  .map((entry) => '${entry.key}: ${entry.value}')
                  .join(' • ');

              return historyCard(
                title: 'Clinical Assessment',
                subtitle:
                    '$details\n${formatDate(record['date'])}',
                icon: Icons.monitor_heart_rounded,
                color: AppColors.green,
              );
            }),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}

// ============================================================
// SETTINGS SCREEN
// ============================================================

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget settingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.purple),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Application Information',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          settingsItem(
            icon: Icons.person_outline,
            title: 'Account',
            subtitle: 'Your account information is managed securely.',
          ),

          settingsItem(
            icon: Icons.lock_outline,
            title: 'Privacy and Security',
            subtitle: 'Your login credentials are stored securely on this device.',
          ),

          settingsItem(
            icon: Icons.notifications_none,
            title: 'Notifications',
            subtitle: 'Notification preferences are not configured yet.',
          ),

          settingsItem(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: 'MindCare AI currently uses its default light theme.',
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Text(
              'Settings information is displayed here. '
              'Additional preferences can be implemented in a future version.',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ABOUT APP SCREEN
// ============================================================

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('About App'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7669E8),
                  Color(0xFF5142B4),
                ],
              ),
              borderRadius: BorderRadius.circular(23),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.psychology_alt_rounded,
                  color: Colors.white,
                  size: 75,
                ),
                SizedBox(height: 15),
                Text(
                  'MindCare AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Emotional Difficulty Risk Detection and Support System',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'About the Project',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'MindCare AI is an AI-based student project designed '
              'to identify possible emotional difficulties using '
              'facial expression analysis, voice analysis, '
              'questionnaire responses and clinical parameters.\n\n'
              'The application combines assessment information '
              'to provide an overview and suggest supportive '
              'activities that may help users take care of their '
              'emotional well-being.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13,
                height: 1.7,
              ),
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Main Features',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),

          const SizedBox(height: 12),

          _aboutFeature(
            Icons.face_retouching_natural,
            'Facial Emotion Detection',
          ),
          _aboutFeature(
            Icons.mic,
            'Voice Emotion Detection',
          ),
          _aboutFeature(
            Icons.assignment,
            'Emotional Questionnaire',
          ),
          _aboutFeature(
            Icons.monitor_heart,
            'Clinical Parameters',
          ),
          _aboutFeature(
            Icons.bar_chart,
            'Assessment Analytics and Reports',
          ),
          _aboutFeature(
            Icons.favorite,
            'Emotional Support Suggestions',
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Important Notice\n\n'
              'MindCare AI is an educational project and is not '
              'a medical diagnostic tool. Its predictions and '
              'suggestions should not replace professional '
              'medical advice, assessment or treatment.',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              'MindCare AI\nVersion 1.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

    static Widget _aboutFeature(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.purple,
            size: 22,
          ),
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
        ],
      ),
    );
  }
}