import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/scaling/meal_plan_scaling.dart';

void main() {
  test('calculates scale factor from household servings and dish base servings',
      () {
    expect(
      calculateMealPlanScaleFactor(
        householdServings: 8,
        dishBaseServings: 2,
      ),
      4,
    );
    expect(
      calculateMealPlanScaleFactor(
        householdServings: 3,
        dishBaseServings: 4,
      ),
      0.75,
    );
  });

  test('rejects non-positive scaling inputs', () {
    expect(
      () => calculateMealPlanScaleFactor(
        householdServings: 0,
        dishBaseServings: 2,
      ),
      throwsArgumentError,
    );
    expect(
      () => calculateMealPlanScaleFactor(
        householdServings: 2,
        dishBaseServings: 0,
      ),
      throwsArgumentError,
    );
  });

  test('scales every dish ingredient by plan household servings ratio', () {
    const dish = Dish(
      name: 'Pancakes',
      baseServings: 4,
      ingredients: [
        DishIngredient(productFamilyId: 1, quantity: 2),
        DishIngredient(productFamilyId: 2, quantity: 0.5),
      ],
    );

    final requirements = scaleDishIngredientsForMealPlan(
      dish: dish,
      householdServings: 6,
    );

    expect(requirements, hasLength(2));
    expect(requirements[0].productFamilyId, 1);
    expect(requirements[0].quantity, closeTo(3, 0.0001));
    expect(requirements[1].productFamilyId, 2);
    expect(requirements[1].quantity, closeTo(0.75, 0.0001));
  });
}
