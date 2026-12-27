import '../../../core/localization/app_message.dart';
import '../../../core/normalization/unit_normalization.dart';
import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/entities/product_item.dart';
import '../../persistence/domain/entities/supermarket.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';
import '../../persistence/domain/repositories/product_item_repository.dart';
import '../domain/validation/product_item_validation.dart';
import 'family_lookup.dart';

class ProductItemCaptureDefaults {
  const ProductItemCaptureDefaults({
    required this.name,
    required this.familyName,
    required this.priceText,
    required this.quantityText,
    required this.unitType,
    required this.supermarketId,
    required this.isFreshCapture,
  });

  final String name;
  final String familyName;
  final String priceText;
  final String quantityText;
  final String unitType;
  final int supermarketId;
  final bool isFreshCapture;
}

class ProductItemCaptureSubmission {
  const ProductItemCaptureSubmission({
    required this.name,
    required this.familyName,
    required this.priceText,
    required this.quantityText,
    required this.unitType,
    required this.supermarketId,
    this.isFreshCapture = false,
  });

  final String name;
  final String familyName;
  final String priceText;
  final String quantityText;
  final String unitType;
  final int supermarketId;
  final bool isFreshCapture;
}

enum ProductItemCaptureOutcome {
  saved,
  invalidInput,
  validationFailed,
}

class ProductItemCaptureResult {
  const ProductItemCaptureResult._(this.outcome, {this.message});

  const ProductItemCaptureResult.saved()
      : this._(ProductItemCaptureOutcome.saved);

  const ProductItemCaptureResult.invalidInput()
      : this._(ProductItemCaptureOutcome.invalidInput);

  const ProductItemCaptureResult.validationFailed(AppMessage message)
      : this._(
          ProductItemCaptureOutcome.validationFailed,
          message: message,
        );

  final ProductItemCaptureOutcome outcome;
  final AppMessage? message;
}

class ProductItemCaptureModule {
  ProductItemCaptureModule({
    required ProductItemRepository productItemRepository,
    required ProductFamilyRepository productFamilyRepository,
  })  : _productItemRepository = productItemRepository,
        _productFamilyRepository = productFamilyRepository;

  final ProductItemRepository _productItemRepository;
  final ProductFamilyRepository _productFamilyRepository;

  ProductItemCaptureDefaults? buildDefaults({
    required ProductItem? item,
    required List<ProductFamily> families,
    required List<Supermarket> supermarkets,
    int? lastUsedSupermarketId,
    bool defaultFreshCapture = false,
  }) {
    if (supermarkets.isEmpty) {
      return null;
    }

    final familyById = {
      for (final family in families)
        if (family.id != null) family.id!: family,
    };
    final activeMarketIds =
        supermarkets.where((s) => s.id != null).map((s) => s.id!).toSet();
    final fallbackMarketId = supermarkets.first.id!;
    final supermarketId = item?.supermarketId ??
        ((lastUsedSupermarketId != null &&
                activeMarketIds.contains(lastUsedSupermarketId))
            ? lastUsedSupermarketId
            : fallbackMarketId);

    return ProductItemCaptureDefaults(
      name: item?.name ?? '',
      familyName:
          item == null ? '' : (familyById[item.productFamilyId]?.name ?? ''),
      priceText: item == null ? '' : item.price.toString(),
      quantityText: item == null ? '' : item.quantity.toString(),
      unitType: normalizeUnitTypeForDisplay(item?.unitType ?? 'kg'),
      supermarketId: supermarketId,
      isFreshCapture: item == null && defaultFreshCapture,
    );
  }

  Future<ProductItemCaptureResult> save({
    required ProductItem? item,
    required ProductItemCaptureSubmission submission,
  }) async {
    final name = submission.name.trim();
    final familyName = submission.familyName.trim();
    final price = double.tryParse(submission.priceText.trim());
    final quantity = double.tryParse(submission.quantityText.trim());
    if (name.isEmpty ||
        familyName.isEmpty ||
        price == null ||
        !price.isFinite ||
        price <= 0 ||
        quantity == null ||
        !quantity.isFinite ||
        quantity <= 0) {
      return const ProductItemCaptureResult.invalidInput();
    }

    final refreshedFamilies =
        await _productFamilyRepository.getProductFamilies(onlyActive: true);
    final existingFamily = findExistingFamilyByName(
      families: refreshedFamilies,
      familyName: familyName,
    );
    final selectedFamily = existingFamily ?? ProductFamily(name: familyName);
    final familyError = validateItemForFamily(
      family: selectedFamily,
      quantity: quantity,
      unitType: submission.unitType,
    );
    if (familyError != null) {
      return ProductItemCaptureResult.validationFailed(familyError);
    }

    final storedUnitType = normalizeUnitTypeForStorage(submission.unitType);

    if (item == null) {
      final capturePurchaseMode = submission.isFreshCapture
          ? (normalizeUnitTypeForComparison(storedUnitType) == 'unit'
              ? 'piece'
              : 'weighted')
          : null;
      final familyId = existingFamily?.id ??
          await _productFamilyRepository
              .resolveProductFamilyIdByName(familyName);
      await _productItemRepository.saveQuickProductItem(
        productName: name,
        familyId: familyId,
        supermarketId: submission.supermarketId,
        price: price,
        quantity: quantity,
        unitType: storedUnitType,
        purchaseMode: capturePurchaseMode,
      );
    } else {
      final resolvedFamilyId = existingFamily?.id ??
          await _productFamilyRepository
              .resolveProductFamilyIdByName(familyName);
      await _productItemRepository.saveProductItem(
        ProductItem(
          id: item.id,
          name: name,
          isActive: item.isActive,
          productFamilyId: resolvedFamilyId,
          supermarketId: submission.supermarketId,
          price: price,
          quantity: quantity,
          unitType: storedUnitType,
          pricePerQuantity: quantity == 0 ? 0 : price / quantity,
          packageQuantityAmount: quantity,
          packageQuantityUnit: storedUnitType,
          normalizedMeasurementUnit:
              normalizeUnitTypeForComparison(storedUnitType),
          dateAdded: item.dateAdded,
          isCurrentPrice: true,
          barcode: item.barcode,
        ),
      );
    }

    return const ProductItemCaptureResult.saved();
  }
}
