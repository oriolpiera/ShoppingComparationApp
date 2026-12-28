import '../../persistence/domain/entities/product_item.dart';
import '../../persistence/domain/repositories/product_item_repository.dart';
import '../../products/data/open_prices_price_prefill_service.dart';
import '../../products/domain/open_prices_price_validation.dart';

enum ProductItemExternalPriceOutcome {
  created,
  alreadyCurrent,
  noPriceFound,
  rejected,
  cancelled,
}

class ProductItemExternalPriceResult {
  const ProductItemExternalPriceResult._(
    this.outcome, {
    this.validationFailure,
  });

  const ProductItemExternalPriceResult.created()
    : this._(ProductItemExternalPriceOutcome.created);

  const ProductItemExternalPriceResult.alreadyCurrent()
    : this._(ProductItemExternalPriceOutcome.alreadyCurrent);

  const ProductItemExternalPriceResult.noPriceFound()
    : this._(ProductItemExternalPriceOutcome.noPriceFound);

  const ProductItemExternalPriceResult.rejected(
    OpenPricesPriceValidationFailure failure,
  ) : this._(
        ProductItemExternalPriceOutcome.rejected,
        validationFailure: failure,
      );

  const ProductItemExternalPriceResult.cancelled()
    : this._(ProductItemExternalPriceOutcome.cancelled);

  final ProductItemExternalPriceOutcome outcome;
  final OpenPricesPriceValidationFailure? validationFailure;
}

class ProductItemExternalPriceController {
  ProductItemExternalPriceController({
    required ProductItemRepository productItemRepository,
    required OpenPricesPricePrefillService pricePrefillService,
  }) : _productItemRepository = productItemRepository,
       _pricePrefillService = pricePrefillService;

  final ProductItemRepository _productItemRepository;
  final OpenPricesPricePrefillService _pricePrefillService;

  Future<ProductItemExternalPriceResult> fetchAndCreateLocalPrice({
    required ProductItem item,
    required String supermarketName,
    required String? userCountryCode,
    bool Function()? isCancelled,
  }) async {
    final barcode = item.barcode?.trim();
    if (barcode == null || barcode.isEmpty) {
      return const ProductItemExternalPriceResult.noPriceFound();
    }

    final prefill = await _pricePrefillService.tryGetPricePrefillByBarcode(
      barcode,
    );
    if (isCancelled?.call() ?? false) {
      return const ProductItemExternalPriceResult.cancelled();
    }
    if (prefill == null || prefill.price <= 0) {
      return const ProductItemExternalPriceResult.noPriceFound();
    }

    final failure = validateOpenPricesPrice(
      priceStoreName: prefill.storeName,
      priceCountryCode: prefill.countryCode,
      userCountryCode: userCountryCode,
      expectedSupermarketNames: [supermarketName],
    );
    if (failure != null) {
      return ProductItemExternalPriceResult.rejected(failure);
    }

    final currentItem = item.isCurrentPrice
        ? item
        : await _findCurrentItem(item);
    if (isCancelled?.call() ?? false) {
      return const ProductItemExternalPriceResult.cancelled();
    }

    final referenceItem = currentItem ?? item;
    if (prefill.price == referenceItem.price) {
      return const ProductItemExternalPriceResult.alreadyCurrent();
    }

    final quantity = referenceItem.quantity;
    final updatedItem = ProductItem(
      name: referenceItem.name,
      isActive: referenceItem.isActive,
      productFamilyId: referenceItem.productFamilyId,
      supermarketId: referenceItem.supermarketId,
      price: prefill.price,
      quantity: quantity,
      unitType: referenceItem.unitType,
      pricePerQuantity: quantity == 0 ? 0 : prefill.price / quantity,
      dateAdded: DateTime.now(),
      isCurrentPrice: true,
      barcode: referenceItem.barcode,
      packageQuantityAmount: referenceItem.packageQuantityAmount,
      packageQuantityUnit: referenceItem.packageQuantityUnit,
      normalizedMeasurementUnit: referenceItem.normalizedMeasurementUnit,
    );

    if (isCancelled?.call() ?? false) {
      return const ProductItemExternalPriceResult.cancelled();
    }
    await _productItemRepository.saveProductItem(updatedItem);
    return const ProductItemExternalPriceResult.created();
  }

  Future<ProductItem?> _findCurrentItem(ProductItem item) async {
    final barcode = item.barcode?.trim();
    if (barcode == null || barcode.isEmpty) return null;

    final currentItems = await _productItemRepository.getProductItems(
      productFamilyId: item.productFamilyId,
      supermarketId: item.supermarketId,
      onlyCurrentPrice: true,
    );
    for (final current in currentItems) {
      if (current.isCurrentPrice &&
          current.barcode?.trim() == barcode &&
          current.productFamilyId == item.productFamilyId &&
          current.supermarketId == item.supermarketId) {
        return current;
      }
    }
    return null;
  }
}
