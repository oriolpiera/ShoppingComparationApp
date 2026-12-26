import '../../../dishes/domain/entities/dish.dart';

class ScaledIngredientRequirement {
  const ScaledIngredientRequirement({
    required this.productFamilyId,
    required this.quantity,
  });

  final int productFamilyId;
  final double quantity;
}

double calculateMealPlanScaleFactor({
  required int householdServings,
  required int dishBaseServings,
}) {
  if (householdServings <= 0) {
    throw ArgumentError.value(
      householdServings,
      'householdServings',
      'Household servings must be greater than zero.',
    );
  }
  if (dishBaseServings <= 0) {
    throw ArgumentError.value(
      dishBaseServings,
      'dishBaseServings',
      'Dish base servings must be greater than zero.',
    );
  }
  return householdServings / dishBaseServings;
}

List<ScaledIngredientRequirement> scaleDishIngredientsForMealPlan({
  required Dish dish,
  required int householdServings,
}) {
  final scaleFactor = calculateMealPlanScaleFactor(
    householdServings: householdServings,
    dishBaseServings: dish.baseServings,
  );

  return dish.ingredients
      .map(
        (ingredient) => ScaledIngredientRequirement(
          productFamilyId: ingredient.productFamilyId,
          quantity: ingredient.quantity * scaleFactor,
        ),
      )
      .toList();
}
