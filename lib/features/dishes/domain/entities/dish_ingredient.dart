class DishIngredient {
  const DishIngredient({
    this.id,
    required this.productFamilyId,
    required this.quantity,
  });

  final int? id;
  final int productFamilyId;
  final double quantity;
}
