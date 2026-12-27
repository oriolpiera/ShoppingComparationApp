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
  })  : _productItemRepository = productItemRepository,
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

    final prefill =
        await _pricePrefillService.tryGetPricePrefillByBarcode(barcode);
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

    if (prefill.price == item.price) {
      return const ProductItemExternalPriceResult.alreadyCurrent();
    }

    final quantity = item.quantity;
    final updatedItem = ProductItem(
      name: item.name,
      isActive: item.isActive,
      productFamilyId: item.productFamilyId,
      supermarketId: item.supermarketId,
      price: prefill.price,
      quantity: quantity,
      unitType: item.unitType,
      pricePerQuantity: quantity == 0 ? 0 : prefill.price / quantity,
      dateAdded: DateTime.now(),
      isCurrentPrice: true,
      barcode: item.barcode,
      packageQuantityAmount: item.packageQuantityAmount,
      packageQuantityUnit: item.packageQuantityUnit,
      normalizedMeasurementUnit: item.normalizedMeasurementUnit,
    );

    if (isCancelled?.call() ?? false) {
      return const ProductItemExternalPriceResult.cancelled();
    }
    await _productItemRepository.saveProductItem(updatedItem);
    return const ProductItemExternalPriceResult.created();
  }
}
