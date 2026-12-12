import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

// Shows the meals returned by filter.php for the selected category.
class MealListScreen extends StatefulWidget {
  const MealListScreen({super.key, required this.category});

  final Category category;

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi _mealApi = MealApi();
  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final List<Meal> meals = await _mealApi.fetchMealsByCategory(
        widget.category.strCategory,
      );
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

  // This screen is pushed on top of the tabs, so it needs its own Scaffold.
  // The AppBar shows the category name and a back button.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.strCategory)),
      body: _buildBody(),
    );
  }

  // Choose what to show: loading, error, empty message, or the meal list.
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _ErrorWithRetry(
        message: _errorMessage!,
        onRetry: _loadMeals,
      );
    }

    if (_meals.isEmpty) {
      return const Center(child: Text('No meals found in this category.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _meals.length,
      itemBuilder: (BuildContext context, int index) {
        final Meal meal = _meals[index];
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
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
