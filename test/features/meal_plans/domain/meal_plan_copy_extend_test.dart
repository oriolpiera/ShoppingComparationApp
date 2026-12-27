import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';

import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_slot.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/planned_meal.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/operations/meal_plan_copy_extend.dart';

void main() {
  test('defaults copy start date to the day after the source plan ends', () {
    final weekPlan = MealPlan(
      id: 1,
      startDate: DateTime(2026, 1, 25),
      durationDays: 7,
      householdServings: 4,
      mealSlots: const [MealSlot(id: 1, name: 'Lunch')],
    );

    expect(defaultCopyStartDate(weekPlan), DateTime(2026, 2, 1));

    final monthPlan = MealPlan(
      id: 2,
      startDate: DateTime(2026, 12, 25),
      durationDays: 14,
      householdServings: 2,
      mealSlots: const [MealSlot(id: 1, name: 'Lunch')],
    );

    expect(defaultCopyStartDate(monthPlan), DateTime(2027, 1, 8));
  });

  test('rejects default copy date when source has no start date', () {
    const plan = MealPlan(
      durationDays: 7,
      householdServings: 2,
      mealSlots: [MealSlot(id: 1, name: 'Lunch')],
    );

    expect(() => defaultCopyStartDate(plan), throwsArgumentError);
  });

  test('copies plan structure and maps day and slot offsets', () {
    final source = MealPlan(
      id: 1,
      startDate: DateTime(2026, 1, 1),
      durationDays: 14,
      householdServings: 6,
      mealSlots: const [
        MealSlot(id: 10, name: ' Lunch ', sortOrder: 0),
        MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
      ],
      plannedMeals: const [
        PlannedMeal(id: 100, dayIndex: 0, mealSlotId: 10, dishId: 1),
        PlannedMeal(id: 101, dayIndex: 0, mealSlotId: 11, dishId: 2),
        PlannedMeal(id: 102, dayIndex: 9, mealSlotId: 10, dishId: 1),
        PlannedMeal(id: 103, dayIndex: 14, mealSlotId: 10, dishId: 1),
        PlannedMeal(id: 104, dayIndex: 1, mealSlotId: 99, dishId: 1),
      ],
    );

    final copy = buildCopiedMealPlan(
      source: source,
      newStartDate: DateTime(2026, 2, 3, 18, 45),
    );

    expect(copy.plan.id, isNull);
    expect(copy.plan.startDate, DateTime(2026, 2, 3));
    expect(copy.plan.durationDays, 14);
    expect(copy.plan.householdServings, 6);
    expect(copy.plan.mealSlots.map((slot) => slot.id), [null, null]);
    expect(copy.plan.mealSlots.map((slot) => slot.name), ['Lunch', 'Dinner']);
    expect(copy.plan.mealSlots.map((slot) => slot.sortOrder), [0, 1]);
    expect(
      copy.plannedMeals
          .map(
            (meal) => '${meal.dayIndex}:${meal.mealSlotIndex}:${meal.dishId}',
          )
          .toList(),
      ['0:0:1', '0:1:2', '9:0:1'],
    );
  });

  test('validates copy start date and source plan fields', () {
    final validSource = MealPlan(
      id: 1,
      startDate: DateTime(2026, 1, 1),
      durationDays: 7,
      householdServings: 4,
      mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
    );

    expect(validateMealPlanCopy(source: validSource, newStartDate: null), [
      const AppMessage(AppMessageCode.mealPlanStartDateRequired),
    ]);
    expect(
      validateMealPlanCopy(
        source: validSource,
        newStartDate: DateTime(2026, 2, 1),
      ),
      isEmpty,
    );

    final invalidSource = MealPlan(
      id: 2,
      startDate: DateTime(2026, 1, 1),
      durationDays: 9,
      householdServings: 0,
      mealSlots: const [
        MealSlot(id: 10, name: 'Lunch'),
        MealSlot(id: 11, name: 'lunch'),
      ],
    );
    final errors = validateMealPlanCopy(
      source: invalidSource,
      newStartDate: DateTime(2026, 2, 1),
    );

    final codes = errors.map((error) => error.code);
    expect(codes, contains(AppMessageCode.mealPlanDurationInvalid));
    expect(codes, contains(AppMessageCode.mealPlanHouseholdServingsPositive));
    expect(codes, contains(AppMessageCode.mealPlanSlotNamesUnique));
  });

  test('lists valid extension targets in supported durations', () {
    MealPlan planWithDuration(int duration) => MealPlan(
          id: 1,
          startDate: DateTime(2026, 1, 1),
          durationDays: duration,
          householdServings: 4,
          mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
        );

    expect(allowedMealPlanExtensionTargets(planWithDuration(7)), [14, 30]);
    expect(allowedMealPlanExtensionTargets(planWithDuration(14)), [30]);
    expect(allowedMealPlanExtensionTargets(planWithDuration(30)), isEmpty);
    expect(allowedMealPlanExtensionTargets(planWithDuration(10)), isEmpty);
  });

  test('extends plan preserving existing days, slots and planned meals', () {
    final source = MealPlan(
      id: 1,
      startDate: DateTime(2026, 1, 1, 12),
      durationDays: 7,
      householdServings: 4,
      mealSlots: const [
        MealSlot(id: 10, name: 'Lunch', sortOrder: 0),
        MealSlot(id: 11, name: 'Dinner', sortOrder: 1),
      ],
      plannedMeals: const [
        PlannedMeal(id: 100, dayIndex: 0, mealSlotId: 10, dishId: 1),
        PlannedMeal(id: 101, dayIndex: 6, mealSlotId: 11, dishId: 2),
      ],
    );

    final extended = buildExtendedMealPlan(source, extensionDays: 7);

    expect(extended.id, 1);
    expect(extended.startDate, DateTime(2026, 1, 1));
    expect(extended.durationDays, 14);
    expect(extended.householdServings, 4);
    expect(extended.mealSlots, same(source.mealSlots));
    expect(extended.plannedMeals, same(source.plannedMeals));
    expect(extended.dateForDay(13), DateTime(2026, 1, 14));
    expect(extended.plannedMealFor(dayIndex: 0, mealSlotId: 10), isNotNull);
    expect(extended.plannedMealFor(dayIndex: 7, mealSlotId: 10), isNull);
  });

  test('validates extension length and resulting supported duration', () {
    final weekPlan = MealPlan(
      id: 1,
      startDate: DateTime(2026, 1, 1),
      durationDays: 7,
      householdServings: 4,
      mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
    );

    expect(
      validateMealPlanExtension(source: weekPlan, extensionDays: 7),
      isEmpty,
    );
    expect(
      validateMealPlanExtension(source: weekPlan, extensionDays: 23),
      isEmpty,
    );
    expect(
      validateMealPlanExtension(source: weekPlan, extensionDays: 3),
      containsAll([
        const AppMessage(AppMessageCode.mealPlanExtensionMinimumDays),
        const AppMessage(AppMessageCode.mealPlanDurationInvalid),
      ]),
    );
    expect(
      validateMealPlanExtension(source: weekPlan, extensionDays: 0),
      contains(const AppMessage(AppMessageCode.mealPlanExtensionMinimumDays)),
    );

    final twoWeekPlan = MealPlan(
      id: 2,
      startDate: DateTime(2026, 1, 1),
      durationDays: 14,
      householdServings: 4,
      mealSlots: const [MealSlot(id: 10, name: 'Lunch')],
    );
    expect(
      validateMealPlanExtension(source: twoWeekPlan, extensionDays: 7),
      contains(const AppMessage(AppMessageCode.mealPlanDurationInvalid)),
    );
    expect(
      validateMealPlanExtension(source: twoWeekPlan, extensionDays: 16),
      isEmpty,
    );

    const unsupportedPlan = MealPlan(
      durationDays: 7,
      householdServings: 4,
      mealSlots: [MealSlot(id: 10, name: 'Lunch')],
    );
    expect(
      validateMealPlanExtension(source: unsupportedPlan, extensionDays: 7),
      contains(const AppMessage(AppMessageCode.mealPlanStartDateRequired)),
    );
  });
}
