import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoritesService {
  static const String _favoritesKey = 'favorites';

  static Future<void> addToFavorites(String bookTitle, int pageIndex, String imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(_favoritesKey) ?? [];
    
    String favoriteData = jsonEncode({
      'bookTitle': bookTitle,
      'pageIndex': pageIndex,
      'imagePath': imagePath,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });

    if (!favorites.contains(favoriteData)) {
      favorites.add(favoriteData);
      await prefs.setStringList(_favoritesKey, favorites);
    }
  }

  static Future<void> removeFromFavorites(String bookTitle, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(_favoritesKey) ?? [];
    
    favorites.removeWhere((favorite) {
      Map<String, dynamic> data = jsonDecode(favorite);
      return data['bookTitle'] == bookTitle && data['pageIndex'] == pageIndex;
    });

    await prefs.setStringList(_favoritesKey, favorites);
  }

  static Future<List<Map<String, dynamic>>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(_favoritesKey) ?? [];
    
    return favorites.map((favorite) {
      return Map<String, dynamic>.from(jsonDecode(favorite));
    }).toList();
  }

  static Future<bool> isFavorite(String bookTitle, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(_favoritesKey) ?? [];
    
    return favorites.any((favorite) {
      Map<String, dynamic> data = jsonDecode(favorite);
      return data['bookTitle'] == bookTitle && data['pageIndex'] == pageIndex;
    });
  }
}
