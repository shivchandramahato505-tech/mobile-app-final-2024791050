import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_with_retry.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

// Loads categories and displays them as a four-column grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _mealApi = MealApi();
  List<Category> _categories = [];
  bool _isLoading = true;
  bool _isLoadingRandomMeal = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    // The first build already shows loading. This also shows it again on Retry.
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final List<Category> categories = await _mealApi.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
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

  Future<void> _openRandomMeal() async {
    if (_isLoadingRandomMeal) return;

    setState(() => _isLoadingRandomMeal = true);
    try {
      final Meal? meal = await _mealApi.fetchRandomMeal();
      if (!mounted) return;
      if (meal == null) {
        throw Exception('No random meal was returned. Please try again.');
      }

      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (BuildContext context) => MealDetailScreen(meal: meal),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_readableError(error)),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _openRandomMeal,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingRandomMeal = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ErrorWithRetry(
        message: _errorMessage!,
        onRetry: _loadCategories,
      );
    }

    if (_categories.isEmpty) {
      return const Center(child: Text('No categories found.'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isLoadingRandomMeal ? null : _openRandomMeal,
              icon: _isLoadingRandomMeal
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.shuffle),
              label: Text(
                _isLoadingRandomMeal ? 'Finding a meal...' : 'Random meal',
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadCategories,
            child: GridView.builder(
              // Allows pulling down even when the list is short.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              itemCount: _categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                // Narrow tiles: room for a square image plus the name below.
                childAspectRatio: 0.72,
              ),
              itemBuilder: (BuildContext context, int index) {
                final Category category = _categories[index];
                return _CategoryCard(
                  category: category,
                  onTap: () {
                    Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) =>
                            MealListScreen(category: category),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// A category tile is separate from MealCard because it uses a grid image.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String imageUrl = category.strCategoryThumb;
    final Widget image = imageUrl.trim().isEmpty
        ? _imagePlaceholder(context)
        : Image.network(
            imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: (
              BuildContext context,
              Object error,
              StackTrace? stack,
            ) {
              return _imagePlaceholder(context);
            },
          );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: image),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                category.strCategory.isEmpty
                    ? 'Unnamed category'
                    : category.strCategory,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      color: colorScheme.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, size: 28, color: colorScheme.primary),
    );
  }
}
