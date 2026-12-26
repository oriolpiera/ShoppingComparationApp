import '../entities/dish.dart';

List<String> validateDish(Dish dish) {
  final errors = <String>[];

  if (dish.name.trim().isEmpty) {
    errors.add('Dish name is required.');
  }

  if (dish.baseServings <= 0) {
    errors.add('Base servings must be a positive whole number.');
  }

  if (dish.ingredients.isEmpty) {
    errors.add('Add at least one ingredient.');
  }

  if (dish.ingredients.any((ingredient) => ingredient.productFamilyId <= 0)) {
    errors.add('Select a product family for every ingredient.');
  }

  if (dish.ingredients.any(
    (ingredient) => !ingredient.quantity.isFinite || ingredient.quantity <= 0,
  )) {
    errors.add('Ingredient quantity must be greater than zero.');
  }

  return errors;
}

bool isValidDish(Dish dish) => validateDish(dish).isEmpty;
