import '../../../../core/localization/app_message.dart';
import '../entities/meal_plan.dart';
import '../entities/meal_slot.dart';
import '../validation/meal_plan_validation.dart';

class CopiedPlannedMeal {
  const CopiedPlannedMeal({
    required this.dayIndex,
    required this.mealSlotIndex,
    required this.dishId,
  });

  final int dayIndex;
  final int mealSlotIndex;
  final int dishId;
}

class CopiedMealPlan {
  const CopiedMealPlan({required this.plan, required this.plannedMeals});

  final MealPlan plan;
  final List<CopiedPlannedMeal> plannedMeals;
}

DateTime mealPlanDateOnly(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

DateTime defaultCopyStartDate(MealPlan source) {
  final start = source.startDate;
  if (start == null) {
    throw ArgumentError.value(
      source.startDate,
      'source.startDate',
      'Source meal plan must have a start date.',
    );
  }
  return DateTime(start.year, start.month, start.day + source.durationDays);
}

List<AppMessage> validateMealPlanCopy({
  required MealPlan source,
  required DateTime? newStartDate,
}) {
  return validateMealPlan(
    MealPlan(
      startDate: newStartDate == null ? null : mealPlanDateOnly(newStartDate),
      durationDays: source.durationDays,
      householdServings: source.householdServings,
      mealSlots: source.mealSlots,
    ),
  );
}

CopiedMealPlan buildCopiedMealPlan({
  required MealPlan source,
  required DateTime newStartDate,
}) {
  final slots = <MealSlot>[];
  final slotIndexById = <int, int>{};
  for (var index = 0; index < source.mealSlots.length; index++) {
    final slot = source.mealSlots[index];
    final slotId = slot.id;
    if (slotId != null) {
      slotIndexById[slotId] = index;
    }
    slots.add(MealSlot(name: slot.name.trim(), sortOrder: index));
  }

  final plannedMeals = <CopiedPlannedMeal>[];
  for (final meal in source.plannedMeals) {
    if (meal.dayIndex < 0 || meal.dayIndex >= source.durationDays) continue;
    final slotIndex = slotIndexById[meal.mealSlotId];
    if (slotIndex == null) continue;
    plannedMeals.add(
      CopiedPlannedMeal(
        dayIndex: meal.dayIndex,
        mealSlotIndex: slotIndex,
        dishId: meal.dishId,
      ),
    );
  }

  return CopiedMealPlan(
    plan: MealPlan(
      startDate: mealPlanDateOnly(newStartDate),
      durationDays: source.durationDays,
      householdServings: source.householdServings,
      mealSlots: slots,
    ),
    plannedMeals: plannedMeals,
  );
}

List<AppMessage> validateMealPlanExtension({
  required MealPlan source,
  required int extensionDays,
}) {
  final errors = <AppMessage>[];
  if (extensionDays < 7) {
    errors.add(
      const AppMessage(AppMessageCode.mealPlanExtensionMinimumDays),
    );
  }
  final extendedPlan = MealPlan(
    startDate: source.startDate,
    durationDays: source.durationDays + extensionDays,
    householdServings: source.householdServings,
    mealSlots: source.mealSlots,
  );
  errors.addAll(validateMealPlan(extendedPlan));
  return errors;
}

List<int> allowedMealPlanExtensionTargets(MealPlan source) {
  if (!supportedMealPlanDurations.contains(source.durationDays)) {
    return const [];
  }
  return supportedMealPlanDurations
      .where((target) => target - source.durationDays >= 7)
      .toList();
}

MealPlan buildExtendedMealPlan(MealPlan source, {required int extensionDays}) {
  return MealPlan(
    id: source.id,
    startDate:
        source.startDate == null ? null : mealPlanDateOnly(source.startDate!),
    durationDays: source.durationDays + extensionDays,
    householdServings: source.householdServings,
    isActive: source.isActive,
    mealSlots: source.mealSlots,
    plannedMeals: source.plannedMeals,
  );
}
