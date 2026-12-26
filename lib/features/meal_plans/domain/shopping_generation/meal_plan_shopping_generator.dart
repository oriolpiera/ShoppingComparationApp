import '../../../dishes/domain/entities/dish.dart';
import '../../../persistence/domain/entities/product_family.dart';
import '../../../persistence/domain/entities/shopping_list_entry.dart';
import '../../../persistence/domain/repositories/shopping_list_repository.dart';
import '../entities/meal_plan.dart';
import '../scaling/meal_plan_scaling.dart';

const _quantityEpsilon = 1e-9;

class MealPlanShoppingItem {
  const MealPlanShoppingItem({
    required this.productFamilyId,
    required this.productFamilyName,
    required this.requiredQuantity,
    required this.shoppingUnit,
  });

  final int productFamilyId;
  final String productFamilyName;
  final double requiredQuantity;
  final String? shoppingUnit;

  /// Whole shopping units to add, rounding a fractional requirement up so the
  /// generated shopping need still covers the scaled ingredient quantity.
  int get shoppingListQuantity {
    if (!requiredQuantity.isFinite || requiredQuantity <= 0) return 0;
    final whole = (requiredQuantity - _quantityEpsilon).ceil();
    return whole < 1 ? 1 : whole;
  }
}

class MealPlanShoppingPreview {
  const MealPlanShoppingPreview({required this.items, required this.warnings});

  final List<MealPlanShoppingItem> items;
  final List<String> warnings;

  bool get hasItems => items.isNotEmpty;
}

MealPlanShoppingPreview buildMealPlanShoppingPreview({
  required MealPlan plan,
  required List<Dish> dishes,
  required List<ProductFamily> families,
}) {
  if (plan.householdServings <= 0) {
    return const MealPlanShoppingPreview(
      items: [],
      warnings: ['Meal plan household servings must be greater than zero.'],
    );
  }

  final dishesById = {
    for (final dish in dishes)
      if (dish.id != null) dish.id!: dish,
  };
  final familiesById = {
    for (final family in families)
      if (family.id != null) family.id!: family,
  };
  final warnings = <String>{};
  final missingDishMealCounts = <int, int>{};
  final invalidDishNames = <String>{};
  final totalsByFamilyId = <int, double>{};

  for (final plannedMeal in plan.plannedMeals) {
    final dish = dishesById[plannedMeal.dishId];
    if (dish == null) {
      missingDishMealCounts[plannedMeal.dishId] =
          (missingDishMealCounts[plannedMeal.dishId] ?? 0) + 1;
      continue;
    }
    if (dish.baseServings <= 0) {
      invalidDishNames.add(dish.name);
      continue;
    }

    final List<ScaledIngredientRequirement> requirements;
    try {
      requirements = scaleDishIngredientsForMealPlan(
        dish: dish,
        householdServings: plan.householdServings,
      );
    } on ArgumentError {
      invalidDishNames.add(dish.name);
      continue;
    }

    for (final requirement in requirements) {
      if (!requirement.quantity.isFinite || requirement.quantity <= 0) {
        continue;
      }
      final family = familiesById[requirement.productFamilyId];
      if (family == null) {
        warnings.add(
          'Skipped missing product family #${requirement.productFamilyId} '
          'used by ${dish.name}.',
        );
        continue;
      }
      if (!family.isActive) {
        warnings.add('Skipped inactive product family "${family.name}".');
        continue;
      }
      totalsByFamilyId[requirement.productFamilyId] =
          (totalsByFamilyId[requirement.productFamilyId] ?? 0) +
              requirement.quantity;
    }
  }

  final sortedMissingDishIds = missingDishMealCounts.keys.toList()..sort();
  for (final dishId in sortedMissingDishIds) {
    final mealCount = missingDishMealCounts[dishId]!;
    final mealLabel = mealCount == 1 ? 'planned meal' : 'planned meals';
    warnings.add('Skipped missing dish #$dishId for $mealCount $mealLabel.');
  }
  final sortedInvalidDishNames = invalidDishNames.toList()..sort();
  for (final dishName in sortedInvalidDishNames) {
    warnings.add('Skipped dish "$dishName" with invalid base servings.');
  }

  final items = totalsByFamilyId.entries
      .map(
        (entry) => MealPlanShoppingItem(
          productFamilyId: entry.key,
          productFamilyName: familiesById[entry.key]!.name,
          requiredQuantity: entry.value,
          shoppingUnit: familiesById[entry.key]!.shoppingUnit,
        ),
      )
      .where((item) => item.requiredQuantity > 0)
      .toList()
    ..sort((a, b) {
      final byName = a.productFamilyName.compareTo(b.productFamilyName);
      if (byName != 0) return byName;
      return a.productFamilyId.compareTo(b.productFamilyId);
    });

  return MealPlanShoppingPreview(items: items, warnings: warnings.toList());
}

/// Appends every generated requirement to the existing shopping list in one
/// atomic batch through the regular add-or-increment path, so existing entries
/// are preserved, same-family needs merge into one line, repeated generation
/// adds again, and a failed save leaves the shopping list unchanged.
Future<void> appendMealPlanShoppingNeeds({
  required MealPlanShoppingPreview preview,
  required ShoppingListRepository shoppingListRepository,
}) async {
  final increments = <ShoppingNeedIncrement>[
    for (final item in preview.items)
      if (item.shoppingListQuantity > 0)
        ShoppingNeedIncrement(
          productFamilyId: item.productFamilyId,
          quantity: item.shoppingListQuantity,
        ),
  ];
  if (increments.isEmpty) return;
  await shoppingListRepository.addOrIncrementShoppingNeedEntries(
    increments: increments,
  );
}
