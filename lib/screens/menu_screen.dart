
import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../screens/details_screen.dart';
import '../services/local_storage_service.dart';
import '../services/restaurant_data_service.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<ItemModel> _items = [];
  List<int> _favoriteIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final items = await RestaurantDataService.loadItems();
      final favorites = await LocalStorageService.loadFavoriteIds();

      if (!mounted) return;

      setState(() {
        _items = items;
        _favoriteIds = favorites;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Loading error: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite(int id) async {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });

    await LocalStorageService.saveFavoriteIds(_favoriteIds);
  }

  Future<void> _openDetails(ItemModel item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailsScreen(
          item: item,
          isFavorite: _favoriteIds.contains(item.id),
          onFavoriteChanged: () => _toggleFavorite(item.id),
        ),
      ),
    );

    if (mounted) {
      await _loadFavorites();
    }
  }

  Future<void> _loadFavorites() async {
    final favorites = await LocalStorageService.loadFavoriteIds();

    if (!mounted) return;

    setState(() {
      _favoriteIds = favorites;
    });
  }

  Widget _buildImage(ItemModel item) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 105,
        height: 105,
        child: item.image.trim().isNotEmpty
            ? Image.asset(
          item.image.trim(),
          fit: BoxFit.cover,
          width: 105,
          height: 105,
          errorBuilder: (context, error, stackTrace) {
            debugPrint(
              'Image loading error: ${item.image} - $error',
            );
            return _placeholder();
          },
        )
            : _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 105,
      height: 105,
      color: Colors.brown.shade100,
      child: const Icon(
        Icons.restaurant,
        size: 40,
        color: Colors.brown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Меню ресторану'),
          backgroundColor: Colors.brown,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Меню порожнє'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Меню ресторану'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final isFavorite = _favoriteIds.contains(item.id);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 3,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _openDetails(item),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    _buildImage(item),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${item.price.toStringAsFixed(0)} грн',
                            style: const TextStyle(
                              color: Colors.brown,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _toggleFavorite(item.id),
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isFavorite
                            ? Colors.red
                            : Colors.brown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
