import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static String _keyFor(String bookTitle) => 'progress_$bookTitle';

  static Future<void> saveProgress(String bookTitle, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyFor(bookTitle), pageIndex);
  }

  static Future<int?> getProgress(String bookTitle) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyFor(bookTitle));
  }

  static Future<void> clearProgress(String bookTitle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(bookTitle));
  }
}
