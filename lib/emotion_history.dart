import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class EmotionHistory {
  static const String _key = 'emotion_history';

  // Save Face or Voice emotion prediction
  static Future<void> savePrediction({
    required String emotion,
    required double confidence,
    String source = 'Unknown',
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final history = prefs.getStringList(_key) ?? [];

    final record = {
      'emotion': emotion,
      'confidence': confidence,
      'source': source,
      'date': DateTime.now().toIso8601String(),
    };

    // Add latest prediction at the beginning
    history.insert(0, jsonEncode(record));

    // Keep only the latest 100 records
    if (history.length > 100) {
      history.removeRange(100, history.length);
    }

    await prefs.setStringList(_key, history);
  }

  // Get all saved emotion predictions
  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();

    final history = prefs.getStringList(_key) ?? [];

    return history.map((item) {
      return Map<String, dynamic>.from(jsonDecode(item));
    }).toList();
  }

  // Clear all emotion history
  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);
  }
}