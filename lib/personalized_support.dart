import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'emotion_history.dart';

// Lavender theme
const Color supportBackground = Color(0xFFF7F5FF);
const Color supportPanel = Colors.white;
const Color supportPurple = Color(0xFF6558D3);
const Color supportCyan = Color(0xFF08A8D6);
const Color supportGreen = Color(0xFF21A987);
const Color supportOrange = Color(0xFFE99A39);
const Color supportWhite = Colors.white;
const Color supportMuted = Color(0xFF85819C);
const Color supportDark = Color(0xFF292641);
const Color supportLavender = Color(0xFFEDEAFF);

class SupportData {
  final List<Map<String, dynamic>> emotions;
  final List<Map<String, dynamic>> questionnaires;
  final List<Map<String, dynamic>> clinical;

  SupportData({
    required this.emotions,
    required this.questionnaires,
    required this.clinical,
  });

  static List<Map<String, dynamic>> decode(List<String>? values) {
    final result = <Map<String, dynamic>>[];

    for (final value in values ?? <String>[]) {
      try {
        final decoded = jsonDecode(value);

        if (decoded is Map) {
          result.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {
        // Ignore invalid saved records.
      }
    }

    return result;
  }

  static Future<SupportData> load() async {
    final prefs = await SharedPreferences.getInstance();

    return SupportData(
      emotions: decode(prefs.getStringList('emotion_history')),
      questionnaires: decode(
        prefs.getStringList('questionnaire_history'),
      ),
      clinical: decode(
        prefs.getStringList('clinical_parameters_history'),
      ),
    );
  }
}

class PersonalizedSupportPage extends StatefulWidget {
  const PersonalizedSupportPage({super.key});

  @override
  State<PersonalizedSupportPage> createState() =>
      _PersonalizedSupportPageState();
}

class _PersonalizedSupportPageState
    extends State<PersonalizedSupportPage> {
  late Future<SupportData> historyFuture;

  final TextEditingController journalController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    historyFuture = SupportData.load();
  }

  Future<void> refreshHistory() async {
    setState(() {
      historyFuture = SupportData.load();
    });

    await historyFuture;
  }

  @override
  void dispose() {
    journalController.dispose();
    super.dispose();
  }

  Map<String, dynamic> getSupport(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'sad':
        return {
          'title': 'A Little Care for You ❤️',
          'message':
              'It is okay to have difficult days. Be gentle with yourself. You do not have to figure everything out at once.',
          'color': const Color(0xFF8B70DB),
          'icon': Icons.favorite,
          'activities': [
            [
              'Talk to Someone',
              'Connect with someone you trust.',
              Icons.people,
              supportGreen
            ],
            [
              'Listen to Music',
              'Enjoy music that lifts your mood.',
              Icons.music_note,
              supportPurple
            ],
            [
              'Write Your Thoughts',
              'Express your feelings in your journal.',
              Icons.edit_note,
              supportCyan
            ],
          ],
          'quote':
              'You are stronger than you think. Take one step at a time.',
        };

      case 'angry':
        return {
          'title': 'Find Your Calm 🌿',
          'message':
              'Give yourself a moment to pause. You can take time before reacting.',
          'color': supportOrange,
          'icon': Icons.spa,
          'activities': [
            [
              'Deep Breathing',
              'Try gentle and comfortable breathing.',
              Icons.air,
              supportGreen
            ],
            [
              'Take a Walk',
              'Walk slowly in a peaceful place.',
              Icons.directions_walk,
              supportOrange
            ],
            [
              'Relax Your Body',
              'Try gentle stretching.',
              Icons.self_improvement,
              supportPurple
            ],
          ],
          'quote': 'Pause. Breathe. Give yourself a moment.',
        };

      case 'fear':
      case 'fearful':
        return {
          'title': 'You Are Not Alone 💜',
          'message':
              'Take a moment to focus on the present. You can reach out to someone you trust.',
          'color': supportPurple,
          'icon': Icons.spa,
          'activities': [
            [
              '5-4-3-2-1 Exercise',
              'Notice your surroundings using your senses.',
              Icons.visibility,
              supportCyan
            ],
            [
              'Slow Breathing',
              'Take gentle, comfortable breaths.',
              Icons.air,
              supportGreen
            ],
            [
              'Talk to Someone',
              'Connect with a trusted person.',
              Icons.people,
              supportPurple
            ],
          ],
          'quote': 'Take things one moment at a time.',
        };

      case 'happy':
        return {
          'title': 'Keep Smiling! ☀️',
          'message':
              'Enjoy this moment and make time for the things that bring you joy.',
          'color': supportGreen,
          'icon': Icons.sentiment_very_satisfied,
          'activities': [
            [
              'Gratitude Journal',
              'Write three things you appreciate.',
              Icons.book,
              supportGreen
            ],
            [
              'Share Happiness',
              'Spend time with people you love.',
              Icons.favorite,
              supportPurple
            ],
            [
              'Stay Active',
              'Enjoy your favourite activity.',
              Icons.directions_run,
              supportOrange
            ],
          ],
          'quote':
              'Celebrate the little things that make you smile.',
        };

      case 'disgust':
        return {
          'title': 'Take a Refreshing Break 🌱',
          'message':
              'Give yourself some space and choose a comfortable activity.',
          'color': supportGreen,
          'icon': Icons.park,
          'activities': [
            [
              'Fresh Air',
              'Spend a few minutes somewhere comfortable.',
              Icons.park,
              supportGreen
            ],
            [
              'Mindful Breathing',
              'Focus gently on your breathing.',
              Icons.air,
              supportCyan
            ],
            [
              'Relaxing Music',
              'Listen to something peaceful.',
              Icons.music_note,
              supportPurple
            ],
          ],
          'quote':
              'A fresh start can begin with a small pause.',
        };

      case 'surprise':
        return {
          'title': 'Take a Moment ✨',
          'message':
              'Pause and notice how you feel about what just happened.',
          'color': supportOrange,
          'icon': Icons.lightbulb,
          'activities': [
            [
              'Reflect',
              'Write down what is on your mind.',
              Icons.edit_note,
              supportCyan
            ],
            [
              'Take a Break',
              'Give yourself a few quiet minutes.',
              Icons.coffee,
              supportOrange
            ],
            [
              'Mindfulness',
              'Focus on the present moment.',
              Icons.self_improvement,
              supportPurple
            ],
          ],
          'quote':
              'It is okay to pause and understand your feelings.',
        };

      default:
        return {
          'title': 'Care for Your Well-being 💙',
          'message':
              'Take small steps to look after yourself. A little time for yourself matters.',
          'color': supportCyan,
          'icon': Icons.favorite,
          'activities': [
            [
              'Breathing Exercise',
              'Try slow and comfortable breathing.',
              Icons.air,
              supportGreen
            ],
            [
              'Stay Hydrated',
              'Drink water and take a short break.',
              Icons.water_drop,
              supportCyan
            ],
            [
              'Mindfulness',
              'Spend a few minutes relaxing.',
              Icons.self_improvement,
              supportPurple
            ],
          ],
          'quote':
              'Your well-being matters. Make time for yourself.',
        };
    }
  }

  String getLatestEmotion(List<Map<String, dynamic>> records) {
    if (records.isEmpty) return 'Neutral';

    return records.first['emotion']?.toString() ?? 'Neutral';
  }

  String getLatestSourceEmotion(
    List<Map<String, dynamic>> records,
    String source,
  ) {
    for (final record in records) {
      if ((record['source'] ?? '').toString().toLowerCase() ==
          source.toLowerCase()) {
        return record['emotion']?.toString() ?? '-';
      }
    }

    return 'No record';
  }

  String getQuestionnaireMessage(
    List<Map<String, dynamic>> records,
  ) {
    if (records.isEmpty) {
      return 'Complete a questionnaire to receive additional support suggestions.';
    }

    final latest = records.first;

    return (latest['summary'] ?? 'Assessment completed').toString();
  }

  Widget sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: supportDark,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: supportMuted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget informationCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: supportPanel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFEAE7F5),
        ),
        boxShadow: [
          BoxShadow(
            color: supportPurple.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(
                  icon,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: supportDark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          ...children,
        ],
      ),
    );
  }

  Widget dataRow(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: supportMuted,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value?.toString() ?? '-',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: supportDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCombinedAssessment(SupportData data) {
    final questionnaire = data.questionnaires.isNotEmpty
        ? data.questionnaires.first
        : null;

    final clinical = data.clinical.isNotEmpty
        ? data.clinical.first
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(
          'Your Assessment Overview',
          'A summary of your latest saved assessment information.',
        ),

        informationCard(
          title: 'Emotion Analysis',
          icon: Icons.face_retouching_natural,
          color: supportPurple,
          children: [
            dataRow(
              'Latest Face Emotion',
              getLatestSourceEmotion(data.emotions, 'Face'),
            ),
            dataRow(
              'Latest Voice Emotion',
              getLatestSourceEmotion(data.emotions, 'Voice'),
            ),
            dataRow(
              'Total Emotion Records',
              data.emotions.length,
            ),
          ],
        ),

        informationCard(
          title: 'Questionnaire Assessment',
          icon: Icons.assignment_outlined,
          color: supportCyan,
          children: [
            if (questionnaire == null)
              const Text(
                'No questionnaire completed yet.',
                style: TextStyle(
                  color: supportMuted,
                  fontSize: 13,
                ),
              )
            else ...[
              dataRow(
                'Latest Score',
                '${questionnaire['totalScore'] ?? '-'} / ${questionnaire['maximumScore'] ?? '-'}',
              ),
              dataRow(
                'Assessment Summary',
                questionnaire['summary'] ?? '-',
              ),
              dataRow(
                'Completed',
                questionnaire['date'] ?? '-',
              ),
            ],
          ],
        ),

        informationCard(
          title: 'Clinical Measurements',
          icon: Icons.health_and_safety_outlined,
          color: supportGreen,
          children: [
            if (clinical == null)
              const Text(
                'No clinical measurements recorded yet.',
                style: TextStyle(
                  color: supportMuted,
                  fontSize: 13,
                ),
              )
            else ...[
              dataRow(
                'Heart Rate',
                '${clinical['heartRate'] ?? '-'} bpm',
              ),
              dataRow(
                'SpO₂',
                '${clinical['spo2'] ?? '-'}%',
              ),
              dataRow(
                'Blood Pressure',
                '${clinical['systolic'] ?? '-'} / ${clinical['diastolic'] ?? '-'} mmHg',
              ),
              dataRow(
                'Sleep Duration',
                '${clinical['sleepDuration'] ?? '-'} hours',
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget buildQuestionnaireSupport(
    List<Map<String, dynamic>> records,
  ) {
    if (records.isEmpty) return const SizedBox.shrink();

    final latest = records.first;

    final score = num.tryParse(
          latest['totalScore']?.toString() ?? '',
        ) ??
        0;

    String message;
    String title;
    Color color;

    // Questionnaire maximum score is 20.
    if (score > 15) {
      title = 'Consider Additional Support';
      message =
          'Your latest questionnaire indicates a higher frequency of reported difficulties. Consider talking with someone you trust or a qualified mental health professional.';
      color = supportOrange;
    } else if (score > 10) {
      title = 'Give Yourself Some Extra Care';
      message =
          'Your latest questionnaire indicates some emotional difficulties. Taking breaks, journaling and connecting with someone you trust may be helpful.';
      color = supportPurple;
    } else {
      title = 'Keep Checking In With Yourself';
      message =
          'Continue making time for activities that support your well-being. You can repeat the questionnaire later to reflect on any changes.';
      color = supportGreen;
    }

    return informationCard(
      title: 'Questionnaire-Based Support',
      icon: Icons.psychology_outlined,
      color: color,
      children: [
        Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          message,
          style: const TextStyle(
            color: supportMuted,
            height: 1.6,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  void openActivity(String title, String subtitle) {
    if (title.toLowerCase().contains('journal') ||
        title.toLowerCase().contains('thoughts')) {
      openJournal();
      return;
    }

    String instructions;

    if (title.toLowerCase().contains('breathing')) {
      instructions =
          'BREATHING EXERCISE\n\n'
          '1. Sit comfortably.\n\n'
          '2. Relax your shoulders.\n\n'
          '3. Breathe in gently for 4 seconds.\n\n'
          '4. Breathe out slowly for 6 seconds.\n\n'
          '5. Repeat comfortably for 2 minutes.\n\n'
          'Stop if you feel uncomfortable.';
    } else if (title.toLowerCase().contains('music')) {
      instructions =
          'RELAXING MUSIC\n\n'
          '1. Find a comfortable place.\n\n'
          '2. Play your favourite relaxing music.\n\n'
          '3. Sit comfortably and relax.\n\n'
          '4. Focus on the music.\n\n'
          '5. Enjoy a peaceful break.';
    } else if (title.toLowerCase().contains('mindful') ||
        title.toLowerCase().contains('5-4-3-2-1')) {
      instructions =
          'MINDFULNESS EXERCISE\n\n'
          '1. Notice 5 things you can see.\n\n'
          '2. Notice 4 things you can touch.\n\n'
          '3. Notice 3 things you can hear.\n\n'
          '4. Notice 2 things you can smell.\n\n'
          '5. Notice 1 thing you can taste.';
    } else if (title.toLowerCase().contains('walk') ||
        title.toLowerCase().contains('active')) {
      instructions =
          'PHYSICAL ACTIVITY\n\n'
          '1. Choose a safe place.\n\n'
          '2. Start with a gentle walk.\n\n'
          '3. Relax your body.\n\n'
          '4. Enjoy your surroundings.\n\n'
          '5. Stop whenever you need to.';
    } else if (title.toLowerCase().contains('talk')) {
      instructions =
          'CONNECT WITH SOMEONE\n\n'
          '1. Think of someone you trust.\n\n'
          '2. Send them a message or call them.\n\n'
          '3. Share what you feel comfortable sharing.\n\n'
          '4. Asking for support is okay.';
    } else {
      instructions =
          '$title\n\n$subtitle\n\n'
          'Take a few minutes to try this activity at your own pace.';
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: supportPanel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: supportDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              instructions,
              style: const TextStyle(
                color: supportMuted,
                height: 1.7,
                fontSize: 14,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Done',
                style: TextStyle(
                  color: supportPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> openJournal() async {
    journalController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: supportPanel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'My Mood Journal',
            style: TextStyle(
              color: supportDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: journalController,
            maxLines: 6,
            style: const TextStyle(
              color: supportDark,
            ),
            decoration: InputDecoration(
              hintText: 'Write your thoughts here...',
              hintStyle: const TextStyle(
                color: supportMuted,
              ),
              filled: true,
              fillColor: supportBackground,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(
                  color: Color(0xFFE2DDF5),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(
                  color: supportPurple,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: supportMuted),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = journalController.text.trim();

                if (text.isEmpty) return;

                final prefs = await SharedPreferences.getInstance();

                final entries =
                    prefs.getStringList('mood_journal_entries') ?? [];

                entries.insert(
                  0,
                  jsonEncode({
                    'entry': text,
                    'date': DateTime.now().toIso8601String(),
                  }),
                );

                await prefs.setStringList(
                  'mood_journal_entries',
                  entries,
                );

                if (!dialogContext.mounted) return;

                Navigator.pop(dialogContext);

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Your journal entry has been saved!',
                    ),
                    backgroundColor: supportGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: supportPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Save Entry'),
            ),
          ],
        );
      },
    );
  }

  Widget buildEmotionBanner(
    String latestEmotion,
    Map<String, dynamic> support,
  ) {
    final emotionColor = support['color'] as Color;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            emotionColor.withValues(alpha: 0.85),
            supportPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: supportPurple.withValues(alpha: 0.16),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              support['icon'] as IconData,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Latest detected expression: $latestEmotion',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            support['title'] as String,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            support['message'] as String,
            style: const TextStyle(
              color: Colors.white,
              height: 1.6,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'A little care goes a long way ✨',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildActivityCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => openActivity(title, subtitle),
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: supportPanel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFEAE7F5),
          ),
          boxShadow: [
            BoxShadow(
              color: supportPurple.withValues(alpha: 0.035),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(
                icon,
                color: color,
                size: 25,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: supportDark,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: supportMuted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildJournalButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: openJournal,
        icon: const Icon(Icons.edit_note, size: 22),
        label: const Text(
          'Write in My Mood Journal',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: supportPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 17),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: supportLavender,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: supportPurple,
            size: 20,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Important: Facial and voice emotion predictions are experimental estimates. Questionnaire scores are self-reported information. Clinical measurements are displayed as recorded and are not used to diagnose emotional or mental-health conditions. These activities are general well-being suggestions, not medical treatment.',
              style: TextStyle(
                color: supportMuted,
                fontSize: 11,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<SupportData>(
        future: historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: supportPurple,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: supportOrange,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load your support information.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: supportDark),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: refreshHistory,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data ??
              SupportData(
                emotions: [],
                questionnaires: [],
                clinical: [],
              );

          final latestEmotion = getLatestEmotion(data.emotions);
          final support = getSupport(latestEmotion);

          final activities =
              support['activities'] as List<List<dynamic>>;

          return RefreshIndicator(
            color: supportPurple,
            backgroundColor: Colors.white,
            onRefresh: refreshHistory,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page heading
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Support & Self-Care',
                              style: TextStyle(
                                color: supportDark,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'A little time for yourself matters 🌷',
                              style: TextStyle(
                                color: supportMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: supportLavender,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: IconButton(
                          onPressed: refreshHistory,
                          icon: const Icon(
                            Icons.refresh,
                            color: supportPurple,
                          ),
                          tooltip: 'Refresh information',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 23),

                  // Emotion-based support
                  buildEmotionBanner(
                    latestEmotion,
                    support,
                  ),

                  const SizedBox(height: 27),

                  // Combined assessment overview
                  buildCombinedAssessment(data),

                  const SizedBox(height: 8),

                  // Questionnaire-based support
                  buildQuestionnaireSupport(
                    data.questionnaires,
                  ),

                  const SizedBox(height: 12),

                  // Recommended activities
                  sectionTitle(
                    'Recommended Activities ✨',
                    'Explore activities suggested from your latest emotion record. Tap an activity to see how to try it.',
                  ),

                  ...activities.map((activity) {
                    return buildActivityCard(
                      title: activity[0] as String,
                      subtitle: activity[1] as String,
                      icon: activity[2] as IconData,
                      color: activity[3] as Color,
                    );
                  }),

                  const SizedBox(height: 10),

                  // Affirmation
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(23),
                    decoration: BoxDecoration(
                      color: supportLavender,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFFE2DDF5),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.format_quote,
                          color: supportOrange,
                          size: 37,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'A Thought for You',
                          style: TextStyle(
                            color: supportDark,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          support['quote'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: supportMuted,
                            fontSize: 14,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Mood journal
                  buildJournalButton(),

                  const SizedBox(height: 18),

                  // Disclaimer
                  buildDisclaimer(),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}