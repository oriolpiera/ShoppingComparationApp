import '../../../../core/localization/app_message.dart';
import '../entities/dish.dart';

List<AppMessage> validateDish(Dish dish) {
  final errors = <AppMessage>[];

  if (dish.name.trim().isEmpty) {
    errors.add(const AppMessage(AppMessageCode.dishNameRequired));
  }

  if (dish.baseServings <= 0) {
    errors.add(const AppMessage(AppMessageCode.dishBaseServingsPositive));
  }

  if (dish.ingredients.isEmpty) {
    errors.add(const AppMessage(AppMessageCode.dishAtLeastOneIngredient));
  }

  if (dish.ingredients.any((ingredient) => ingredient.productFamilyId <= 0)) {
    errors.add(
      const AppMessage(AppMessageCode.dishSelectFamilyForEveryIngredient),
    );
  }

  if (dish.ingredients.any(
    (ingredient) => !ingredient.quantity.isFinite || ingredient.quantity <= 0,
  )) {
    errors.add(
      const AppMessage(AppMessageCode.dishIngredientQuantityPositive),
    );
  }

  return errors;
}

List<AppMessage> validateDishIngredientShoppingUnits(
  Dish dish, {
  required Map<int, String?> shoppingUnitByFamilyId,
}) {
  for (final ingredient in dish.ingredients) {
    if (ingredient.productFamilyId <= 0) continue;
    final unit = shoppingUnitByFamilyId[ingredient.productFamilyId];
    if (unit == null || unit.trim().isEmpty) {
      return const [
        AppMessage(AppMessageCode.dishSelectFamilyWithShoppingUnit),
      ];
    }
  }
  return const [];
}

bool isValidDish(Dish dish) => validateDish(dish).isEmpty;
