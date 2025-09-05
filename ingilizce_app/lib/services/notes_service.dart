import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class NotesService {
  static String _keyFor(String bookTitle, int pageIndex) => 'note_${bookTitle}_$pageIndex';

  static Future<void> saveNote(String bookTitle, int pageIndex, String text) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode({
      'text': text,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
    await prefs.setString(_keyFor(bookTitle, pageIndex), data);
  }

  static Future<String?> getNote(String bookTitle, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(bookTitle, pageIndex));
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map['text'] as String?;
    } catch (_) {
      return raw; // eski format varsa
    }
  }

  static Future<bool> hasNote(String bookTitle, int pageIndex) async {
    final text = await getNote(bookTitle, pageIndex);
    return (text != null && text.trim().isNotEmpty);
  }

  static Future<void> deleteNote(String bookTitle, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(bookTitle, pageIndex));
  }
}
