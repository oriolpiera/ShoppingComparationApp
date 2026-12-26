class MealSlot {
  const MealSlot({
    this.id,
    required this.name,
    this.sortOrder = 0,
  });

  final int? id;
  final String name;
  final int sortOrder;
}

const defaultMealSlotNames = ['Lunch', 'Dinner'];
