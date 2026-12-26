class ShoppingListEntry {
  final int? id;
  final int productFamilyId;
  final int quantity;

  const ShoppingListEntry({
    this.id,
    required this.productFamilyId,
    required this.quantity,
  });
}

class ShoppingNeedIncrement {
  const ShoppingNeedIncrement({
    required this.productFamilyId,
    required this.quantity,
  });

  final int productFamilyId;
  final int quantity;
}
