import '../localization/app_message.dart';
import '../normalization/unit_normalization.dart';

bool areShoppingUnitAndUnitTypeCompatible({
  required String shoppingUnit,
  required String unitType,
}) {
  final canonicalShoppingUnit = normalizeShoppingUnitForStorage(shoppingUnit);
  final canonicalUnitType = normalizeUnitTypeForComparison(unitType);

  return switch (canonicalShoppingUnit) {
    'kilogram' => canonicalUnitType == 'kg' || canonicalUnitType == 'g',
    'liter' => canonicalUnitType == 'l' || canonicalUnitType == 'ml',
    'piece' => canonicalUnitType == 'unit',
    _ => false,
  };
}

AppMessage? validateFamilySemantics({
  required String shoppingUnit,
  required String purchaseMode,
}) {
  final canonicalShoppingUnit = normalizeShoppingUnitForStorage(shoppingUnit);
  final canonicalPurchaseMode = normalizePurchaseModeForStorage(purchaseMode);

  if (canonicalPurchaseMode == 'weighted' && canonicalShoppingUnit == 'piece') {
    return const AppMessage(
      AppMessageCode.weightedModeIncompatibleWithPieceUnit,
    );
  }

  if (canonicalPurchaseMode == 'piece' && canonicalShoppingUnit != 'piece') {
    return const AppMessage(AppMessageCode.pieceModeRequiresPieceUnit);
  }

  return null;
}

AppMessage? validateItemSemantics({
  required String shoppingUnit,
  required String purchaseMode,
  required double packageQuantityAmount,
  required String packageQuantityUnit,
}) {
  final familyError = validateFamilySemantics(
    shoppingUnit: shoppingUnit,
    purchaseMode: purchaseMode,
  );
  if (familyError != null) return familyError;

  if (packageQuantityAmount <= 0) {
    return const AppMessage(AppMessageCode.packageQuantityPositive);
  }

  if (!areShoppingUnitAndUnitTypeCompatible(
    shoppingUnit: shoppingUnit,
    unitType: packageQuantityUnit,
  )) {
    return const AppMessage(
      AppMessageCode.shoppingUnitIncompatibleWithPackageUnit,
    );
  }

  return null;
}
