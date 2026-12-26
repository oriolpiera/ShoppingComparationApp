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
import 'package:shopping_comparation_app/features/meal_plans/presentation/meal_plans_page.dart';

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

    expect(mealPlanRepository.plans, isEmpty);
    expect(find.text('No meal plans yet'), findsOneWidget);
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
}

Widget _buildMealPlansApp(
  MealPlanRepository mealPlanRepository,
  DishRepository dishRepository,
) {
  return MaterialApp(
    home: MealPlansPage(
      mealPlanRepository: mealPlanRepository,
      dishRepository: dishRepository,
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
  }) : plans = List<MealPlan>.of(plans ?? const []);

  final List<MealPlan> plans;
  final List<MealPlan> savedPlans = [];
  final Future<void> Function(MealPlan plan)? onSavePlan;
  Object? getMealPlansError;
  Object? getMealPlanByIdError;
  Object? assignPlannedMealError;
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
    for (final plan in plans) {
      if (plan.id == mealPlanId) return plan;
    }
    return null;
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
    plans.removeWhere((plan) => plan.id == mealPlanId);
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
        ingredients: List<DishIngredient>.of(dish.ingredients),
      ),
    );
    return id;
  }

  @override
  Future<void> deleteDish(int dishId) async {
    dishes.removeWhere((dish) => dish.id == dishId);
  }
}
