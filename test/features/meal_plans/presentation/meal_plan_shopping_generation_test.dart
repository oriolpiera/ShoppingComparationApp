import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/dishes/domain/repositories/dish_repository.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_slot.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/planned_meal.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/repositories/meal_plan_repository.dart';
import 'package:shopping_comparation_app/features/meal_plans/presentation/meal_plan_detail_page.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/shopping_list_entry.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/shopping_list_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/shopping_list_optimizer.dart';

void main() {
  testWidgets(
    'previews scaled quantities, appends on confirmation, and repeats',
    (tester) async {
      final mealPlanRepository = _FakeMealPlanRepository(
        plans: [_planWithMeals()],
      );
      final dishRepository = _FakeDishRepository(
        dishes: const [
          Dish(
            id: 1,
            name: 'Pasta',
            baseServings: 2,
            ingredients: [
              DishIngredient(productFamilyId: 1, quantity: 1),
              DishIngredient(productFamilyId: 2, quantity: 0.5),
            ],
          ),
        ],
      );
      final productFamilyRepository = _FakeProductFamilyRepository(
        families: const [
          ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
          ProductFamily(id: 2, name: 'Milk', shoppingUnit: 'liter'),
          ProductFamily(id: 4, name: 'Eggs', shoppingUnit: 'piece'),
        ],
      );
      final shoppingListRepository = _FakeShoppingListRepository(
        initialEntries: const [
          ShoppingListEntry(id: 1, productFamilyId: 1, quantity: 2),
          ShoppingListEntry(id: 3, productFamilyId: 4, quantity: 5),
        ],
      );

      await tester.pumpWidget(
        _buildDetailPage(
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: productFamilyRepository,
          shoppingListRepository: shoppingListRepository,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Generate shopping list'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'These quantities will be added to your existing shopping list:',
        ),
        findsOneWidget,
      );
      expect(find.text('Flour'), findsOneWidget);
      expect(find.text('2 kg'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('1 L'), findsOneWidget);
      expect(shoppingListRepository.addCalls, isEmpty);
      expect(shoppingListRepository.quantityForFamily(1), 2);

      await tester.tap(
        find.widgetWithText(FilledButton, 'Add to shopping list'),
      );
      await tester.pumpAndSettle();

      expect(shoppingListRepository.entries, hasLength(3));
      expect(shoppingListRepository.quantityForFamily(1), 4);
      expect(shoppingListRepository.quantityForFamily(2), 1);
      expect(shoppingListRepository.quantityForFamily(4), 5);
      expect(find.text('Added to shopping list'), findsOneWidget);

      await tester.tap(find.text('Generate shopping list'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Add to shopping list'),
      );
      await tester.pumpAndSettle();

      expect(shoppingListRepository.entries, hasLength(3));
      expect(shoppingListRepository.quantityForFamily(1), 6);
      expect(shoppingListRepository.quantityForFamily(2), 2);
      expect(shoppingListRepository.quantityForFamily(4), 5);
    },
  );

  testWidgets('does not save anything when preview is cancelled', (
    tester,
  ) async {
    final shoppingListRepository = _FakeShoppingListRepository(
      initialEntries: const [
        ShoppingListEntry(id: 1, productFamilyId: 1, quantity: 2),
      ],
    );

    await tester.pumpWidget(
      _buildDetailPage(
        mealPlanRepository: _FakeMealPlanRepository(plans: [_planWithMeals()]),
        dishRepository: _FakeDishRepository(
          dishes: const [
            Dish(
              id: 1,
              name: 'Pasta',
              baseServings: 2,
              ingredients: [DishIngredient(productFamilyId: 1, quantity: 1)],
            ),
          ],
        ),
        productFamilyRepository: _FakeProductFamilyRepository(
          families: const [
            ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
          ],
        ),
        shoppingListRepository: shoppingListRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate shopping list'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(shoppingListRepository.addCalls, isEmpty);
    expect(shoppingListRepository.quantityForFamily(1), 2);
  });

  testWidgets('shows missing and inactive references visibly and skips them', (
    tester,
  ) async {
    final shoppingListRepository = _FakeShoppingListRepository(
      initialEntries: const [
        ShoppingListEntry(id: 1, productFamilyId: 1, quantity: 2),
        ShoppingListEntry(id: 2, productFamilyId: 9, quantity: 3),
      ],
    );
    final plan = MealPlan(
      id: 1,
      startDate: DateTime(2026, 1, 1),
      durationDays: 7,
      householdServings: 2,
      mealSlots: const [
        MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
        MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
      ],
      plannedMeals: const [
        PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 1),
        PlannedMeal(dayIndex: 0, mealSlotId: 11, dishId: 2),
        PlannedMeal(dayIndex: 1, mealSlotId: 10, dishId: 99),
      ],
    );

    await tester.pumpWidget(
      _buildDetailPage(
        mealPlanRepository: _FakeMealPlanRepository(plans: [plan]),
        dishRepository: _FakeDishRepository(
          dishes: const [
            Dish(
              id: 1,
              name: 'Pasta',
              baseServings: 2,
              ingredients: [DishIngredient(productFamilyId: 1, quantity: 1)],
            ),
            Dish(
              id: 2,
              name: 'Old soup',
              baseServings: 2,
              ingredients: [DishIngredient(productFamilyId: 2, quantity: 1)],
            ),
          ],
        ),
        productFamilyRepository: _FakeProductFamilyRepository(
          families: const [
            ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
            ProductFamily(
              id: 2,
              name: 'Old Sugar',
              isActive: false,
              shoppingUnit: 'kilogram',
            ),
          ],
        ),
        shoppingListRepository: shoppingListRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate shopping list'));
    await tester.pumpAndSettle();

    expect(find.text('Flour'), findsOneWidget);
    expect(find.text('Old Sugar'), findsNothing);
    expect(
      find.text('Skipped inactive product family "Old Sugar".'),
      findsOneWidget,
    );
    expect(
      find.text('Skipped missing dish #99 for 1 planned meal.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Add to shopping list'));
    await tester.pumpAndSettle();

    expect(shoppingListRepository.entries, hasLength(2));
    expect(shoppingListRepository.quantityForFamily(1), 3);
    expect(shoppingListRepository.quantityForFamily(9), 3);
  });

  testWidgets('shows inactive dishes visibly and skips them', (tester) async {
    final shoppingListRepository = _FakeShoppingListRepository();
    final plan = MealPlan(
      id: 1,
      startDate: DateTime(2026, 1, 1),
      durationDays: 7,
      householdServings: 2,
      mealSlots: const [MealSlot(id: 10, name: 'Lunch', sortOrder: 0)],
      plannedMeals: const [
        PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 1),
        PlannedMeal(dayIndex: 1, mealSlotId: 10, dishId: 2),
      ],
    );

    await tester.pumpWidget(
      _buildDetailPage(
        mealPlanRepository: _FakeMealPlanRepository(plans: [plan]),
        dishRepository: _FakeDishRepository(
          dishes: const [
            Dish(
              id: 1,
              name: 'Pasta',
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
          ],
        ),
        productFamilyRepository: _FakeProductFamilyRepository(
          families: const [
            ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
            ProductFamily(id: 2, name: 'Milk', shoppingUnit: 'liter'),
          ],
        ),
        shoppingListRepository: shoppingListRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate shopping list'));
    await tester.pumpAndSettle();

    expect(find.text('Flour'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);
    expect(find.text('Skipped inactive dish "Old soup".'), findsOneWidget);
    expect(shoppingListRepository.addCalls, isEmpty);
  });

  testWidgets('disables confirmation when no shopping needs are generated', (
    tester,
  ) async {
    final shoppingListRepository = _FakeShoppingListRepository();

    await tester.pumpWidget(
      _buildDetailPage(
        mealPlanRepository: _FakeMealPlanRepository(plans: [_planWithMeals()]),
        dishRepository: _FakeDishRepository(),
        productFamilyRepository: _FakeProductFamilyRepository(),
        shoppingListRepository: shoppingListRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate shopping list'));
    await tester.pumpAndSettle();

    expect(
      find.text('No shopping needs could be generated from this meal plan.'),
      findsOneWidget,
    );
    final confirmButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Add to shopping list'),
    );
    expect(confirmButton.onPressed, isNull);
    expect(shoppingListRepository.addCalls, isEmpty);
  });

  testWidgets('shows retry feedback when saving generated needs fails', (
    tester,
  ) async {
    final shoppingListRepository = _FakeShoppingListRepository(
      initialEntries: const [
        ShoppingListEntry(id: 1, productFamilyId: 1, quantity: 2),
      ],
      failOnFamilyId: 2,
    );

    await tester.pumpWidget(
      _buildDetailPage(
        mealPlanRepository: _FakeMealPlanRepository(plans: [_planWithMeals()]),
        dishRepository: _FakeDishRepository(
          dishes: const [
            Dish(
              id: 1,
              name: 'Pasta',
              baseServings: 2,
              ingredients: [
                DishIngredient(productFamilyId: 1, quantity: 1),
                DishIngredient(productFamilyId: 2, quantity: 1),
              ],
            ),
          ],
        ),
        productFamilyRepository: _FakeProductFamilyRepository(
          families: const [
            ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
            ProductFamily(id: 2, name: 'Milk', shoppingUnit: 'liter'),
          ],
        ),
        shoppingListRepository: shoppingListRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate shopping list'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add to shopping list'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not generate shopping list. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('disk full'), findsNothing);
    expect(shoppingListRepository.entries, hasLength(1));
    expect(shoppingListRepository.quantityForFamily(1), 2);
  });

  testWidgets('blocks repeated generate taps while the preview is loading', (
    tester,
  ) async {
    final familyCompleter = Completer<List<ProductFamily>>();
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
      getProductFamiliesFuture: familyCompleter.future,
    );
    final shoppingListRepository = _FakeShoppingListRepository();

    await tester.pumpWidget(
      _buildDetailPage(
        mealPlanRepository: _FakeMealPlanRepository(plans: [_planWithMeals()]),
        dishRepository: _FakeDishRepository(
          dishes: const [
            Dish(
              id: 1,
              name: 'Pasta',
              baseServings: 2,
              ingredients: [DishIngredient(productFamilyId: 1, quantity: 1)],
            ),
          ],
        ),
        productFamilyRepository: familyRepository,
        shoppingListRepository: shoppingListRepository,
      ),
    );
    await tester.pumpAndSettle();

    final buttonFinder = find.widgetWithText(
      FilledButton,
      'Generate shopping list',
    );
    await tester.tap(buttonFinder);
    await tester.pump();
    expect(tester.widget<FilledButton>(buttonFinder).onPressed, isNull);

    await tester.tap(buttonFinder, warnIfMissed: false);
    await tester.pump();
    expect(familyRepository.getProductFamiliesCallCount, 1);

    familyCompleter.complete(const [
      ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
    ]);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(familyRepository.getProductFamiliesCallCount, 1);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.widget<FilledButton>(buttonFinder).onPressed, isNotNull);
  });

  testWidgets('re-enables generate after a preview load failure', (
    tester,
  ) async {
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
      getProductFamiliesError: StateError('read failed'),
    );

    await tester.pumpWidget(
      _buildDetailPage(
        mealPlanRepository: _FakeMealPlanRepository(plans: [_planWithMeals()]),
        dishRepository: _FakeDishRepository(
          dishes: const [
            Dish(
              id: 1,
              name: 'Pasta',
              baseServings: 2,
              ingredients: [DishIngredient(productFamilyId: 1, quantity: 1)],
            ),
          ],
        ),
        productFamilyRepository: familyRepository,
        shoppingListRepository: _FakeShoppingListRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate shopping list'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not generate shopping list. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('read failed'), findsNothing);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate shopping list'),
    );
    expect(button.onPressed, isNotNull);
  });
}

MealPlan _planWithMeals() {
  return MealPlan(
    id: 1,
    startDate: DateTime(2026, 1, 1),
    durationDays: 7,
    householdServings: 2,
    mealSlots: const [
      MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
      MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
    ],
    plannedMeals: const [
      PlannedMeal(dayIndex: 0, mealSlotId: 10, dishId: 1),
      PlannedMeal(dayIndex: 0, mealSlotId: 11, dishId: 1),
    ],
  );
}

Widget _buildDetailPage({
  required MealPlanRepository mealPlanRepository,
  required DishRepository dishRepository,
  required ProductFamilyRepository productFamilyRepository,
  required ShoppingListRepository shoppingListRepository,
}) {
  return MaterialApp(
    home: MealPlanDetailPage(
      mealPlanId: 1,
      mealPlanRepository: mealPlanRepository,
      dishRepository: dishRepository,
      productFamilyRepository: productFamilyRepository,
      shoppingListRepository: shoppingListRepository,
    ),
  );
}

class _FakeMealPlanRepository implements MealPlanRepository {
  _FakeMealPlanRepository({List<MealPlan>? plans})
      : plans = List<MealPlan>.of(plans ?? const []);

  final List<MealPlan> plans;

  @override
  Future<List<MealPlan>> getMealPlans() async => List<MealPlan>.of(plans);

  @override
  Future<MealPlan?> getMealPlanById(int mealPlanId) async {
    for (final plan in plans) {
      if (plan.id == mealPlanId) return plan;
    }
    return null;
  }

  @override
  Future<int> saveMealPlan(MealPlan plan) async => throw UnimplementedError();

  @override
  Future<void> deleteMealPlan(int mealPlanId) async =>
      throw UnimplementedError();

  @override
  Future<void> assignPlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
    required int dishId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> removePlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
  }) async =>
      throw UnimplementedError();

  @override
  Future<int> copyMealPlan({
    required int sourceMealPlanId,
    required DateTime newStartDate,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> extendMealPlan({
    required int mealPlanId,
    required int extensionDays,
  }) async =>
      throw UnimplementedError();
}

class _FakeDishRepository implements DishRepository {
  _FakeDishRepository({List<Dish>? dishes})
      : dishes = List<Dish>.of(dishes ?? const []);

  final List<Dish> dishes;

  @override
  Future<List<Dish>> getDishes() async => List<Dish>.of(dishes);

  @override
  Future<int> saveDish(Dish dish) async => throw UnimplementedError();

  @override
  Future<void> deleteDish(int dishId) async => throw UnimplementedError();
}

class _FakeProductFamilyRepository implements ProductFamilyRepository {
  _FakeProductFamilyRepository({
    List<ProductFamily>? families,
    this.getProductFamiliesFuture,
    this.getProductFamiliesError,
  }) : families = List<ProductFamily>.of(families ?? const []);

  final List<ProductFamily> families;
  final Future<List<ProductFamily>>? getProductFamiliesFuture;
  Object? getProductFamiliesError;
  int getProductFamiliesCallCount = 0;

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async {
    getProductFamiliesCallCount++;
    if (getProductFamiliesError != null) {
      throw getProductFamiliesError!;
    }
    final pending = getProductFamiliesFuture;
    if (pending != null) return pending;
    if (!onlyActive) return List<ProductFamily>.of(families);
    return families.where((family) => family.isActive).toList();
  }

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() =>
      getProductFamilies(onlyActive: true);

  @override
  Future<int> saveProductFamily(ProductFamily family) async =>
      throw UnimplementedError();

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async =>
      throw UnimplementedError();

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async =>
      throw UnimplementedError();
}

class _FakeShoppingListRepository implements ShoppingListRepository {
  _FakeShoppingListRepository({
    List<ShoppingListEntry> initialEntries = const [],
    this.failOnFamilyId,
  }) : entries = List<ShoppingListEntry>.of(initialEntries);

  final List<ShoppingListEntry> entries;
  final int? failOnFamilyId;
  final List<({int productFamilyId, int quantity})> addCalls = [];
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
    addCalls.add((productFamilyId: productFamilyId, quantity: quantity));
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
