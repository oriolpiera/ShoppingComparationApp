import '../../../../core/localization/app_message.dart';
import '../../../../core/normalization/unit_normalization.dart';
import '../../../../core/validation/family_semantics.dart';
import '../../../persistence/domain/entities/product_family.dart';

AppMessage? validateItemForFamily({
  required ProductFamily family,
  required double quantity,
  required String unitType,
}) {
  final shoppingUnit =
      family.shoppingUnit ?? inferShoppingUnitFromUnitType(unitType);
  final purchaseMode =
      family.purchaseMode ?? inferPurchaseModeFromUnitType(unitType);

  return validateItemSemantics(
    shoppingUnit: shoppingUnit,
    purchaseMode: purchaseMode,
    packageQuantityAmount: quantity,
    packageQuantityUnit: unitType,
  );
}
