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

  static const Color background = Color(0xFF0D0E20);
  static const Color panel = Color(0xFF191A31);
  static const Color purple = Color(0xFF6558D3);
  static const Color cyan = Color(0xFF08B9E9);
  static const Color green = Color(0xFF21B99A);
  static const Color orange = Color(0xFFFF9C25);
  static const Color muted = Color(0xFF9A9BB5);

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

    final savedRecords =
        prefs.getStringList(_storageKey) ?? [];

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

  Widget parameterField({
    required String label,
    required String unit,
    required IconData icon,
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: cyan, size: 21),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                unit,
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: muted),
              filled: true,
              fillColor: background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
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

    final heartRate = double.parse(heartRateController.text);
    final systolic = double.parse(systolicController.text);
    final diastolic = double.parse(diastolicController.text);
    final spo2 = double.parse(spo2Controller.text);
    final sleep = double.parse(sleepController.text);
    final height = double.parse(heightController.text);
    final weight = double.parse(weightController.text);

    if (heartRate <= 0 || heartRate > 300) {
      showMessage('Please check the heart rate value.');
      return false;
    }

    if (systolic <= 0 || systolic > 300 ||
        diastolic <= 0 || diastolic > 200) {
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

      final history =
          prefs.getStringList(_storageKey) ?? [];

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

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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

  Widget historyCard(Map<String, dynamic> record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: green.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.health_and_safety,
                color: green,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Clinical Assessment',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(
                Icons.check_circle,
                color: green,
                size: 19,
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            formatDate(record['date']),
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),

          const Divider(height: 25),

          historyRow(
            'Heart Rate',
            '${record['heartRate']} BPM',
          ),
          historyRow(
            'Blood Pressure',
            '${record['systolic']}/${record['diastolic']} mmHg',
          ),
          historyRow(
            'SpO₂',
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

  Widget historyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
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
          backgroundColor: panel,
          title: const Text('Clear History?'),
          content: const Text(
            'Are you sure you want to delete all clinical records?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Clinical Parameters'),
        actions: [
          IconButton(
            onPressed: clearHistory,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear history',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: cyan),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF176B55),
                          Color(0xFF193C50),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.monitor_heart_outlined,
                          size: 40,
                          color: Colors.white,
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Clinical Data Entry',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Record your measurements for '
                                'progress monitoring.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Enter Clinical Measurements',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'Enter measured values accurately.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 20),

                  parameterField(
                    label: 'Heart Rate',
                    unit: 'BPM',
                    icon: Icons.favorite,
                    controller: heartRateController,
                    hint: 'Example: 75',
                  ),

                  parameterField(
                    label: 'Systolic Blood Pressure',
                    unit: 'mmHg',
                    icon: Icons.monitor_heart,
                    controller: systolicController,
                    hint: 'Example: 120',
                  ),

                  parameterField(
                    label: 'Diastolic Blood Pressure',
                    unit: 'mmHg',
                    icon: Icons.monitor_heart_outlined,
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
                    icon: Icons.bedtime,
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

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 53,
                    child: ElevatedButton.icon(
                      onPressed:
                          isSaving ? null : saveParameters,
                      icon: isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        isSaving
                            ? 'Saving...'
                            : 'Save Clinical Parameters',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Clinical Measurement History',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${records.length} Records',
                        style: const TextStyle(
                          color: cyan,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (records.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.monitor_heart_outlined,
                            color: muted,
                            size: 40,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No clinical records yet.',
                            style: TextStyle(color: muted),
                          ),
                        ],
                      ),
                    )
                  else
                    ...records.map(historyCard),

                  const SizedBox(height: 25),

                  const Text(
                    'Note: These measurements are manually entered '
                    'and are intended for informational purposes. '
                    'They do not provide a medical diagnosis.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}