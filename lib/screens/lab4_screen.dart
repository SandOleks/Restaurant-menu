
import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../services/local_storage_service.dart';
import '../services/restaurant_data_service.dart';

import 'menu_screen.dart';
import 'profile_screen.dart';
import 'favorites_screen.dart';
import 'details_screen.dart';

class Lab4Screen extends StatefulWidget {
  const Lab4Screen({super.key});

  @override
  State<Lab4Screen> createState() => _Lab4ScreenState();
}

class _Lab4ScreenState extends State<Lab4Screen> {
  List<ItemModel> items = [];
  List<int> favoriteIds = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final loadedItems = await RestaurantDataService.loadItems();
    final loadedFavorites =
    await LocalStorageService.loadFavoriteIds();

    if (!mounted) return;

    setState(() {
      items = loadedItems;
      favoriteIds = loadedFavorites;
      isLoading = false;
    });
  }

  Future<void> _toggleFavorite(int id) async {
    setState(() {
      if (favoriteIds.contains(id)) {
        favoriteIds.remove(id);
      } else {
        favoriteIds.add(id);
      }
    });

    await LocalStorageService.saveFavoriteIds(favoriteIds);
  }

  Future<void> _openDetails(ItemModel item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(
          item: item,
          isFavorite: favoriteIds.contains(item.id),
          onFavoriteChanged: () async {
            await _toggleFavorite(item.id);
          },
        ),
      ),
    );

    await _loadData();
  }

  Future<void> _openFavorites() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesScreen(
          items: items,
          favoriteIds: favoriteIds,
          onFavoriteChanged: _toggleFavorite,
          onItemSelected: _openDetails,
        ),
      ),
    );

    await _loadData();
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  Future<void> _openMenu() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MenuScreen(),
      ),
    );

    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade50,
      appBar: AppBar(
        title: const Text('Меню ресторану'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Обране',
            onPressed: _openFavorites,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Профіль',
            onPressed: _openProfile,
          ),
        ],
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.brown.shade700,
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.restaurant,
                    size: 90,
                    color: Colors.white,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Ласкаво просимо!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Смачна їжа та приємна атмосфера',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.restaurant_menu,
                        color: Colors.brown,
                        size: 35,
                      ),
                      title: const Text(
                        'Наше меню',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Перегляньте доступні страви ресторану',
                      ),
                      onTap: _openMenu,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 35,
                      ),
                      title: const Text(
                        'Обрані страви',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Ваш список улюблених страв',
                      ),
                      onTap: _openFavorites,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.person,
                        color: Colors.brown,
                        size: 35,
                      ),
                      title: const Text(
                        'Мій профіль',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Перегляд особистих даних',
                      ),
                      onTap: _openProfile,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _openMenu,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      child: const Text(
                        'Переглянути меню',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _openFavorites,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.brown,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      child: const Text(
                        'Обране',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _openProfile,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.brown,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      child: const Text(
                        'Мій профіль',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.brown.shade100,
              child: const Column(
                children: [
                  Icon(
                    Icons.local_dining,
                    size: 45,
                    color: Colors.brown,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Дякуємо за відвідування!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
