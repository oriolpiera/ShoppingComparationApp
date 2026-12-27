import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';

import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_slot.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/validation/meal_plan_validation.dart';

void main() {
  test('accepts valid meal plans for each supported duration', () {
    for (final duration in supportedMealPlanDurations) {
      final plan = MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: duration,
        householdServings: 4,
        mealSlots: const [
          MealSlot(id: 1, name: 'Lunch', sortOrder: 0),
          MealSlot(id: 2, name: 'Dinner', sortOrder: 1),
        ],
      );

      expect(validateMealPlan(plan), isEmpty);
      expect(isValidMealPlan(plan), isTrue);
    }
  });

  test('defaults meal slots to lunch and dinner', () {
    expect(defaultMealSlotNames, ['Lunch', 'Dinner']);
  });

  test(
      'rejects missing start date, unsupported duration and non-positive servings',
      () {
    const plan = MealPlan(
      durationDays: 10,
      householdServings: 0,
      mealSlots: [
        MealSlot(name: 'Lunch'),
      ],
    );

    final codes = validateMealPlan(plan).map((error) => error.code);

    expect(codes, contains(AppMessageCode.mealPlanStartDateRequired));
    expect(codes, contains(AppMessageCode.mealPlanDurationInvalid));
    expect(
      codes,
      contains(AppMessageCode.mealPlanHouseholdServingsPositive),
    );
    expect(isValidMealPlan(plan), isFalse);
  });

  test('rejects plans without meal slots or with invalid slot names', () {
    final noSlots = MealPlan(
      startDate: DateTime(2026, 1, 1),
      durationDays: 7,
      householdServings: 2,
    );
    expect(validateMealPlan(noSlots), [
      const AppMessage(AppMessageCode.mealPlanAtLeastOneSlot),
    ]);

    final blankSlot = MealPlan(
      startDate: DateTime(2026, 1, 1),
      durationDays: 7,
      householdServings: 2,
      mealSlots: const [MealSlot(name: '   ')],
    );
    expect(validateMealPlan(blankSlot), [
      const AppMessage(AppMessageCode.mealPlanSlotNameRequired),
    ]);

    final duplicateSlots = MealPlan(
      startDate: DateTime(2026, 1, 1),
      durationDays: 14,
      householdServings: 2,
      mealSlots: const [
        MealSlot(name: 'Lunch'),
        MealSlot(name: ' lunch '),
      ],
    );
    expect(validateMealPlan(duplicateSlots), [
      const AppMessage(AppMessageCode.mealPlanSlotNamesUnique),
    ]);
  });

  test('computes dates for days in plan order', () {
    final plan = MealPlan(
      startDate: DateTime(2026, 1, 30),
      durationDays: 7,
      householdServings: 2,
    );

    expect(plan.dateForDay(0), DateTime(2026, 1, 30));
    expect(plan.dateForDay(1), DateTime(2026, 1, 31));
    expect(plan.dateForDay(2), DateTime(2026, 2, 1));
    expect(plan.dateForDay(7), isNull);
    expect(plan.dateForDay(-1), isNull);
  });
}
