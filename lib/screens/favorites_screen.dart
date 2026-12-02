import 'package:flutter/material.dart';

import '../models/item_model.dart';

class FavoritesScreen extends StatelessWidget {
  final List<ItemModel> items;
  final List<int> favoriteIds;
  final Future<void> Function(int) onFavoriteChanged;
  final Future<void> Function(ItemModel) onItemSelected;

  const FavoritesScreen({
    super.key,
    required this.items,
    required this.favoriteIds,
    required this.onFavoriteChanged,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final favorites = items
        .where((item) => favoriteIds.contains(item.id))
        .toList();

    if (favorites.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'У вас поки немає обраних страв',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final item = favorites[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFD7CCC8),
              child: Icon(
                Icons.restaurant,
                color: Color(0xFF795548),
              ),
            ),
            title: Text(
              item.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${item.price.toStringAsFixed(0)} грн',
            ),
            trailing: IconButton(
              icon: const Icon(
                Icons.favorite,
                color: Colors.red,
              ),
              onPressed: () => onFavoriteChanged(item.id),
            ),
            onTap: () => onItemSelected(item),
          ),
        );
      },
    );
  }
}