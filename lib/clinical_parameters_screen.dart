import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ClinicalParametersScreen extends StatefulWidget {
  const ClinicalParametersScreen({super.key});

  @override
  State<ClinicalParametersScreen> createState() =>
      _ClinicalParametersScreenState();
}

class _ClinicalParametersScreenState
    extends State<ClinicalParametersScreen> {
  static const String _storageKey = 'clinical_parameters_history';

  // Lavender theme
  static const Color background = Color(0xFFF7F5FF);
  static const Color purple = Color(0xFF6558D3);
  static const Color lavender = Color(0xFFEDEAFF);
  static const Color darkText = Color(0xFF292641);
  static const Color muted = Color(0xFF85819C);
  static const Color green = Color(0xFF21B99A);
  static const Color white = Colors.white;

  final heartRateController = TextEditingController();
  final systolicController = TextEditingController();
  final diastolicController = TextEditingController();
  final spo2Controller = TextEditingController();
  final sleepController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  List<Map<String, dynamic>> records = [];

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadRecords();
  }

  @override
  void dispose() {
    heartRateController.dispose();
    systolicController.dispose();
    diastolicController.dispose();
    spo2Controller.dispose();
    sleepController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();

    final savedRecords = prefs.getStringList(_storageKey) ?? [];

    final loaded = <Map<String, dynamic>>[];

    for (final item in savedRecords) {
      try {
        final decoded = jsonDecode(item);

        if (decoded is Map) {
          loaded.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {
        // Skip invalid records.
      }
    }

    if (!mounted) return;

    setState(() {
      records = loaded;
      isLoading = false;
    });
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

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: darkText,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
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

  Widget parameterField({
    required String label,
    required String unit,
    required IconData icon,
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: lavender,
        ),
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
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: purple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                unit,
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            style: const TextStyle(
              color: darkText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFFB8B4C9),
                fontSize: 13,
                fontWeight: FontWeight.normal,
              ),
              filled: true,
              fillColor: background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: lavender,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: purple,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool validateFields() {
    final controllers = [
      heartRateController,
      systolicController,
      diastolicController,
      spo2Controller,
      sleepController,
      heightController,
      weightController,
    ];

    for (final controller in controllers) {
      if (controller.text.trim().isEmpty) {
        showMessage('Please fill in all clinical parameters.');
        return false;
      }

      if (double.tryParse(controller.text.trim()) == null) {
        showMessage('Please enter valid numeric values.');
        return false;
      }
    }

    final heartRate = double.parse(heartRateController.text.trim());
    final systolic = double.parse(systolicController.text.trim());
    final diastolic = double.parse(diastolicController.text.trim());
    final spo2 = double.parse(spo2Controller.text.trim());
    final sleep = double.parse(sleepController.text.trim());
    final height = double.parse(heightController.text.trim());
    final weight = double.parse(weightController.text.trim());

    if (heartRate <= 0 || heartRate > 300) {
      showMessage('Please check the heart rate value.');
      return false;
    }

    if (systolic <= 0 ||
        systolic > 300 ||
        diastolic <= 0 ||
        diastolic > 200) {
      showMessage('Please check the blood pressure values.');
      return false;
    }

    if (spo2 < 0 || spo2 > 100) {
      showMessage('SpO₂ must be between 0 and 100.');
      return false;
    }

    if (sleep < 0 || sleep > 24) {
      showMessage('Sleep duration must be between 0 and 24 hours.');
      return false;
    }

    if (height <= 0 || height > 300) {
      showMessage('Please check the height value.');
      return false;
    }

    if (weight <= 0 || weight > 500) {
      showMessage('Please check the weight value.');
      return false;
    }

    return true;
  }

  Future<void> saveParameters() async {
    if (!validateFields()) return;

    setState(() {
      isSaving = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final history = prefs.getStringList(_storageKey) ?? [];

      // Keep the existing record structure unchanged.
      final record = {
        'date': DateTime.now().toIso8601String(),
        'heartRate': heartRateController.text.trim(),
        'systolic': systolicController.text.trim(),
        'diastolic': diastolicController.text.trim(),
        'spo2': spo2Controller.text.trim(),
        'sleepDuration': sleepController.text.trim(),
        'height': heightController.text.trim(),
        'weight': weightController.text.trim(),
      };

      history.insert(0, jsonEncode(record));

      if (history.length > 100) {
        history.removeRange(100, history.length);
      }

      await prefs.setStringList(_storageKey, history);

      heartRateController.clear();
      systolicController.clear();
      diastolicController.clear();
      spo2Controller.clear();
      sleepController.clear();
      heightController.clear();
      weightController.clear();

      await loadRecords();

      if (!mounted) return;

      showMessage('Clinical parameters saved successfully!');
    } catch (e) {
      showMessage('Unable to save parameters: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  String formatDate(dynamic value) {
    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$day/$month/${date.year}  $hour:$minute $period';
    } catch (_) {
      return 'Unknown date';
    }
  }

  Widget historyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: darkText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget historyCard(Map<String, dynamic> record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: lavender,
        ),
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
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F8F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: green,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'Clinical Assessment',
                  style: TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const Icon(
                Icons.check_circle,
                color: green,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            formatDate(record['date']),
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
          const Divider(
            height: 25,
            color: lavender,
          ),
          historyRow(
            'Heart Rate',
            '${record['heartRate']} BPM',
          ),
          historyRow(
            'Blood Pressure',
            '${record['systolic']}/${record['diastolic']} mmHg',
          ),
          historyRow(
            'Oxygen Saturation',
            '${record['spo2']}%',
          ),
          historyRow(
            'Sleep Duration',
            '${record['sleepDuration']} hours',
          ),
          historyRow(
            'Height',
            '${record['height']} cm',
          ),
          historyRow(
            'Weight',
            '${record['weight']} kg',
          ),
        ],
      ),
    );
  }

  Future<void> clearHistory() async {
    if (records.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Clear History?',
            style: TextStyle(
              color: darkText,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete all clinical records?',
            style: TextStyle(color: muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: muted),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_storageKey);

    await loadRecords();

    if (!mounted) return;

    showMessage('Clinical history cleared.');
  }

  Widget emptyHistory() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: lavender),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.monitor_heart_outlined,
            color: purple,
            size: 42,
          ),
          SizedBox(height: 12),
          Text(
            'No clinical records yet.',
            style: TextStyle(
              color: darkText,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your saved measurements will appear here.',
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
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
        centerTitle: false,
        title: const Text(
          'Clinical Parameters',
          style: TextStyle(
            color: darkText,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: darkText),
        actions: [
          IconButton(
            onPressed: clearHistory,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
            ),
            tooltip: 'Clear history',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: purple),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header card
                  Container(
                    width: double.infinity,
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
                            Icons.monitor_heart_outlined,
                            size: 31,
                            color: white,
                          ),
                        ),
                        const SizedBox(width: 15),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Clinical Data Entry',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: white,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Record your measurements for '
                                'progress monitoring.',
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

                  const SizedBox(height: 27),

                  sectionTitle(
                    'Enter Clinical Measurements',
                    'Enter your measured values accurately.',
                  ),

                  const SizedBox(height: 17),

                  parameterField(
                    label: 'Heart Rate',
                    unit: 'BPM',
                    icon: Icons.favorite_outline,
                    controller: heartRateController,
                    hint: 'Example: 75',
                  ),

                  parameterField(
                    label: 'Systolic Blood Pressure',
                    unit: 'mmHg',
                    icon: Icons.monitor_heart_outlined,
                    controller: systolicController,
                    hint: 'Example: 120',
                  ),

                  parameterField(
                    label: 'Diastolic Blood Pressure',
                    unit: 'mmHg',
                    icon: Icons.monitor_heart,
                    controller: diastolicController,
                    hint: 'Example: 80',
                  ),

                  parameterField(
                    label: 'Oxygen Saturation',
                    unit: '% SpO₂',
                    icon: Icons.air,
                    controller: spo2Controller,
                    hint: 'Example: 98',
                  ),

                  parameterField(
                    label: 'Sleep Duration',
                    unit: 'Hours',
                    icon: Icons.bedtime_outlined,
                    controller: sleepController,
                    hint: 'Example: 7.5',
                  ),

                  parameterField(
                    label: 'Height',
                    unit: 'cm',
                    icon: Icons.height,
                    controller: heightController,
                    hint: 'Example: 165',
                  ),

                  parameterField(
                    label: 'Weight',
                    unit: 'kg',
                    icon: Icons.monitor_weight_outlined,
                    controller: weightController,
                    hint: 'Example: 60',
                  ),

                  const SizedBox(height: 7),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : saveParameters,
                      icon: isSaving
                          ? const SizedBox(
                              height: 19,
                              width: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        isSaving
                            ? 'Saving...'
                            : 'Save Clinical Parameters',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: white,
                        disabledBackgroundColor: purple.withValues(
                          alpha: 0.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // History heading
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Clinical Measurement History',
                          style: TextStyle(
                            color: darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${records.length} Records',
                          style: const TextStyle(
                            color: purple,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (records.isEmpty)
                    emptyHistory()
                  else
                    ...records.map(historyCard),

                  const SizedBox(height: 20),

                  // Disclaimer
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
                          Icons.info_outline,
                          color: purple,
                          size: 19,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Note: These measurements are manually entered '
                            'and are intended for informational purposes. '
                            'They do not provide a medical diagnosis.',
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