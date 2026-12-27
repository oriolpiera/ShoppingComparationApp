import '../../../l10n/l10n.dart';

String formatDishQuantity(double quantity) {
  if (quantity == quantity.truncateToDouble()) {
    return quantity.toInt().toString();
  }
  return quantity.toString();
}

String formatShoppingUnitLabel(String? shoppingUnit, AppLocalizations l10n) {
  switch (shoppingUnit?.trim().toLowerCase()) {
    case 'kg':
    case 'kilogram':
      return 'kg';
    case 'l':
    case 'liter':
      return 'L';
    case 'piece':
      return l10n.piece;
    case 'unit':
      return l10n.unit;
    default:
      final trimmed = shoppingUnit?.trim();
      return trimmed == null || trimmed.isEmpty ? l10n.unit : trimmed;
  }
}
