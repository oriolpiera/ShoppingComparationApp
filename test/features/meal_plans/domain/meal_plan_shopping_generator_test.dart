import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';

import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/planned_meal.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/shopping_generation/meal_plan_shopping_generator.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/shopping_list_entry.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/shopping_list_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/shopping_list_optimizer.dart';

void main() {
  group('buildMealPlanShoppingPreview', () {
    test('aggregates scaled ingredients per family across planned meals', () {
      final plan = MealPlan(
        id: 1,
        durationDays: 7,
        householdServings: 4,
        plannedMeals: const [
          PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 1),
          PlannedMeal(dayIndex: 1, mealSlotId: 10, dishId: 1),
          PlannedMeal(dayIndex: 2, mealSlotId: 10, dishId: 2),
        ],
      );
      const dishes = [
        Dish(
          id: 1,
          name: 'Pasta',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 0.5),
            DishIngredient(productFamilyId: 2, quantity: 1),
          ],
        ),
        Dish(
          id: 2,
          name: 'Soup',
          baseServings: 4,
          ingredients: [DishIngredient(productFamilyId: 1, quantity: 1)],
        ),
      ];
      const families = [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
        ProductFamily(id: 2, name: 'Tomato', shoppingUnit: 'kilogram'),
      ];

      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: dishes,
        families: families,
      );

      expect(preview.warnings, isEmpty);
      expect(preview.items, hasLength(2));
      expect(preview.items[0].productFamilyId, 1);
      expect(preview.items[0].productFamilyName, 'Flour');
      expect(preview.items[0].requiredQuantity, closeTo(3, 0.0001));
      expect(preview.items[0].shoppingListQuantity, 3);
      expect(preview.items[1].productFamilyId, 2);
      expect(preview.items[1].productFamilyName, 'Tomato');
      expect(preview.items[1].requiredQuantity, closeTo(4, 0.0001));
      expect(preview.items[1].shoppingListQuantity, 4);
    });

    test('rounds fractional requirements up to whole shopping units', () {
      final plan = MealPlan(
        id: 1,
        durationDays: 7,
        householdServings: 2,
        plannedMeals: const [
          PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 1),
          PlannedMeal(dayIndex: 1, mealSlotId: 10, dishId: 1),
          PlannedMeal(dayIndex: 2, mealSlotId: 10, dishId: 1),
        ],
      );
      const dishes = [
        Dish(
          id: 1,
          name: 'Bread',
          baseServings: 4,
          ingredients: [DishIngredient(productFamilyId: 1, quantity: 0.5)],
        ),
      ];
      const families = [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ];

      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: dishes,
        families: families,
      );

      final item = preview.items.single;
      expect(item.requiredQuantity, closeTo(0.75, 0.0001));
      expect(item.shoppingListQuantity, 1);
    });

    test('does not round whole quantities up because of floating noise', () {
      const item = MealPlanShoppingItem(
        productFamilyId: 1,
        productFamilyName: 'Flour',
        requiredQuantity: 1.0000000000000002,
        shoppingUnit: 'kilogram',
      );

      expect(item.shoppingListQuantity, 1);
    });

    test('warns about missing dishes and skips them', () {
      final plan = MealPlan(
        id: 1,
        durationDays: 7,
        householdServings: 2,
        plannedMeals: const [
          PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 99),
          PlannedMeal(dayIndex: 1, mealSlotId: 10, dishId: 99),
          PlannedMeal(dayIndex: 2, mealSlotId: 10, dishId: 1),
        ],
      );
      const dishes = [
        Dish(
          id: 1,
          name: 'Bread',
          baseServings: 2,
          ingredients: [DishIngredient(productFamilyId: 1, quantity: 1)],
        ),
      ];
      const families = [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ];

      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: dishes,
        families: families,
      );

      expect(preview.items, hasLength(1));
      expect(preview.items.single.requiredQuantity, closeTo(1, 0.0001));
      expect(
        preview.warnings,
        contains(
          const AppMessage(
            AppMessageCode.shoppingPreviewMissingDish,
            {'dishId': 99, 'count': 2},
          ),
        ),
      );
    });

    test('warns about inactive and missing families and skips their needs', () {
      final plan = MealPlan(
        id: 1,
        durationDays: 7,
        householdServings: 2,
        plannedMeals: const [
          PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 1),
        ],
      );
      const dishes = [
        Dish(
          id: 1,
          name: 'Bread',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 1),
            DishIngredient(productFamilyId: 2, quantity: 1),
            DishIngredient(productFamilyId: 3, quantity: 1),
          ],
        ),
      ];
      const families = [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
        ProductFamily(
          id: 2,
          name: 'Old Sugar',
          isActive: false,
          shoppingUnit: 'kilogram',
        ),
      ];

      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: dishes,
        families: families,
      );

      expect(preview.items, hasLength(1));
      expect(preview.items.single.productFamilyId, 1);
      expect(
        preview.warnings,
        contains(
          const AppMessage(
            AppMessageCode.shoppingPreviewInactiveFamily,
            {'name': 'Old Sugar'},
          ),
        ),
      );
      expect(
        preview.warnings,
        contains(
          const AppMessage(
            AppMessageCode.shoppingPreviewMissingFamily,
            {'familyId': 3, 'dishName': 'Bread'},
          ),
        ),
      );
    });

    test('warns about inactive dishes and skips their needs', () {
      final plan = MealPlan(
        id: 1,
        durationDays: 7,
        householdServings: 2,
        plannedMeals: const [
          PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 1),
          PlannedMeal(dayIndex: 1, mealSlotId: 10, dishId: 2),
        ],
      );
      const dishes = [
        Dish(
          id: 1,
          name: 'Bread',
          baseServings: 2,
          ingredients: [DishIngredient(productFamilyId: 1, quantity: 1)],
        ),
        Dish(
          id: 2,
          name: 'Old soup',
          baseServings: 2,
          isActive: false,
          ingredients: [DishIngredient(productFamilyId: 2, quantity: 1)],
        ),
      ];
      const families = [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
        ProductFamily(id: 2, name: 'Milk', shoppingUnit: 'liter'),
      ];

      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: dishes,
        families: families,
      );

      expect(preview.items, hasLength(1));
      expect(preview.items.single.productFamilyId, 1);
      expect(
        preview.warnings,
        contains(
          const AppMessage(
            AppMessageCode.shoppingPreviewInactiveDish,
            {'name': 'Old soup'},
          ),
        ),
      );
    });

    test('warns when household servings are invalid', () {
      const plan = MealPlan(id: 1, durationDays: 7, householdServings: 0);

      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: const [],
        families: const [],
      );

      expect(preview.items, isEmpty);
      expect(
        preview.warnings,
        contains(
          const AppMessage(
            AppMessageCode.shoppingPreviewHouseholdServingsPositive,
          ),
        ),
      );
    });

    test('returns an empty preview when there are no planned meals', () {
      const plan = MealPlan(id: 1, durationDays: 7, householdServings: 4);

      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: const [],
        families: const [],
      );

      expect(preview.hasItems, isFalse);
      expect(preview.warnings, isEmpty);
    });
  });

  group('appendMealPlanShoppingNeeds', () {
    test('appends and increments existing same-family entries only', () async {
      final repository = _FakeShoppingListRepository(
        initialEntries: const [
          ShoppingListEntry(id: 1, productFamilyId: 1, quantity: 2),
          ShoppingListEntry(id: 3, productFamilyId: 3, quantity: 5),
        ],
      );
      const preview = MealPlanShoppingPreview(
        items: [
          MealPlanShoppingItem(
            productFamilyId: 1,
            productFamilyName: 'Flour',
            requiredQuantity: 3,
            shoppingUnit: 'kilogram',
          ),
          MealPlanShoppingItem(
            productFamilyId: 2,
            productFamilyName: 'Milk',
            requiredQuantity: 1,
            shoppingUnit: 'liter',
          ),
        ],
        warnings: [],
      );

      await appendMealPlanShoppingNeeds(
        preview: preview,
        shoppingListRepository: repository,
      );

      expect(repository.entries, hasLength(3));
      expect(repository.quantityForFamily(1), 5);
      expect(repository.quantityForFamily(2), 1);
      expect(repository.quantityForFamily(3), 5);
    });

    test('repeated generation adds the preview quantities again', () async {
      final repository = _FakeShoppingListRepository();
      const preview = MealPlanShoppingPreview(
        items: [
          MealPlanShoppingItem(
            productFamilyId: 1,
            productFamilyName: 'Flour',
            requiredQuantity: 2.5,
            shoppingUnit: 'kilogram',
          ),
        ],
        warnings: [],
      );

      await appendMealPlanShoppingNeeds(
        preview: preview,
        shoppingListRepository: repository,
      );
      await appendMealPlanShoppingNeeds(
        preview: preview,
        shoppingListRepository: repository,
      );

      expect(repository.entries, hasLength(1));
      expect(repository.quantityForFamily(1), 6);
    });

    test('rolls back earlier increments when a later save fails', () async {
      final repository = _FakeShoppingListRepository(
        initialEntries: const [
          ShoppingListEntry(id: 1, productFamilyId: 1, quantity: 2),
        ],
        failOnFamilyId: 2,
      );
      const preview = MealPlanShoppingPreview(
        items: [
          MealPlanShoppingItem(
            productFamilyId: 1,
            productFamilyName: 'Flour',
            requiredQuantity: 1,
            shoppingUnit: 'kilogram',
          ),
          MealPlanShoppingItem(
            productFamilyId: 2,
            productFamilyName: 'Milk',
            requiredQuantity: 1,
            shoppingUnit: 'liter',
          ),
        ],
        warnings: [],
      );

      await expectLater(
        appendMealPlanShoppingNeeds(
          preview: preview,
          shoppingListRepository: repository,
        ),
        throwsStateError,
      );

      expect(repository.entries, hasLength(1));
      expect(repository.quantityForFamily(1), 2);
    });
  });
}

class _FakeShoppingListRepository implements ShoppingListRepository {
  _FakeShoppingListRepository({
    List<ShoppingListEntry> initialEntries = const [],
    this.failOnFamilyId,
  }) : entries = List<ShoppingListEntry>.of(initialEntries);

  final List<ShoppingListEntry> entries;
  final int? failOnFamilyId;
  int _nextId = 100;

  int quantityForFamily(int familyId) {
    return entries
        .firstWhere((entry) => entry.productFamilyId == familyId)
        .quantity;
  }

  @override
  Future<int> addOrIncrementShoppingNeedEntry({
    required int productFamilyId,
    int quantity = 1,
  }) async {
    if (failOnFamilyId == productFamilyId) {
      throw StateError('disk full');
    }
    final index = entries.indexWhere(
      (entry) => entry.productFamilyId == productFamilyId,
    );
    if (index >= 0) {
      final existing = entries[index];
      entries[index] = ShoppingListEntry(
        id: existing.id,
        productFamilyId: existing.productFamilyId,
        quantity: existing.quantity + quantity,
      );
      return existing.id!;
    }
    final id = _nextId++;
    entries.add(
      ShoppingListEntry(
        id: id,
        productFamilyId: productFamilyId,
        quantity: quantity,
      ),
    );
    return id;
  }

  @override
  Future<void> addOrIncrementShoppingNeedEntries({
    required List<ShoppingNeedIncrement> increments,
  }) async {
    final snapshot = List<ShoppingListEntry>.of(entries);
    try {
      for (final increment in increments) {
        await addOrIncrementShoppingNeedEntry(
          productFamilyId: increment.productFamilyId,
          quantity: increment.quantity,
        );
      }
    } catch (_) {
      entries
        ..clear()
        ..addAll(snapshot);
      rethrow;
    }
  }

  @override
  Future<List<ShoppingListEntry>> getShoppingNeedEntries() async =>
      List<ShoppingListEntry>.of(entries);

  @override
  Future<int> saveShoppingNeedEntry(ShoppingListEntry entry) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteShoppingNeedEntries(List<int> entryIds) async =>
      throw UnimplementedError();

  @override
  Future<ShoppingOptimizationResult> getOptimizedShoppingNeedEntries() async =>
      throw UnimplementedError();
}
