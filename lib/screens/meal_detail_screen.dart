import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';

// Loads the full recipe and lets the user add or remove it from favorites.
class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({super.key, required this.meal});

  // This may be a short result from filter.php or search.php.
  final Meal meal;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _mealApi = MealApi();
  final FavoritesStorage _favoritesStorage = FavoritesStorage();

  Meal? _meal;
  bool _isLoading = true;
  bool _isFavorite = false;
  bool _isCheckingFavorite = true;
  bool _isSavingFavorite = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _meal = widget.meal;
    _loadMeal();
    _loadFavoriteState();
  }

  Future<void> _loadMeal() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final Meal? fullMeal =
          await _mealApi.fetchMealDetail(widget.meal.idMeal);
      if (fullMeal == null) {
        throw Exception('Recipe details were not found.');
      }
      if (!mounted) return;
      setState(() {
        _meal = fullMeal;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _readableError(error);
      });
    }
  }

  Future<void> _loadFavoriteState() async {
    try {
      final bool isFavorite =
          await _favoritesStorage.isFavorite(widget.meal.idMeal);
      if (!mounted) return;
      setState(() => _isFavorite = isFavorite);
    } catch (_) {
      // A storage read problem should not stop the recipe from being shown.
    } finally {
      if (mounted) {
        setState(() => _isCheckingFavorite = false);
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isCheckingFavorite || _isSavingFavorite) return;

    setState(() => _isSavingFavorite = true);
    try {
      final Meal mealToSave = _meal ?? widget.meal;
      if (_isFavorite) {
        await _favoritesStorage.removeFavorite(mealToSave.idMeal);
      } else {
        await _favoritesStorage.addFavorite(mealToSave);
      }

      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not update favorite: ${_readableError(error)}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingFavorite = false);
      }
    }
  }

  String _readableError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.trim().isEmpty) {
      return _imagePlaceholder(context);
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        return _imagePlaceholder(context);
      },
    );
  }

  Widget _imagePlaceholder(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 220,
      color: colorScheme.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, size: 56, color: colorScheme.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Meal meal = _meal ?? widget.meal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe details'),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove favorite' : 'Add favorite',
            onPressed: _isCheckingFavorite || _isSavingFavorite
                ? null
                : _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _ErrorWithRetry(message: _errorMessage!, onRetry: _loadMeal)
              : _buildMealDetails(meal),
    );
  }

  Widget _buildMealDetails(Meal meal) {
    final String category =
        meal.strCategory.isEmpty ? 'Unknown' : meal.strCategory;
    final String area = meal.strArea.isEmpty ? 'Unknown' : meal.strArea;
    final String instructions = meal.strInstructions.trim().isEmpty
        ? 'No instructions available.'
        : meal.strInstructions.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 230,
              child: _buildImage(meal.strMealThumb),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            meal.strMeal.isEmpty ? 'Untitled meal' : meal.strMeal,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text('Category: $category'),
          Text('Area: $area'),
          const SizedBox(height: 20),
          Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (meal.ingredients.isEmpty)
            const Text('No ingredients listed.')
          else
            for (final String ingredient in meal.ingredients)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• $ingredient'),
              ),
          const SizedBox(height: 20),
          Text('Instructions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(instructions),
        ],
      ),
    );
  }
}

class _ErrorWithRetry extends StatelessWidget {
  const _ErrorWithRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
