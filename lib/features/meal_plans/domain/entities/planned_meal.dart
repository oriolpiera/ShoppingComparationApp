class PlannedMeal {
  const PlannedMeal({
    this.id,
    required this.dayIndex,
    required this.mealSlotId,
    required this.dishId,
  });

  final int? id;
  final int dayIndex;
  final int mealSlotId;
  final int dishId;
}
