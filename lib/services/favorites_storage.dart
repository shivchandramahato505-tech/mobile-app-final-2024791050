import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

// Saves favorite meals on this device using shared_preferences.
class FavoritesStorage {
  static const String _storageKey = 'favorite_meals';

  Future<List<Meal>> getFavorites() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    final List<String> savedMeals =
        preferences.getStringList(_storageKey) ?? [];
    final List<Meal> favorites = [];

    for (final String savedMeal in savedMeals) {
      try {
        final Object? decoded = jsonDecode(savedMeal);
        if (decoded is Map<String, dynamic>) {
          final Meal meal = Meal.fromJson(decoded);
          if (meal.idMeal.isNotEmpty) {
            favorites.add(meal);
          }
        }
      } catch (_) {
        // Skip a damaged saved entry instead of crashing the whole screen.
      }
    }

    return favorites;
  }

  Future<void> addFavorite(Meal meal) async {
    if (meal.idMeal.isEmpty) {
      return;
    }

    final List<Meal> favorites = await getFavorites();
    final bool alreadySaved = favorites.any(
      (Meal favorite) => favorite.idMeal == meal.idMeal,
    );
    if (alreadySaved) {
      return;
    }

    favorites.add(meal);
    await _saveFavorites(favorites);
  }

  Future<void> removeFavorite(String id) async {
    final List<Meal> favorites = await getFavorites();
    favorites.removeWhere((Meal meal) => meal.idMeal == id);
    await _saveFavorites(favorites);
  }

  Future<bool> isFavorite(String id) async {
    final List<Meal> favorites = await getFavorites();
    return favorites.any((Meal meal) => meal.idMeal == id);
  }

  Future<void> _saveFavorites(List<Meal> favorites) async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    final List<String> encodedMeals = favorites
        .map((Meal meal) => jsonEncode(meal.toJson()))
        .toList();
    await preferences.setStringList(_storageKey, encodedMeals);
  }
}
