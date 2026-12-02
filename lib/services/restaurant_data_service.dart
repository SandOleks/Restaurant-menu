
import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/item_model.dart';
import 'local_storage_service.dart';

class RestaurantDataService {
  static Future<List<ItemModel>> loadItems() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/items.json',
      );

      final List<dynamic> data = jsonDecode(jsonString);

      final items = data.map((item) {
        return ItemModel.fromJson(item);
      }).toList();

      await LocalStorageService.saveItems(items);

      return items;
    } catch (e) {
      final savedItems = await LocalStorageService.loadItems();

      if (savedItems != null) {
        return savedItems;
      }

      rethrow;
    }
  }
}
