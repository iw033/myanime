import 'package:myanime_1/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favourites are stored per user, as a list of anime IDs.
/// We save the ID (not the name) because the ID never changes and is what
/// the API uses to find the anime; names/titles can change or repeat.
class FavouritesService {
  FavouritesService._();

  static String? get _key {
    final user = AuthService.instance.currentUser;
    return user == null ? null : 'favourites_$user';
  }

  static Future<List<String>> getIds() async {
    final key = _key;
    if (key == null) return [];
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  /// Adds the id if missing, removes it if present. Returns the new list.
  static Future<List<String>> toggle(String id) async {
    final key = _key;
    if (key == null) return [];
    final prefs = await SharedPreferences.getInstance();
    final ids = List<String>.from(prefs.getStringList(key) ?? []);
    if (!ids.remove(id)) ids.add(id);
    await prefs.setStringList(key, ids);
    return ids;
  }

  static Future<void> remove(String id) async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final ids = List<String>.from(prefs.getStringList(key) ?? []);
    ids.remove(id);
    await prefs.setStringList(key, ids);
  }
}
