import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // General operations
  static String? getString(String key) => _prefs?.getString(key);
  static Future<bool>? setString(String key, String value) => _prefs?.setString(key, value);

  static int getInt(String key, {int defaultValue = 0}) => _prefs?.getInt(key) ?? defaultValue;
  static Future<bool>? setInt(String key, int value) => _prefs?.setInt(key, value);

  static bool getBool(String key, {bool defaultValue = false}) => _prefs?.getBool(key) ?? defaultValue;
  static Future<bool>? setBool(String key, bool value) => _prefs?.setBool(key, value);

  // Theme configuration
  static bool get isDarkMode => getBool('is_dark_mode', defaultValue: true);
  static Future<void> setDarkMode(bool value) async => await setBool('is_dark_mode', value);

  // User Stats & Gamification
  static int get xp => getInt('tanios_xp', defaultValue: 120);
  static Future<void> addXp(int amount) async => await setInt('tanios_xp', xp + amount);
  static Future<void> setXp(int val) async => await setInt('tanios_xp', val);

  static int get streak => getInt('tanios_streak', defaultValue: 3);
  static Future<void> setStreak(int val) async => await setInt('tanios_streak', val);

  static String get selectedClass => getString('tanios_selected_class') ?? 'Class 10';
  static Future<void> setSelectedClass(String val) async => await setString('tanios_selected_class', val);

  static String get selectedBoard => getString('tanios_selected_board') ?? 'CBSE';
  static Future<void> setSelectedBoard(String val) async => await setString('tanios_selected_board', val);

  // Saved materials caching (Offline Fallback helper)
  static List<Map<String, dynamic>> getSavedMaterials(String userId) {
    final raw = getString('fallback_documents_$userId');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveMaterialLocal(String userId, Map<String, dynamic> doc) async {
    final list = getSavedMaterials(userId);
    final idx = list.indexWhere((element) => element['id'] == doc['id']);
    if (idx >= 0) {
      list[idx] = doc;
    } else {
      list.add(doc);
    }
    await setString('fallback_documents_$userId', jsonEncode(list));
  }

  static Future<void> deleteMaterialLocal(String userId, String id) async {
    final list = getSavedMaterials(userId);
    list.removeWhere((element) => element['id'] == id);
    await setString('fallback_documents_$userId', jsonEncode(list));
  }

  // Saved chat history local fallback helper
  static List<Map<String, dynamic>> getChatSessions(String userId) {
    final raw = getString('fallback_chats_$userId');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveChatSessionLocal(String userId, Map<String, dynamic> session) async {
    final list = getChatSessions(userId);
    final idx = list.indexWhere((element) => element['id'] == session['id']);
    if (idx >= 0) {
      list[idx] = session;
    } else {
      list.add(session);
    }
    await setString('fallback_chats_$userId', jsonEncode(list));
  }
}
