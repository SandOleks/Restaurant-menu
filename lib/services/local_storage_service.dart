import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/item_model.dart';

class LocalStorageService {
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _itemsKey = 'restaurant_items';
  static const String _favoritesKey = 'favorite_ids';

  static Future<void> saveUserData({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_nameKey, name);
    await prefs.setString(_emailKey, email);
  }

  static Future<Map<String, String>> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'name': prefs.getString(_nameKey) ?? '',
      'email': prefs.getString(_emailKey) ?? '',
    };
  }

  static Future<bool> isUserRegistered() async {
    final prefs = await SharedPreferences.getInstance();

    return (prefs.getString(_emailKey) ?? '').isNotEmpty;
  }

  static Future<void> saveItems(List<ItemModel> items) async {
    final prefs = await SharedPreferences.getInstance();

    final data = items.map((item) => item.toJson()).toList();

    await prefs.setString(_itemsKey, jsonEncode(data));
  }

  static Future<List<ItemModel>?> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_itemsKey);

    if (data == null) return null;

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((item) => ItemModel.fromJson(item))
        .toList();
  }

  static Future<void> saveFavoriteIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _favoritesKey,
      ids.map((id) => id.toString()).toList(),
    );
  }

  static Future<List<int>> loadFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();

    final ids = prefs.getStringList(_favoritesKey) ?? [];

    return ids.map(int.parse).toList();
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
  }
}