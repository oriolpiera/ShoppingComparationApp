import 'package:flutter_test/flutter_test.dart';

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

    expect(errors, contains('Dish name is required.'));
    expect(errors, contains('Base servings must be a positive whole number.'));
    expect(isValidDish(dish), isFalse);
  });

  test('rejects missing ingredients', () {
    const dish = Dish(
      name: 'Soup',
      baseServings: 4,
    );

    expect(validateDish(dish), contains('Add at least one ingredient.'));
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

    expect(errors, contains('Select a product family for every ingredient.'));
    expect(errors, contains('Ingredient quantity must be greater than zero.'));
  });

  test('rejects negative quantities', () {
    const dish = Dish(
      name: 'Toast',
      baseServings: 1,
      ingredients: [
        DishIngredient(productFamilyId: 1, quantity: -2),
      ],
    );

    expect(
        validateDish(dish), ['Ingredient quantity must be greater than zero.']);
  });

  test('requires a confirmed Shopping Unit for ingredient families', () {
    const dish = Dish(
      name: 'Cake',
      baseServings: 1,
      ingredients: [
        DishIngredient(productFamilyId: 1, quantity: 1),
      ],
    );
    const unitError =
        'Select a product family with a Shopping Unit for every ingredient.';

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
