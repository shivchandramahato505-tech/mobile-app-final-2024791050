import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

// Lets the user search TheMealDB by meal name.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _mealApi = MealApi();
  final TextEditingController _searchController = TextEditingController();
  List<Meal> _meals = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _errorMessage;
  String _lastQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchMeals() async {
    final String query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _meals = [];
        _hasSearched = false;
        _errorMessage = 'Enter a meal name to search.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _lastQuery = query;
      _errorMessage = null;
    });

    try {
      final List<Meal> meals = await _mealApi.searchMeals(query);
      if (!mounted) return;
      setState(() {
        _meals = meals;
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
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _lastQuery.isEmpty ? null : _searchMeals,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasSearched && _meals.isEmpty) {
      return const Center(child: Text('No meals found'));
    }

    if (!_hasSearched) {
      return const Center(child: Text('Search for a meal by name.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: _meals.length,
      itemBuilder: (BuildContext context, int index) {
        final Meal meal = _meals[index];
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (String value) => _searchMeals(),
            decoration: InputDecoration(
              labelText: 'Search meals',
              hintText: 'For example, chicken',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: 'Search',
                onPressed: _searchMeals,
                icon: const Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }
}
