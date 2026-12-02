
import 'package:flutter/material.dart';

import '../models/item_model.dart';

class DetailsScreen extends StatefulWidget {
  final ItemModel item;
  final bool isFavorite;
  final Future<void> Function() onFavoriteChanged;

  const DetailsScreen({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late bool _isFavorite;
  bool _isChangingFavorite = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  Future<void> _toggleFavorite() async {
    if (_isChangingFavorite) return;

    setState(() {
      _isChangingFavorite = true;
    });

    try {
      await widget.onFavoriteChanged();

      if (!mounted) return;

      setState(() {
        _isFavorite = !_isFavorite;
        _isChangingFavorite = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isChangingFavorite = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.item.title),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        actions: [
          IconButton(
            onPressed: _isChangingFavorite ? null : _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: 'dish-${widget.item.id}',
              child: widget.item.image.isNotEmpty
                  ? Image.asset(
                widget.item.image,
                height: 280,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 280,
                    color: colors.surfaceContainerHighest,
                    child: Icon(
                      Icons.restaurant,
                      size: 100,
                      color: colors.primary,
                    ),
                  );
                },
              )
                  : Container(
                height: 280,
                color: colors.surfaceContainerHighest,
                child: Icon(
                  Icons.restaurant,
                  size: 100,
                  color: colors.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.item.description,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '${widget.item.price.toStringAsFixed(2)} грн',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed:
                      _isChangingFavorite ? null : _toggleFavorite,
                      icon: Icon(
                        _isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                      ),
                      label: Text(
                        _isFavorite
                            ? 'Видалити з обраного'
                            : 'Додати в обране',
                      ),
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
