import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:taste_bud/main.dart';
import 'package:taste_bud/models/meal.dart';
import 'package:taste_bud/services/favorites_storage.dart';

void main() {
  // Use empty in-memory storage for every test.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('App shows three tabs and the About dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TasteBudApp());
    await tester.pump();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pump();
    expect(find.text('Student ID: 2024791050'), findsOneWidget);
  });

  test('Meal.fromJson keeps only non-empty ingredients', () {
    final Meal meal = Meal.fromJson({
      'idMeal': '1',
      'strMeal': 'Test meal',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': '',
      'strMeasure2': '',
      'strIngredient3': null,
    });

    expect(meal.ingredients, ['3/4 cup soy sauce']);
  });

  test('Favorites can be added and removed', () async {
    final FavoritesStorage storage = FavoritesStorage();
    final Meal meal = Meal.fromJson({'idMeal': '1', 'strMeal': 'Test meal'});

    await storage.addFavorite(meal);
    expect(await storage.isFavorite('1'), isTrue);

    await storage.removeFavorite('1');
    expect(await storage.getFavorites(), isEmpty);
  });
}
