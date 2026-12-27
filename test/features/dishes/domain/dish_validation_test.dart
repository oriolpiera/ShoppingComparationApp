import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';

import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/dishes/domain/validation/dish_validation.dart';

void main() {
  test('accepts a valid dish with positive ingredients', () {
    const dish = Dish(
      name: 'Pasta',
      baseServings: 2,
      ingredients: [
        DishIngredient(productFamilyId: 1, quantity: 200),
        DishIngredient(productFamilyId: 2, quantity: 1.5),
      ],
    );

    expect(validateDish(dish), isEmpty);
    expect(isValidDish(dish), isTrue);
  });

  test('rejects empty name and non-positive base servings', () {
    const dish = Dish(
      name: '   ',
      baseServings: 0,
      ingredients: [
        DishIngredient(productFamilyId: 1, quantity: 1),
      ],
    );

    final errors = validateDish(dish);

    final codes = errors.map((error) => error.code);
    expect(codes, contains(AppMessageCode.dishNameRequired));
    expect(codes, contains(AppMessageCode.dishBaseServingsPositive));
    expect(isValidDish(dish), isFalse);
  });

  test('rejects missing ingredients', () {
    const dish = Dish(
      name: 'Soup',
      baseServings: 4,
    );

    expect(
      validateDish(dish).map((error) => error.code),
      contains(AppMessageCode.dishAtLeastOneIngredient),
    );
  });

  test('rejects missing product family and invalid quantities', () {
    const dish = Dish(
      name: 'Salad',
      baseServings: 1,
      ingredients: [
        DishIngredient(productFamilyId: 0, quantity: 0),
        DishIngredient(productFamilyId: 2, quantity: double.nan),
      ],
    );

    final errors = validateDish(dish);

    final codes = errors.map((error) => error.code);
    expect(codes, contains(AppMessageCode.dishSelectFamilyForEveryIngredient));
    expect(codes, contains(AppMessageCode.dishIngredientQuantityPositive));
  });

  test('rejects negative quantities', () {
    const dish = Dish(
      name: 'Toast',
      baseServings: 1,
      ingredients: [
        DishIngredient(productFamilyId: 1, quantity: -2),
      ],
    );

    expect(validateDish(dish).map((error) => error.code), [
      AppMessageCode.dishIngredientQuantityPositive,
    ]);
  });

  test('requires a confirmed Shopping Unit for ingredient families', () {
    const dish = Dish(
      name: 'Cake',
      baseServings: 1,
      ingredients: [
        DishIngredient(productFamilyId: 1, quantity: 1),
      ],
    );
    const unitError = AppMessage(
      AppMessageCode.dishSelectFamilyWithShoppingUnit,
    );

    expect(
      validateDishIngredientShoppingUnits(
        dish,
        shoppingUnitByFamilyId: const {1: 'kilogram'},
      ),
      isEmpty,
    );
    expect(
      validateDishIngredientShoppingUnits(
        dish,
        shoppingUnitByFamilyId: const {1: null},
      ),
      [unitError],
    );
    expect(
      validateDishIngredientShoppingUnits(
        dish,
        shoppingUnitByFamilyId: const {1: '   '},
      ),
      [unitError],
    );
    expect(
      validateDishIngredientShoppingUnits(
        dish,
        shoppingUnitByFamilyId: const {},
      ),
      [unitError],
    );
  });
}
