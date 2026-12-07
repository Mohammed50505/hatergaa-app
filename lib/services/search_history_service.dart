import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  SearchHistoryService._();

  static const _key = 'search_history';
  static const _maxItems = 6;

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? <String>[];
  }

  static Future<List<String>> add(String query) async {
    final q = query.trim();
    final items = await load();
    if (q.isEmpty) return items;
    items.remove(q);
    items.insert(0, q);
    if (items.length > _maxItems) {
      items.removeRange(_maxItems, items.length);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, items);
    return items;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }


}
