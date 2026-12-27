import 'dish_ingredient.dart';

class Dish {
  const Dish({
    this.id,
    required this.name,
    required this.baseServings,
    this.isActive = true,
    this.ingredients = const [],
  });

  final int? id;
  final String name;
  final int baseServings;
  final bool isActive;
  final List<DishIngredient> ingredients;
}
