import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/dishes/domain/repositories/dish_repository.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_slot.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/planned_meal.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/operations/meal_plan_copy_extend.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/repositories/meal_plan_repository.dart';
import 'package:shopping_comparation_app/features/meal_plans/presentation/meal_plan_detail_page.dart';
import 'package:shopping_comparation_app/features/meal_plans/presentation/meal_plans_page.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/shopping_list_entry.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/shopping_list_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/shopping_list_optimizer.dart';

void main() {
  testWidgets('lists meal plans and opens ordered day detail', (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [
            MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
            MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
          ],
          plannedMeals: const [
            PlannedMeal(
              id: 1,
              dayIndex: 0,
              mealSlotId: 10,
              dishId: 1,
            ),
          ],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Pasta',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 0.5),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    expect(find.text('7-day meal plan'), findsOneWidget);
    expect(
      find.textContaining('Starts 2026-01-01 · Household servings: 4'),
      findsOneWidget,
    );
    expect(find.textContaining('Lunch, Dinner'), findsOneWidget);

    await tester.tap(find.text('7-day meal plan'));
    await tester.pumpAndSettle();

    expect(find.text('Meal plan'), findsOneWidget);
    expect(find.text('Day 1 · 2026-01-01'), findsOneWidget);
    expect(find.textContaining('Pasta · ×2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Day 7 · 2026-01-07'),
      300,
    );
    expect(find.text('Day 7 · 2026-01-07'), findsOneWidget);
  });

  testWidgets('creates a plan with default slots and configurable slots', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository();
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    expect(find.text('No meal plans yet'), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add meal plan'), findsOneWidget);

    expect(
      _slotField(tester, 0).controller!.text,
      'Lunch',
    );
    expect(
      _slotField(tester, 1).controller!.text,
      'Dinner',
    );

    await tester.tap(find.text('Select start date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Start date:'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('14 days').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      _textFieldWithLabel('Household servings'),
      '4',
    );
    await tester.enterText(
        find.byKey(const ValueKey('meal-slot-name-0')), 'Brunch');
    await tester.tap(find.text('Add slot'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('meal-slot-name-2')),
      'Breakfast',
    );
    await tester.tap(find.byTooltip('Remove meal slot').at(1));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.savedPlans, hasLength(1));
    final saved = mealPlanRepository.savedPlans.single;
    expect(saved.startDate, isNotNull);
    expect(saved.durationDays, 14);
    expect(saved.householdServings, 4);
    expect(
      saved.mealSlots.map((slot) => slot.name).toList(),
      ['Brunch', 'Breakfast'],
    );
    expect(find.text('14-day meal plan'), findsOneWidget);
  });

  testWidgets('blocks invalid meal plans with clear validation feedback', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository();
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      _textFieldWithLabel('Household servings'),
      '0',
    );
    await tester.enterText(find.byKey(const ValueKey('meal-slot-name-0')), '');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Start date is required.'), findsOneWidget);
    expect(
      find.text('Household servings must be a positive whole number.'),
      findsOneWidget,
    );
    expect(find.text('Meal slot name is required.'), findsOneWidget);
    expect(mealPlanRepository.savedPlans, isEmpty);
    expect(find.text('Add meal plan'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove meal slot').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove meal slot').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Add at least one meal slot.'), findsOneWidget);
    expect(mealPlanRepository.savedPlans, isEmpty);
  });

  testWidgets('edits and deletes a meal plan', (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [
            MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
            MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
          ],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('7-day meal plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit meal plan'));
    await tester.pumpAndSettle();

    expect(find.text('Edit meal plan'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Household servings'))
          .controller!
          .text,
      '2',
    );
    expect(find.byKey(const ValueKey('meal-slot-name-0')), findsOneWidget);

    await tester.enterText(
      _textFieldWithLabel('Household servings'),
      '6',
    );
    await tester.enterText(
      find.byKey(const ValueKey('meal-slot-name-0')),
      'Brunch',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Household servings: 6'), findsOneWidget);
    expect(find.text('Meal slots: Brunch, Dinner'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit meal plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete meal plan?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(mealPlanRepository.plans, hasLength(1));
    expect(mealPlanRepository.plans.single.isActive, isFalse);
    expect(find.text('No meal plans yet'), findsOneWidget);
  });

  testWidgets('filters meal plans by active status with active default', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
        MealPlan(
          id: 2,
          startDate: DateTime(2026, 2, 1),
          durationDays: 14,
          householdServings: 4,
          isActive: false,
          mealSlots: const [MealSlot(id: 20, name: 'Dinner')],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    expect(find.text('7-day meal plan'), findsOneWidget);
    expect(find.text('14-day meal plan'), findsNothing);

    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();

    expect(find.text('7-day meal plan'), findsNothing);
    expect(find.text('14-day meal plan'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('7-day meal plan'), findsOneWidget);
    expect(find.text('14-day meal plan'), findsOneWidget);
  });

  testWidgets('edits active status from the meal plan form', (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('7-day meal plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit meal plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.savedPlans.single.isActive, isFalse);
    expect(mealPlanRepository.plans.single.isActive, isFalse);
    expect(find.text('No meal plans yet'), findsOneWidget);

    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();
    expect(find.text('7-day meal plan'), findsOneWidget);
  });

  testWidgets('assigns, changes, repeats and removes dishes in day slots', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [
            MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
            MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
          ],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Pasta',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 0.5),
          ],
        ),
        const Dish(
          id: 2,
          name: 'Soup',
          baseServings: 4,
          ingredients: [
            DishIngredient(productFamilyId: 2, quantity: 1),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No meal'), findsWidgets);

    await tester.tap(find.text('Lunch').first);
    await tester.pumpAndSettle();
    expect(find.text('Assign dish'), findsOneWidget);
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.plans.single.plannedMeals, hasLength(1));
    expect(find.textContaining('Pasta · ×2'), findsOneWidget);

    await tester.tap(find.text('Dinner').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lunch').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.plans.single.plannedMeals, hasLength(3));
    expect(
      mealPlanRepository.plans.single.plannedMeals
          .where((meal) => meal.dishId == 1),
      hasLength(3),
    );
    expect(find.textContaining('Pasta · ×2'), findsWidgets);

    await tester.tap(find.text('Lunch').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soup'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.plans.single.plannedMeals, hasLength(3));
    expect(
      mealPlanRepository.plans.single
          .plannedMealFor(dayIndex: 0, mealSlotId: 10)!
          .dishId,
      2,
    );
    expect(find.textContaining('Soup · ×1'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove dish').first);
    await tester.pumpAndSettle();

    expect(mealPlanRepository.plans.single.plannedMeals, hasLength(2));
    expect(
      mealPlanRepository.plans.single
          .plannedMealFor(dayIndex: 0, mealSlotId: 10),
      isNull,
    );
  });

  testWidgets('shows message when assigning a dish with no dish catalog', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lunch').first);
    await tester.pumpAndSettle();

    expect(find.text('No dishes yet. Add a dish first.'), findsOneWidget);
  });

  testWidgets('keeps entered values and shows retry message on save failure', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      onSavePlan: (_) async => throw StateError('disk full'),
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select start date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(
      _textFieldWithLabel('Household servings'),
      '3',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save meal plan. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Add meal plan'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Household servings'))
          .controller!
          .text,
      '3',
    );
  });

  testWidgets('shows friendly retry message when loading meal plans fails', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository()
      ..getMealPlansError = StateError('database unavailable');
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load meal plans. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('database unavailable'), findsNothing);

    mealPlanRepository.getMealPlansError = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No meal plans yet'), findsOneWidget);
  });

  testWidgets('shows friendly retry message when loading a plan detail fails', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    )..getMealPlanByIdError = StateError('read failed');
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load meal plan. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('read failed'), findsNothing);

    mealPlanRepository.getMealPlanByIdError = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Day 1 · 2026-01-01'), findsOneWidget);
  });

  testWidgets('shows friendly message when updating a planned meal fails', (
    tester,
  ) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    )..assignPlannedMealError = StateError('disk full');
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Pasta',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 0.5),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lunch').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not update meal plan. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('disk full'), findsNothing);
    expect(mealPlanRepository.plans.single.plannedMeals, isEmpty);
  });

  testWidgets(
      'copies a plan from the list with default next-day start and preserves assignments',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [
            MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
            MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
          ],
          plannedMeals: const [
            PlannedMeal(
              id: 100,
              dayIndex: 0,
              mealSlotId: 10,
              dishId: 1,
            ),
            PlannedMeal(
              id: 101,
              dayIndex: 5,
              mealSlotId: 11,
              dishId: 1,
            ),
          ],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Meal plan actions'));
    await tester.pumpAndSettle();
    expect(find.text('Copy plan'), findsOneWidget);
    expect(find.text('Extend plan'), findsOneWidget);
    await tester.tap(find.text('Copy plan'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.copyCalls, 1);
    expect(mealPlanRepository.plans, hasLength(2));
    final copy = mealPlanRepository.plans.last;
    expect(copy.id, 2);
    expect(copy.startDate, DateTime(2026, 1, 8));
    expect(copy.durationDays, 7);
    expect(copy.householdServings, 4);
    expect(copy.mealSlots.map((slot) => slot.name), ['Lunch', 'Dinner']);
    expect(copy.plannedMeals, hasLength(2));
    expect(
      copy
          .plannedMealFor(
            dayIndex: 0,
            mealSlotId: copy.mealSlots[0].id!,
          )!
          .dishId,
      1,
    );
    expect(
      copy
          .plannedMealFor(
            dayIndex: 5,
            mealSlotId: copy.mealSlots[1].id!,
          )!
          .dishId,
      1,
    );

    expect(
      find.text('Meal plan copied to 2026-01-08.'),
      findsOneWidget,
    );
    expect(find.textContaining('Starts 2026-01-08'), findsOneWidget);
    expect(find.text('7-day meal plan'), findsNWidgets(2));
  });

  testWidgets('copies a plan from detail with a chosen date and opens the copy',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [
            MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
            MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
          ],
          plannedMeals: const [
            PlannedMeal(
              id: 100,
              dayIndex: 2,
              mealSlotId: 11,
              dishId: 1,
            ),
          ],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Pasta',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 0.5),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Copy meal plan'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.plans, hasLength(2));
    final copy = mealPlanRepository.plans.last;
    expect(copy.startDate, DateTime(2026, 1, 10));
    expect(copy.durationDays, 7);
    expect(copy.householdServings, 4);
    expect(copy.plannedMeals, hasLength(1));
    expect(copy.plannedMeals.single.dayIndex, 2);
    expect(copy.plannedMeals.single.mealSlotId, copy.mealSlots[1].id);

    expect(find.text('Meal plan'), findsOneWidget);
    expect(find.text('Starts 2026-01-10'), findsOneWidget);
    expect(find.text('Household servings: 4'), findsOneWidget);
  });

  testWidgets('copies a plan whose default start date exceeds old picker bound',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2100, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Meal plan actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy plan'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.plans, hasLength(2));
    expect(mealPlanRepository.plans.last.startDate, DateTime(2100, 1, 8));
  });

  testWidgets('ignores repeated copy taps while plan detail is loading',
      (tester) async {
    final loadCompleter = Completer<void>();
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    )..onGetMealPlanById = (_) => loadCompleter.future;
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Copy meal plan'));
    await tester.pump();
    await tester.tap(find.byTooltip('Copy meal plan'));
    await tester.pump();

    loadCompleter.complete();
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(mealPlanRepository.copyCalls, 0);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.copyCalls, 1);
    expect(mealPlanRepository.plans, hasLength(2));
  });

  testWidgets(
      'extends a plan from detail while preserving existing days and meals',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [
            MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
            MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
          ],
          plannedMeals: const [
            PlannedMeal(
              id: 100,
              dayIndex: 0,
              mealSlotId: 10,
              dishId: 1,
            ),
          ],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Pasta',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 0.5),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Pasta · ×2'), findsOneWidget);

    await tester.tap(find.byTooltip('Extend meal plan'));
    await tester.pumpAndSettle();
    expect(find.text('Extend meal plan'), findsOneWidget);
    expect(find.text('Extend to 14 days (+7 days)'), findsOneWidget);
    expect(find.text('Extend to 30 days (+23 days)'), findsOneWidget);

    await tester.tap(find.text('Extend to 14 days (+7 days)'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.extendCalls, 1);
    expect(mealPlanRepository.plans.single.durationDays, 14);
    expect(mealPlanRepository.plans.single.plannedMeals, hasLength(1));
    expect(mealPlanRepository.plans.single.mealSlots.map((slot) => slot.name),
        ['Lunch', 'Dinner']);
    expect(find.text('Meal plan extended to 14 days.'), findsOneWidget);
    expect(find.textContaining('Pasta · ×2'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Day 14 · 2026-01-14'),
      300,
    );
    expect(find.text('Day 14 · 2026-01-14'), findsOneWidget);
  });

  testWidgets('extends a plan from the list and updates its duration',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Meal plan actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extend plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extend to 14 days (+7 days)'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.extendCalls, 1);
    expect(mealPlanRepository.plans.single.durationDays, 14);
    expect(find.text('Meal plan extended to 14 days.'), findsOneWidget);
    expect(find.text('14-day meal plan'), findsOneWidget);
  });

  testWidgets('shows clear feedback when extending a maximum duration plan',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 30,
          householdServings: 4,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    );
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Extend meal plan'));
    await tester.pumpAndSettle();

    expect(mealPlanRepository.extendCalls, 0);
    expect(
      find.text('Meal plan is already at the maximum 30-day duration.'),
      findsOneWidget,
    );
    expect(find.text('Extend meal plan'), findsNothing);
  });

  testWidgets('shows friendly retry message when copying a plan fails',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    )..copyMealPlanError = StateError('disk full');
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      _buildMealPlansApp(mealPlanRepository, dishRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Meal plan actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not copy meal plan. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('disk full'), findsNothing);
    expect(mealPlanRepository.plans, hasLength(1));
  });

  testWidgets('shows friendly retry message when extending a plan fails',
      (tester) async {
    final mealPlanRepository = _FakeMealPlanRepository(
      plans: [
        MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 4,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        ),
      ],
    )..extendMealPlanError = StateError('disk full');
    final dishRepository = _FakeDishRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: MealPlanDetailPage(
          mealPlanId: 1,
          mealPlanRepository: mealPlanRepository,
          dishRepository: dishRepository,
          productFamilyRepository: _FakeProductFamilyRepository(),
          shoppingListRepository: _FakeShoppingListRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Extend meal plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extend to 14 days (+7 days)'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not extend meal plan. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('disk full'), findsNothing);
    expect(mealPlanRepository.plans.single.durationDays, 7);
  });
}

Widget _buildMealPlansApp(
  MealPlanRepository mealPlanRepository,
  DishRepository dishRepository,
) {
  return MaterialApp(
    home: MealPlansPage(
      mealPlanRepository: mealPlanRepository,
      dishRepository: dishRepository,
      productFamilyRepository: _FakeProductFamilyRepository(),
      shoppingListRepository: _FakeShoppingListRepository(),
    ),
  );
}

Finder _textFieldWithLabel(String label) {
  return find.ancestor(
    of: find.text(label),
    matching: find.byType(TextField),
  );
}

TextField _slotField(WidgetTester tester, int index) {
  return tester.widget<TextField>(
    find.byKey(ValueKey('meal-slot-name-$index')),
  );
}

class _FakeMealPlanRepository implements MealPlanRepository {
  _FakeMealPlanRepository({
    List<MealPlan>? plans,
    this.onSavePlan,
  }) : plans = List<MealPlan>.of(plans ?? const []) {
    final maxPlanId = this.plans.fold<int>(
          0,
          (maxId, plan) => (plan.id ?? 0) > maxId ? plan.id! : maxId,
        );
    _nextPlanId = maxPlanId + 1;
  }

  final List<MealPlan> plans;
  final List<MealPlan> savedPlans = [];
  final Future<void> Function(MealPlan plan)? onSavePlan;
  Object? getMealPlansError;
  Object? getMealPlanByIdError;
  Future<void> Function(int mealPlanId)? onGetMealPlanById;
  Object? assignPlannedMealError;
  Object? copyMealPlanError;
  Object? extendMealPlanError;
  int copyCalls = 0;
  int extendCalls = 0;
  int _nextPlanId = 1;
  int _nextSlotId = 100;
  int _nextMealId = 1000;

  @override
  Future<List<MealPlan>> getMealPlans() async {
    if (getMealPlansError != null) throw getMealPlansError!;
    return List<MealPlan>.of(plans)
      ..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
  }

  @override
  Future<MealPlan?> getMealPlanById(int mealPlanId) async {
    if (getMealPlanByIdError != null) throw getMealPlanByIdError!;
    if (onGetMealPlanById != null) {
      await onGetMealPlanById!(mealPlanId);
    }
    for (final plan in plans) {
      if (plan.id == mealPlanId) return plan;
    }
    return null;
  }

  @override
  Future<int> copyMealPlan({
    required int sourceMealPlanId,
    required DateTime newStartDate,
  }) async {
    copyCalls++;
    if (copyMealPlanError != null) throw copyMealPlanError!;
    final sourceIndex = plans.indexWhere((plan) => plan.id == sourceMealPlanId);
    if (sourceIndex < 0) {
      throw ArgumentError('Meal plan $sourceMealPlanId does not exist.');
    }
    final source = plans[sourceIndex];
    final errors = validateMealPlanCopy(
      source: source,
      newStartDate: newStartDate,
    );
    if (errors.isNotEmpty) {
      throw ArgumentError(errors.join(' '));
    }
    final copy = buildCopiedMealPlan(
      source: source,
      newStartDate: newStartDate,
    );
    final planId = _nextPlanId++;
    final slots = <MealSlot>[];
    for (final slot in copy.plan.mealSlots) {
      slots.add(
        MealSlot(
          id: _nextSlotId++,
          name: slot.name,
          sortOrder: slot.sortOrder,
        ),
      );
    }
    final meals = <PlannedMeal>[];
    for (final meal in copy.plannedMeals) {
      meals.add(
        PlannedMeal(
          id: _nextMealId++,
          dayIndex: meal.dayIndex,
          mealSlotId: slots[meal.mealSlotIndex].id!,
          dishId: meal.dishId,
        ),
      );
    }
    plans.add(
      MealPlan(
        id: planId,
        startDate: copy.plan.startDate,
        durationDays: copy.plan.durationDays,
        householdServings: copy.plan.householdServings,
        mealSlots: slots,
        plannedMeals: meals,
      ),
    );
    return planId;
  }

  @override
  Future<void> extendMealPlan({
    required int mealPlanId,
    required int extensionDays,
  }) async {
    extendCalls++;
    if (extendMealPlanError != null) throw extendMealPlanError!;
    final index = plans.indexWhere((plan) => plan.id == mealPlanId);
    if (index < 0) {
      throw ArgumentError('Meal plan $mealPlanId does not exist.');
    }
    final source = plans[index];
    final errors = validateMealPlanExtension(
      source: source,
      extensionDays: extensionDays,
    );
    if (errors.isNotEmpty) {
      throw ArgumentError(errors.join(' '));
    }
    plans[index] = buildExtendedMealPlan(
      source,
      extensionDays: extensionDays,
    );
  }

  @override
  Future<int> saveMealPlan(MealPlan plan) async {
    savedPlans.add(plan);
    if (onSavePlan != null) {
      await onSavePlan!(plan);
    }
    final planId = plan.id ?? _nextPlanId++;
    if (plan.id == null) {
      _nextPlanId = planId + 1;
    }
    final existingIndex = plans.indexWhere((p) => p.id == planId);
    final existing = existingIndex >= 0 ? plans[existingIndex] : null;
    final existingSlotIds =
        existing?.mealSlots.map((slot) => slot.id).whereType<int>().toSet() ??
            const <int>{};
    final slots = <MealSlot>[];
    final retainedSlotIds = <int>{};
    for (var index = 0; index < plan.mealSlots.length; index++) {
      final slot = plan.mealSlots[index];
      final slotId = slot.id != null && existingSlotIds.contains(slot.id)
          ? slot.id!
          : _nextSlotId++;
      retainedSlotIds.add(slotId);
      slots.add(
        MealSlot(
          id: slotId,
          name: slot.name,
          sortOrder: index,
        ),
      );
    }
    final existingMeals = existing?.plannedMeals ?? const <PlannedMeal>[];
    final meals = existingMeals
        .where(
          (meal) =>
              retainedSlotIds.contains(meal.mealSlotId) &&
              meal.dayIndex < plan.durationDays,
        )
        .toList();
    final stored = MealPlan(
      id: planId,
      startDate: plan.startDate,
      durationDays: plan.durationDays,
      householdServings: plan.householdServings,
      isActive: plan.isActive,
      mealSlots: slots,
      plannedMeals: meals,
    );
    if (existingIndex >= 0) {
      plans[existingIndex] = stored;
    } else {
      plans.add(stored);
    }
    return planId;
  }

  @override
  Future<void> deleteMealPlan(int mealPlanId) async {
    final index = plans.indexWhere((plan) => plan.id == mealPlanId);
    if (index < 0) return;
    final plan = plans[index];
    plans[index] = MealPlan(
      id: plan.id,
      startDate: plan.startDate,
      durationDays: plan.durationDays,
      householdServings: plan.householdServings,
      isActive: false,
      mealSlots: plan.mealSlots,
      plannedMeals: plan.plannedMeals,
    );
  }

  @override
  Future<void> assignPlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
    required int dishId,
  }) async {
    if (assignPlannedMealError != null) throw assignPlannedMealError!;
    final index = plans.indexWhere((plan) => plan.id == mealPlanId);
    if (index < 0) throw StateError('Missing plan');
    final plan = plans[index];
    final meals = List<PlannedMeal>.of(plan.plannedMeals);
    final mealIndex = meals.indexWhere(
      (meal) => meal.mealSlotId == mealSlotId && meal.dayIndex == dayIndex,
    );
    final existing = mealIndex >= 0 ? meals[mealIndex] : null;
    final updatedMeal = PlannedMeal(
      id: existing?.id ?? _nextMealId++,
      dayIndex: dayIndex,
      mealSlotId: mealSlotId,
      dishId: dishId,
    );
    if (mealIndex >= 0) {
      meals[mealIndex] = updatedMeal;
    } else {
      meals.add(updatedMeal);
    }
    plans[index] = MealPlan(
      id: plan.id,
      startDate: plan.startDate,
      durationDays: plan.durationDays,
      householdServings: plan.householdServings,
      isActive: plan.isActive,
      mealSlots: plan.mealSlots,
      plannedMeals: meals,
    );
  }

  @override
  Future<void> removePlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
  }) async {
    final index = plans.indexWhere((plan) => plan.id == mealPlanId);
    if (index < 0) throw StateError('Missing plan');
    final plan = plans[index];
    final meals = plan.plannedMeals
        .where(
          (meal) =>
              !(meal.mealSlotId == mealSlotId && meal.dayIndex == dayIndex),
        )
        .toList();
    plans[index] = MealPlan(
      id: plan.id,
      startDate: plan.startDate,
      durationDays: plan.durationDays,
      householdServings: plan.householdServings,
      isActive: plan.isActive,
      mealSlots: plan.mealSlots,
      plannedMeals: meals,
    );
  }
}

class _FakeDishRepository implements DishRepository {
  _FakeDishRepository({List<Dish>? dishes})
      : dishes = List<Dish>.of(dishes ?? const []);

  final List<Dish> dishes;

  @override
  Future<List<Dish>> getDishes() async => List<Dish>.of(dishes);

  @override
  Future<int> saveDish(Dish dish) async {
    final id = dish.id ?? dishes.length + 1;
    dishes.add(
      Dish(
        id: id,
        name: dish.name,
        baseServings: dish.baseServings,
        isActive: dish.isActive,
        ingredients: List<DishIngredient>.of(dish.ingredients),
      ),
    );
    return id;
  }

  @override
  Future<void> deleteDish(int dishId) async {
    final index = dishes.indexWhere((dish) => dish.id == dishId);
    if (index < 0) return;
    final dish = dishes[index];
    dishes[index] = Dish(
      id: dish.id,
      name: dish.name,
      baseServings: dish.baseServings,
      isActive: false,
      ingredients: dish.ingredients,
    );
  }
}

class _FakeProductFamilyRepository implements ProductFamilyRepository {
  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async =>
      const [];

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() async => const [];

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
  @override
  Future<int> addOrIncrementShoppingNeedEntry({
    required int productFamilyId,
    int quantity = 1,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> addOrIncrementShoppingNeedEntries({
    required List<ShoppingNeedIncrement> increments,
  }) async {
    for (final increment in increments) {
      await addOrIncrementShoppingNeedEntry(
        productFamilyId: increment.productFamilyId,
        quantity: increment.quantity,
      );
    }
  }

  @override
  Future<void> deleteShoppingNeedEntries(List<int> entryIds) async =>
      throw UnimplementedError();

  @override
  Future<List<ShoppingListEntry>> getShoppingNeedEntries() async =>
      throw UnimplementedError();

  @override
  Future<ShoppingOptimizationResult> getOptimizedShoppingNeedEntries() async =>
      throw UnimplementedError();

  @override
  Future<int> saveShoppingNeedEntry(ShoppingListEntry entry) async =>
      throw UnimplementedError();
}
