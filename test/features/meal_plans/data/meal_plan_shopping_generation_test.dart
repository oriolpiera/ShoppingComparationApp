import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_slot.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/shopping_generation/meal_plan_shopping_generator.dart';
import 'package:shopping_comparation_app/features/persistence/data/repositories/drift_persistence_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';

void main() {
  test('appends generated needs to existing shopping list without clearing',
      () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    final flourId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final milkId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Milk', shoppingUnit: 'liter'),
    );
    final eggsId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Eggs', shoppingUnit: 'piece'),
    );
    final dishId = await repository.dishRepository.saveDish(
      Dish(
        name: 'Pasta',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 1),
          DishIngredient(productFamilyId: milkId, quantity: 0.5),
        ],
      ),
    );
    final planId = await repository.mealPlanRepository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final planWithSlots =
        await repository.mealPlanRepository.getMealPlanById(planId);
    await repository.mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: planWithSlots!.mealSlots[0].id!,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: planWithSlots.mealSlots[1].id!,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.shoppingListRepository.addOrIncrementShoppingNeedEntry(
      productFamilyId: flourId,
      quantity: 2,
    );
    await repository.shoppingListRepository.addOrIncrementShoppingNeedEntry(
      productFamilyId: eggsId,
      quantity: 5,
    );

    final plan = await repository.mealPlanRepository.getMealPlanById(planId);
    final dishes = await repository.dishRepository.getDishes();
    final families = await repository.productFamilyRepository
        .getProductFamilies(onlyActive: false);
    final preview = buildMealPlanShoppingPreview(
      plan: plan!,
      dishes: dishes,
      families: families,
    );

    await appendMealPlanShoppingNeeds(
      preview: preview,
      shoppingListRepository: repository.shoppingListRepository,
    );

    var entries =
        await repository.shoppingListRepository.getShoppingNeedEntries();
    expect(entries, hasLength(3));
    expect(
      entries.singleWhere((e) => e.productFamilyId == flourId).quantity,
      4,
    );
    expect(
      entries.singleWhere((e) => e.productFamilyId == milkId).quantity,
      1,
    );
    expect(
      entries.singleWhere((e) => e.productFamilyId == eggsId).quantity,
      5,
    );

    await appendMealPlanShoppingNeeds(
      preview: preview,
      shoppingListRepository: repository.shoppingListRepository,
    );
    entries = await repository.shoppingListRepository.getShoppingNeedEntries();
    expect(entries, hasLength(3));
    expect(
      entries.singleWhere((e) => e.productFamilyId == flourId).quantity,
      6,
    );
    expect(
      entries.singleWhere((e) => e.productFamilyId == milkId).quantity,
      2,
    );
    expect(
      entries.singleWhere((e) => e.productFamilyId == eggsId).quantity,
      5,
    );
  });

  test('preview skips inactive dishes while keeping active ones', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    final flourId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishId = await repository.dishRepository.saveDish(
      Dish(
        name: 'Pasta',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 1),
        ],
      ),
    );
    final inactiveDishId = await repository.dishRepository.saveDish(
      Dish(
        name: 'Retired dish',
        baseServings: 2,
        isActive: false,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 1),
        ],
      ),
    );
    final planId = await repository.mealPlanRepository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    final planWithSlots =
        await repository.mealPlanRepository.getMealPlanById(planId);
    await repository.mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: planWithSlots!.mealSlots.single.id!,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: planWithSlots.mealSlots.single.id!,
      dayIndex: 1,
      dishId: inactiveDishId,
    );

    final plan = await repository.mealPlanRepository.getMealPlanById(planId);
    final dishes = await repository.dishRepository.getDishes();
    final families = await repository.productFamilyRepository
        .getProductFamilies(onlyActive: false);
    final preview = buildMealPlanShoppingPreview(
      plan: plan!,
      dishes: dishes,
      families: families,
    );

    expect(preview.items, hasLength(1));
    expect(preview.items.single.requiredQuantity, closeTo(1, 0.0001));
    expect(
      preview.warnings,
      contains(
        const AppMessage(
          AppMessageCode.shoppingPreviewInactiveDish,
          {'name': 'Retired dish'},
        ),
      ),
    );
  });

  test('rolls back earlier increments when a later save fails', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    final flourId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final milkId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Milk', shoppingUnit: 'liter'),
    );
    await repository.shoppingListRepository.addOrIncrementShoppingNeedEntry(
      productFamilyId: flourId,
      quantity: 2,
    );
    await db.customStatement('''
      CREATE TRIGGER fail_second_family_insert
      BEFORE INSERT ON shopping_list
      WHEN NEW.product_family_id = $milkId
      BEGIN
        SELECT RAISE(ABORT, 'simulated save failure');
      END;
    ''');
    final failingPreview = MealPlanShoppingPreview(
      items: [
        MealPlanShoppingItem(
          productFamilyId: flourId,
          productFamilyName: 'Flour',
          requiredQuantity: 1,
          shoppingUnit: 'kilogram',
        ),
        MealPlanShoppingItem(
          productFamilyId: milkId,
          productFamilyName: 'Milk',
          requiredQuantity: 1,
          shoppingUnit: 'liter',
        ),
      ],
      warnings: const [],
    );

    await expectLater(
      appendMealPlanShoppingNeeds(
        preview: failingPreview,
        shoppingListRepository: repository.shoppingListRepository,
      ),
      throwsA(anything),
    );

    var entries =
        await repository.shoppingListRepository.getShoppingNeedEntries();
    expect(entries, hasLength(1));
    expect(
      entries.singleWhere((e) => e.productFamilyId == flourId).quantity,
      2,
    );

    await db.customStatement('DROP TRIGGER fail_second_family_insert;');
    await appendMealPlanShoppingNeeds(
      preview: failingPreview,
      shoppingListRepository: repository.shoppingListRepository,
    );
    entries = await repository.shoppingListRepository.getShoppingNeedEntries();
    expect(entries, hasLength(2));
    expect(
      entries.singleWhere((e) => e.productFamilyId == flourId).quantity,
      3,
    );
    expect(
      entries.singleWhere((e) => e.productFamilyId == milkId).quantity,
      1,
    );
  });
}
