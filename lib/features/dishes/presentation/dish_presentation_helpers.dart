String formatDishQuantity(double quantity) {
  if (quantity == quantity.truncateToDouble()) {
    return quantity.toInt().toString();
  }
  return quantity.toString();
}

String formatShoppingUnitLabel(String? shoppingUnit) {
  switch (shoppingUnit?.trim().toLowerCase()) {
    case 'kg':
    case 'kilogram':
      return 'kg';
    case 'l':
    case 'liter':
      return 'L';
    case 'piece':
    case 'unit':
      return 'piece';
    default:
      final trimmed = shoppingUnit?.trim();
      return trimmed == null || trimmed.isEmpty ? 'unit' : trimmed;
  }
}
