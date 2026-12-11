import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

// All requests to TheMealDB go through this class.
class MealApi {
  static const String _baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final Map<String, dynamic> data = await _getJson(
      Uri.parse('$_baseUrl/categories.php'),
    );
    final Object? categoryData = data['categories'];

    if (categoryData is! List) {
      return [];
    }

    return categoryData
        .whereType<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
  }

  // filter.php only includes the meal id, name, and thumbnail.
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    if (category.trim().isEmpty) {
      return [];
    }

    final Uri uri = Uri.parse('$_baseUrl/filter.php').replace(
      queryParameters: {'c': category},
    );
    final Map<String, dynamic> data = await _getJson(uri);
    return _readMeals(data);
  }

  // lookup.php returns the full recipe. Null means the id was not found.
  Future<Meal?> fetchMealDetail(String id) async {
    if (id.trim().isEmpty) {
      return null;
    }

    final Uri uri = Uri.parse('$_baseUrl/lookup.php').replace(
      queryParameters: {'i': id},
    );
    final Map<String, dynamic> data = await _getJson(uri);
    final List<Meal> meals = _readMeals(data);

    if (meals.isEmpty) {
      return null;
    }
    return meals.first;
  }

  // random.php returns one full meal, including its recipe details.
  Future<Meal?> fetchRandomMeal() async {
    final Map<String, dynamic> data = await _getJson(
      Uri.parse('$_baseUrl/random.php'),
    );
    final List<Meal> meals = _readMeals(data);

    if (meals.isEmpty) {
      return null;
    }
    return meals.first;
  }

  // search.php looks for a meal name and may return {"meals": null}.
  Future<List<Meal>> searchMeals(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final Uri uri = Uri.parse('$_baseUrl/search.php').replace(
      queryParameters: {'s': query.trim()},
    );
    final Map<String, dynamic> data = await _getJson(uri);
    return _readMeals(data);
  }

  // Shared parsing means every endpoint treats a null meals value as no results.
  List<Meal> _readMeals(Map<String, dynamic> data) {
    final Object? mealData = data['meals'];
    if (mealData is! List) {
      return [];
    }

    return mealData
        .whereType<Map<String, dynamic>>()
        .map(Meal.fromJson)
        .toList();
  }

  // Make a request, check its status, then decode the top-level JSON object.
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    late final http.Response response;

    try {
      response = await http.get(uri).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw Exception('The request took too long. Please try again.');
    } catch (_) {
      throw Exception('Could not connect. Check your internet and retry.');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'The server returned error ${response.statusCode}. Please retry.',
      );
    }

    try {
      final Object? decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw Exception('The server returned data in an unexpected format.');
    } on FormatException {
      throw Exception('The server returned unreadable data. Please retry.');
    }
  }
}
