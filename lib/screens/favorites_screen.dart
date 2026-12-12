import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/error_with_retry.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

// Reads saved meals from local storage and refreshes when asked by the parent.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => FavoritesScreenState();
}

// Public so TasteBudHome can refresh this screen when its tab is selected.
class FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _favoritesStorage = FavoritesStorage();
  List<Meal> _favorites = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  // Called on first display, after returning from details, and on tab selection.
  Future<void> refresh() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final List<Meal> favorites = await _favoritesStorage.getFavorites();
      if (!mounted) return;
      setState(() {
        _favorites = favorites;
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

  String _readableError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _openMeal(Meal meal) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => MealDetailScreen(meal: meal),
      ),
    );
    // The user might have removed this meal while viewing its details.
    await refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ErrorWithRetry(
        message: _errorMessage!,
        onRetry: refresh,
      );
    }

    if (_favorites.isEmpty) {
      return const Center(child: Text('No favorites yet'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _favorites.length,
      itemBuilder: (BuildContext context, int index) {
        final Meal meal = _favorites[index];
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }
}
