
import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../services/local_storage_service.dart';
import '../services/restaurant_data_service.dart';

import 'details_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ItemModel> _items = [];
  List<int> _favoriteIds = [];

  bool _loading = true;
  int _selectedIndex = 0;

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
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Помилка завантаження: $e')),
      );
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
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) {
          return DetailsScreen(
            item: item,
            isFavorite: _favoriteIds.contains(item.id),
            onFavoriteChanged: () async {
              await _toggleFavorite(item.id);
            },
          );
        },
      ),
    );

    if (!mounted) return;

    setState(() {});
  }

  Future<void> _addItem() async {
    final formKey = GlobalKey<FormState>();

    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Додати страву'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Назва страви',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Введіть назву';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Опис',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Введіть опис';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Ціна',
                    ),
                    validator: (value) {
                      final price = double.tryParse(
                        value?.replaceAll(',', '.') ?? '',
                      );

                      if (price == null || price <= 0) {
                        return 'Введіть правильну ціну';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Скасувати'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Додати'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      final newId = _items.isEmpty
          ? 1
          : _items
          .map((item) => item.id)
          .reduce((a, b) => a > b ? a : b) +
          1;

      final newItem = ItemModel(
        id: newId,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        price: double.parse(
          priceController.text.replaceAll(',', '.'),
        ),
      );

      setState(() {
        _items.add(newItem);
      });

      await LocalStorageService.saveItems(_items);
    }

    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
  }

  Widget _buildMenu() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Наше меню',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: const Text('Додати'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              final isFavorite = _favoriteIds.contains(item.id);

              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(
                  milliseconds: 300 + index * 70,
                ),
                builder: (context, opacity, child) {
                  return Opacity(
                    opacity: opacity,
                    child: child,
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Hero(
                      tag: 'dish-${item.id}',
                      child: const CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(0xFFD7CCC8),
                        child: Icon(
                          Icons.restaurant_menu,
                          color: Color(0xFF795548),
                          size: 30,
                        ),
                      ),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${item.description}\n'
                          '${item.price.toStringAsFixed(0)} грн',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      onPressed: () => _toggleFavorite(item.id),
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          key: ValueKey(isFavorite),
                          color: isFavorite ? Colors.red : Colors.grey,
                        ),
                      ),
                    ),
                    onTap: () => _openDetails(item),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildMenu(),
      FavoritesScreen(
        items: _items,
        favoriteIds: _favoriteIds,
        onFavoriteChanged: _toggleFavorite,
        onItemSelected: _openDetails,
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Меню ресторану'),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Меню',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite),
            label: 'Обране',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Профіль',
          ),
        ],
      ),
    );
  }
}
