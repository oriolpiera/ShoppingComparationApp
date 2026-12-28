import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/home/application/product_item_external_price_controller.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_item_repository.dart';
import 'package:shopping_comparation_app/features/products/data/open_prices_price_prefill_service.dart';
import 'package:shopping_comparation_app/features/products/domain/open_prices_price_validation.dart';

void main() {
  test(
    'creates new current local price from matching Open Prices observation',
    () async {
      final repository = _FakeProductItemRepository();
      final controller = ProductItemExternalPriceController(
        productItemRepository: repository,
        pricePrefillService: _service(
          '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
        ),
      );

      final result = await controller.fetchAndCreateLocalPrice(
        item: _item(),
        supermarketName: 'Mercadona',
        userCountryCode: 'ES',
      );

      expect(result.outcome, ProductItemExternalPriceOutcome.created);
      final saved = repository.savedItem!;
      expect(saved.id, isNull);
      expect(saved.price, 2.49);
      expect(saved.pricePerQuantity, 2.49);
      expect(saved.quantity, 1);
      expect(saved.unitType, 'L');
      expect(saved.barcode, 'X1');
      expect(saved.isCurrentPrice, isTrue);
    },
  );

  test('returns noPriceFound when Open Prices has no valid price', () async {
    final repository = _FakeProductItemRepository();
    final controller = ProductItemExternalPriceController(
      productItemRepository: repository,
      pricePrefillService: _service('{"items":[]}'),
    );

    final result = await controller.fetchAndCreateLocalPrice(
      item: _item(),
      supermarketName: 'Mercadona',
      userCountryCode: 'ES',
    );

    expect(result.outcome, ProductItemExternalPriceOutcome.noPriceFound);
    expect(repository.savedItem, isNull);
  });

  test('rejects price from another supermarket', () async {
    final repository = _FakeProductItemRepository();
    final controller = ProductItemExternalPriceController(
      productItemRepository: repository,
      pricePrefillService: _service(
        '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Carrefour","osm_address_country_code":"ES"}}]}',
      ),
    );

    final result = await controller.fetchAndCreateLocalPrice(
      item: _item(),
      supermarketName: 'Mercadona',
      userCountryCode: 'ES',
    );

    expect(result.outcome, ProductItemExternalPriceOutcome.rejected);
    expect(
      result.validationFailure?.issue,
      OpenPricesPriceValidationIssue.storeMismatch,
    );
    expect(repository.savedItem, isNull);
  });

  test('returns alreadyCurrent when price is unchanged', () async {
    final repository = _FakeProductItemRepository();
    final controller = ProductItemExternalPriceController(
      productItemRepository: repository,
      pricePrefillService: _service(
        '{"items":[{"price":1.5,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
      ),
    );

    final result = await controller.fetchAndCreateLocalPrice(
      item: _item(),
      supermarketName: 'Mercadona',
      userCountryCode: 'ES',
    );

    expect(result.outcome, ProductItemExternalPriceOutcome.alreadyCurrent);
    expect(repository.savedItem, isNull);
  });

  test(
    'creates new current price from historical row matching its own price',
    () async {
      final repository = _FakeProductItemRepository(
        currentItems: [_item(id: 20, price: 3)],
      );
      final controller = ProductItemExternalPriceController(
        productItemRepository: repository,
        pricePrefillService: _service(
          '{"items":[{"price":2.0,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
        ),
      );

      final result = await controller.fetchAndCreateLocalPrice(
        item: _item(id: 10, price: 2, isCurrentPrice: false),
        supermarketName: 'Mercadona',
        userCountryCode: 'ES',
      );

      expect(result.outcome, ProductItemExternalPriceOutcome.created);
      expect(repository.savedItem, isNotNull);
      expect(repository.savedItem!.price, 2);
      expect(repository.savedItem!.isCurrentPrice, isTrue);
    },
  );

  test(
    'returns alreadyCurrent when historical row fetch matches current price',
    () async {
      final repository = _FakeProductItemRepository(
        currentItems: [_item(id: 20, price: 3)],
      );
      final controller = ProductItemExternalPriceController(
        productItemRepository: repository,
        pricePrefillService: _service(
          '{"items":[{"price":3.0,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
        ),
      );

      final result = await controller.fetchAndCreateLocalPrice(
        item: _item(id: 10, price: 2, isCurrentPrice: false),
        supermarketName: 'Mercadona',
        userCountryCode: 'ES',
      );

      expect(result.outcome, ProductItemExternalPriceOutcome.alreadyCurrent);
      expect(repository.savedItem, isNull);
    },
  );

  test('does not save when cancelled while fetching price', () async {
    final repository = _FakeProductItemRepository();
    final response = Completer<String>();
    final controller = ProductItemExternalPriceController(
      productItemRepository: repository,
      pricePrefillService: OpenPricesPricePrefillService(
        getRequest: (_) => response.future,
      ),
    );
    var cancelled = false;

    final resultFuture = controller.fetchAndCreateLocalPrice(
      item: _item(),
      supermarketName: 'Mercadona',
      userCountryCode: 'ES',
      isCancelled: () => cancelled,
    );
    cancelled = true;
    response.complete(
      '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
    );
    final result = await resultFuture;

    expect(result.outcome, ProductItemExternalPriceOutcome.cancelled);
    expect(repository.savedItem, isNull);
  });

  test('returns noPriceFound when item has no barcode', () async {
    final repository = _FakeProductItemRepository();
    final controller = ProductItemExternalPriceController(
      productItemRepository: repository,
      pricePrefillService: _service('{"items":[]}'),
    );

    final result = await controller.fetchAndCreateLocalPrice(
      item: _item(barcode: null),
      supermarketName: 'Mercadona',
      userCountryCode: 'ES',
    );

    expect(result.outcome, ProductItemExternalPriceOutcome.noPriceFound);
    expect(repository.savedItem, isNull);
  });
}

ProductItem _item({
  int id = 10,
  String? barcode = 'X1',
  double price = 1.5,
  bool isCurrentPrice = true,
}) {
  return ProductItem(
    id: id,
    name: 'Milk 1L',
    isActive: true,
    productFamilyId: 1,
    supermarketId: 1,
    price: price,
    quantity: 1,
    unitType: 'L',
    pricePerQuantity: price,
    dateAdded: DateTime(2026, 1, 1),
    isCurrentPrice: isCurrentPrice,
    barcode: barcode,
    packageQuantityAmount: 1,
    packageQuantityUnit: 'L',
    normalizedMeasurementUnit: 'l',
  );
}

OpenPricesPricePrefillService _service(String body) {
  return OpenPricesPricePrefillService(getRequest: (_) async => body);
}

class _FakeProductItemRepository implements ProductItemRepository {
  _FakeProductItemRepository({this.currentItems = const []});

  final List<ProductItem> currentItems;
  ProductItem? savedItem;

  @override
  Future<int> saveProductItem(ProductItem item) async {
    savedItem = item;
    return 11;
  }

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async => List<ProductItem>.of(currentItems);

  @override
  Future<int> saveQuickProductItem({
    required String productName,
    required int familyId,
    required int supermarketId,
    required double price,
    required double quantity,
    required String unitType,
    String? purchaseMode,
    String? barcode,
  }) async => 1;
}
