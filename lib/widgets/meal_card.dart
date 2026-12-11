import 'package:flutter/material.dart';

import '../models/meal.dart';

// A reusable list card for search results, category results, and favorites.
class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
  });

  final Meal meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Widget thumbnail = meal.strMealThumb.trim().isEmpty
        ? _imagePlaceholder(context)
        : Image.network(
            meal.strMealThumb,
            width: 76,
            height: 76,
            fit: BoxFit.cover,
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
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(width: 76, height: 76, child: thumbnail),
          ),
          title: Text(
            meal.strMeal.isEmpty ? 'Untitled meal' : meal.strMeal,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }

  Widget _imagePlaceholder(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      color: colorScheme.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, color: colorScheme.primary),
    );
  }
}
