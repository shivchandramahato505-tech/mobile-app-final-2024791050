// One recipe returned by TheMealDB or saved in the favorites list.
class Meal {
  const Meal({
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
    required this.strCategory,
    required this.strArea,
    required this.strInstructions,
    required this.strYoutube,
    required this.ingredients,
  });

  final String idMeal;
  final String strMeal;
  final String strMealThumb;
  final String strCategory;
  final String strArea;
  final String strInstructions;
  final String strYoutube;

  // Each item combines a measure and ingredient, for example "3/4 cup soy sauce".
  final List<String> ingredients;

  // Parse API data or a saved favorite. Missing API fields become empty strings.
  factory Meal.fromJson(Map<String, dynamic> json) {
    final List<String> parsedIngredients = [];
    final Object? savedIngredients = json['ingredients'];

    // Saved meals already have an ingredients list, so reuse it when present.
    if (savedIngredients is List) {
      for (final Object? item in savedIngredients) {
        final String ingredient = item?.toString().trim() ?? '';
        if (ingredient.isNotEmpty) {
          parsedIngredients.add(ingredient);
        }
      }
    } else {
      // TheMealDB numbers its ingredient and measure fields from 1 to 20.
      for (int i = 1; i <= 20; i++) {
        final String ingredient = _readString(json['strIngredient$i']);
        final String measure = _readString(json['strMeasure$i']);

        // Ignore empty ingredient slots, even if a measure happens to exist.
        if (ingredient.isNotEmpty) {
          parsedIngredients.add(
            measure.isEmpty ? ingredient : '$measure $ingredient',
          );
        }
      }
    }

    return Meal(
      idMeal: _readString(json['idMeal']),
      strMeal: _readString(json['strMeal']),
      strMealThumb: _readString(json['strMealThumb']),
      strCategory: _readString(json['strCategory']),
      strArea: _readString(json['strArea']),
      strInstructions: _readString(json['strInstructions']),
      strYoutube: _readString(json['strYoutube']),
      ingredients: parsedIngredients,
    );
  }

  // Convert this Meal back to JSON so shared_preferences can store it.
  Map<String, dynamic> toJson() {
    return {
      'idMeal': idMeal,
      'strMeal': strMeal,
      'strMealThumb': strMealThumb,
      'strCategory': strCategory,
      'strArea': strArea,
      'strInstructions': strInstructions,
      'strYoutube': strYoutube,
      'ingredients': ingredients,
    };
  }
}

// Turn a JSON value into trimmed text without failing on null or other types.
String _readString(Object? value) {
  return value?.toString().trim() ?? '';
}
