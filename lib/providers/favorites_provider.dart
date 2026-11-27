import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists favorite and recently opened tools across HomeScreen and tool AppBars.
class FavoritesProvider extends ChangeNotifier {
  static const _favPrefKey = 'favorite_tools_v1';
  static const _histPrefKey = 'history_tools_v1';

  final Set<String> _favorites = {};
  final List<String> _history = [];

  FavoritesProvider() {
    _load();
  }

  Set<String> get favorites => Set.unmodifiable(_favorites);
  List<String> get history => List.unmodifiable(_history);

  bool isFavorite(String title) => _favorites.contains(title);

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favs = prefs.getStringList(_favPrefKey) ?? const [];
      final hist = prefs.getStringList(_histPrefKey) ?? const [];
      _favorites
        ..clear()
        ..addAll(favs);
      _history
        ..clear()
        ..addAll(hist);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleFavorite(String title) async {
    if (_favorites.contains(title)) {
      _favorites.remove(title);
    } else {
      _favorites.add(title);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favPrefKey, _favorites.toList());
    } catch (_) {}
  }

  Future<void> recordHistory(String title) async {
    _history.remove(title);
    _history.insert(0, title);
    if (_history.length > 20) _history.removeLast();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_histPrefKey, _history);
    } catch (_) {}
  }

  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_histPrefKey);
    } catch (_) {}
  }
}
