import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _historyKey = 'search_history';

  /// Get search history list
  Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  /// Add word to search history (removes duplicates, keeps most recent on top)
  Future<void> addToSearchHistory(String word) async {
    if (word.trim().isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_historyKey) ?? [];

    // Remove if already exists
    history.removeWhere((item) => item.toLowerCase() == word.toLowerCase());

    // Add to beginning
    history.insert(0, word);

    // Keep only last 50 searches
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }

    await prefs.setStringList(_historyKey, history);
  }

  /// Remove specific word from history
  Future<void> removeFromSearchHistory(String word) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_historyKey) ?? [];

    history.removeWhere((item) => item.toLowerCase() == word.toLowerCase());

    await prefs.setStringList(_historyKey, history);
  }

  /// Clear all search history
  Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
