import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/home/presentation/pages/product_item_details_page.dart';
import 'package:shopping_comparation_app/features/home/presentation/product_family_details_action.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_item_repository.dart';
import 'package:shopping_comparation_app/features/products/data/open_prices_price_prefill_service.dart';

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  testWidgets('details button creates local price from Open Prices directly', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue =
        const Locale('ca', 'ES');
    final repository = _FakeProductItemRepository();
    final service = _priceService(
      '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
    );
    ProductItemDetailsAction? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductItemDetailsPage(
                        item: _item(),
                        familyName: 'Milk',
                        supermarketName: 'Mercadona',
                        formattedDateAdded: '01/01/2026 10:00',
                        productItemRepository: repository,
                        pricePrefillService: service,
                      ),
                    ),
                  );
                },
                child: const Text('Open details'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();

    expect(result, ProductItemDetailsAction.priceUpdated);
    expect(find.text('Product details'), findsNothing);
    expect(repository.savedItem, isNotNull);
    final saved = repository.savedItem!;
    expect(saved.id, isNull);
    expect(saved.price, 2.49);
    expect(saved.name, 'Milk 1L');
    expect(saved.productFamilyId, 1);
    expect(saved.supermarketId, 1);
    expect(saved.quantity, 1);
    expect(saved.unitType, 'L');
    expect(saved.barcode, 'X1');
    expect(saved.isCurrentPrice, isTrue);
    expect(saved.pricePerQuantity, 2.49);
    expect(find.text('New current price registered.'), findsOneWidget);
  });

  testWidgets('details button shows message when Open Prices has no price', (
    tester,
  ) async {
    final repository = _FakeProductItemRepository();
    final service = _priceService('{"items":[]}');

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemDetailsPage(
          item: _item(),
          familyName: 'Milk',
          supermarketName: 'Mercadona',
          formattedDateAdded: '01/01/2026 10:00',
          productItemRepository: repository,
          pricePrefillService: service,
        ),
      ),
    );

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();

    expect(repository.savedItem, isNull);
    expect(find.text('No OpenPrices price found.'), findsOneWidget);
    expect(find.text('Product details'), findsOneWidget);
  });

  testWidgets('details button rejects price from another supermarket', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue =
        const Locale('ca', 'ES');
    final repository = _FakeProductItemRepository();
    final service = _priceService(
      '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Carrefour","osm_address_country_code":"ES"}}]}',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemDetailsPage(
          item: _item(),
          familyName: 'Milk',
          supermarketName: 'Mercadona',
          formattedDateAdded: '01/01/2026 10:00',
          productItemRepository: repository,
          pricePrefillService: service,
        ),
      ),
    );

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();

    expect(repository.savedItem, isNull);
    expect(find.textContaining('another supermarket'), findsOneWidget);
  });

  testWidgets('details button shows message when saving price fails', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue =
        const Locale('ca', 'ES');
    final repository = _FakeProductItemRepository(throwOnSave: true);
    final service = _priceService(
      '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemDetailsPage(
          item: _item(),
          familyName: 'Milk',
          supermarketName: 'Mercadona',
          formattedDateAdded: '01/01/2026 10:00',
          productItemRepository: repository,
          pricePrefillService: service,
        ),
      ),
    );

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save the OpenPrices price.'),
      findsOneWidget,
    );
    expect(find.text('Product details'), findsOneWidget);
  });

  testWidgets('closing details page cancels pending price save', (
    tester,
  ) async {
    final repository = _FakeProductItemRepository();
    final response = Completer<String>();
    final service = OpenPricesPricePrefillService(
      getRequest: (_) => response.future,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductItemDetailsPage(
                        item: _item(),
                        familyName: 'Milk',
                        supermarketName: 'Mercadona',
                        formattedDateAdded: '01/01/2026 10:00',
                        productItemRepository: repository,
                        pricePrefillService: service,
                      ),
                    ),
                  );
                },
                child: const Text('Open details'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    response.complete(
      '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona"}}]}',
    );
    await tester.pumpAndSettle();

    expect(repository.savedItem, isNull);
    expect(find.text('Open details'), findsOneWidget);
  });

  testWidgets('details actions are disabled while fetching a price', (
    tester,
  ) async {
    final repository = _FakeProductItemRepository();
    final response = Completer<String>();
    final service = OpenPricesPricePrefillService(
      getRequest: (_) => response.future,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemDetailsPage(
          item: _item(),
          familyName: 'Milk',
          supermarketName: 'Mercadona',
          formattedDateAdded: '01/01/2026 10:00',
          productItemRepository: repository,
          pricePrefillService: service,
        ),
      ),
    );

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pump();

    final editButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.edit_outlined),
    );
    final deleteButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Delete'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(editButton.onPressed, isNull);
    expect(deleteButton.onPressed, isNull);

    response.complete('{"items":[]}');
    await tester.pumpAndSettle();

    expect(find.text('No OpenPrices price found.'), findsOneWidget);
  });

  testWidgets('details button is hidden when item has no barcode', (
    tester,
  ) async {
    final repository = _FakeProductItemRepository();
    final service = _priceService('{"items":[]}');

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemDetailsPage(
          item: _item(barcode: null),
          familyName: 'Milk',
          supermarketName: 'Mercadona',
          formattedDateAdded: '01/01/2026 10:00',
          productItemRepository: repository,
          pricePrefillService: service,
        ),
      ),
    );

    expect(find.text('Get price from OpenPrices'), findsNothing);
  });
}

ProductItem _item({String? barcode = 'X1'}) {
  return ProductItem(
    id: 10,
    name: 'Milk 1L',
    isActive: true,
    productFamilyId: 1,
    supermarketId: 1,
    price: 1.5,
    quantity: 1,
    unitType: 'L',
    pricePerQuantity: 1.5,
    dateAdded: DateTime(2026, 1, 1),
    isCurrentPrice: true,
    barcode: barcode,
    packageQuantityAmount: 1,
    packageQuantityUnit: 'L',
    normalizedMeasurementUnit: 'l',
  );
}

OpenPricesPricePrefillService _priceService(String body) {
  return OpenPricesPricePrefillService(getRequest: (_) async => body);
}

class _FakeProductItemRepository implements ProductItemRepository {
  _FakeProductItemRepository({this.throwOnSave = false});

  final bool throwOnSave;
  ProductItem? savedItem;

  @override
  Future<int> saveProductItem(ProductItem item) async {
    if (throwOnSave) {
      throw StateError('save failed');
    }
    savedItem = item;
    return 11;
  }

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async =>
      [];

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
  }) async =>
      1;
}
