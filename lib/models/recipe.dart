class RecipeIngredient {
  final String name;
  final String amount;
  final bool isAvailableInInventory;

  RecipeIngredient({
    required this.name,
    required this.amount,
    this.isAvailableInInventory = true,
  });
}

class Recipe {
  final String id;
  final String title;
  final String description;
  final int cookTimeMinutes;
  final String difficulty; // Mudah, Sedang, Sulit
  final int matchPercentage; // Persentase kecocokan bahan dari inventaris
  final int calories;
  final int servings;
  final String imageUrl;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final List<String> tags;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.cookTimeMinutes,
    required this.difficulty,
    required this.matchPercentage,
    required this.calories,
    required this.servings,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
    required this.tags,
  });

  List<RecipeIngredient> get missingIngredients =>
      ingredients.where((ing) => !ing.isAvailableInInventory).toList();

  List<RecipeIngredient> get availableIngredients =>
      ingredients.where((ing) => ing.isAvailableInInventory).toList();

  Recipe scaledForServings(int targetServings) {
    if (servings == 0 || targetServings == servings) return this;
    final ratio = targetServings / servings;

    final scaledIngredients = ingredients.map((ing) {
      final regExp = RegExp(r'(\d+(?:\.\d+)?)');
      final match = regExp.firstMatch(ing.amount);
      if (match != null) {
        final originalVal = double.tryParse(match.group(1)!) ?? 1.0;
        final newVal = (originalVal * ratio);
        final formattedVal = (newVal % 1 == 0) ? newVal.toInt().toString() : newVal.toStringAsFixed(1);
        final newAmount = ing.amount.replaceFirst(match.group(1)!, formattedVal);
        return RecipeIngredient(
          name: ing.name,
          amount: newAmount,
          isAvailableInInventory: ing.isAvailableInInventory,
        );
      }
      return ing;
    }).toList();

    return Recipe(
      id: id,
      title: title,
      description: description,
      cookTimeMinutes: cookTimeMinutes,
      difficulty: difficulty,
      matchPercentage: matchPercentage,
      calories: (calories * ratio).round(),
      servings: targetServings,
      imageUrl: imageUrl,
      ingredients: scaledIngredients,
      steps: steps,
      tags: tags,
    );
  }
}
