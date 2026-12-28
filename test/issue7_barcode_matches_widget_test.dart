import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/home/presentation/pages/product_items_page.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/barcode_match_result.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/catalog_product.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/price_record.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/scanned_price_registration_result.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/price_record_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_item_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/supermarket_repository.dart';
import 'package:shopping_comparation_app/features/products/data/open_food_facts_name_prefill_service.dart';
import 'package:shopping_comparation_app/features/products/data/open_prices_price_prefill_service.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/supermarket.dart';

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  testWidgets('scan flow no-match offers Create Product Item and Re-scan', (
    tester,
  ) async {
    final repository = _FakeRepo();

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    expect(find.text('Create Product Item'), findsOneWidget);
    expect(find.text('Re-scan'), findsAtLeastNWidgets(1));
  });

  testWidgets(
    'scan flow no-match shows OFF card with product info from Open Food Facts',
    (tester) async {
      final repository = _FakeRepo();
      final prefillService = OpenFoodFactsNamePrefillService(
        getRequest: (_) async =>
            '{"status":1,"product":{"product_name":"Greek Yogurt 500 g","brands":"Acme","quantity":"500 g"}}',
      );
      final pricePrefillService = OpenPricesPricePrefillService(
        getRequest: (_) async =>
            '{"items":[{"price":0.99,"currency":"EUR","date":"2026-04-07","location":{"osm_display_name":"Olot","osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProductItemsPage(
            productItemRepository: repository,
            productFamilyRepository: repository,
            supermarketRepository: repository,
            priceRecordRepository: repository,
            namePrefillService: prefillService,
            pricePrefillService: pricePrefillService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tag));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Barcode'),
        'X-NEW',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();

      // OFF card shows all product info
      expect(find.text('Open Food Facts found:'), findsOneWidget);
      expect(find.text('Greek Yogurt 500 g'), findsOneWidget);
      expect(find.text('Acme'), findsOneWidget);
      expect(find.text('0.5 kg'), findsOneWidget);
      expect(find.text('Greek Yogurt'), findsOneWidget);
      expect(find.textContaining('€0.99'), findsOneWidget);

      // No generic message when OFF data exists
      expect(
        find.text('No current active Product Items for this barcode.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'scan flow generic message when OFF not found even with OpenPrices price',
    (tester) async {
      final repository = _FakeRepo();
      // OFF returns status:0 — product not found, all OFF fields null
      final prefillService = OpenFoodFactsNamePrefillService(
        getRequest: (_) async => '{"status":0}',
      );
      // OpenPrices still has a price
      final pricePrefillService = OpenPricesPricePrefillService(
        getRequest: (_) async =>
            '{"items":[{"price":2.49,"currency":"EUR","date":"2026-04-07","location":{"osm_display_name":"Barcelona"}}]}',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProductItemsPage(
            productItemRepository: repository,
            productFamilyRepository: repository,
            supermarketRepository: repository,
            priceRecordRepository: repository,
            namePrefillService: prefillService,
            pricePrefillService: pricePrefillService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tag));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Barcode'),
        'X-UNKNOWN',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();

      // Generic message — no card
      expect(
        find.text('No current active Product Items for this barcode.'),
        findsOneWidget,
      );
      expect(find.text('Open Food Facts found:'), findsNothing);

      // Form still pre-fills the price from OpenPrices
      await tester
          .tap(find.widgetWithText(FilledButton, 'Create Product Item'));
      await tester.pumpAndSettle();

      expect(find.text('2.49'), findsOneWidget);
    },
  );

  testWidgets('scan flow no-match pre-fills name from Open Food Facts', (
    tester,
  ) async {
    final repository = _FakeRepo();
    final prefillService = OpenFoodFactsNamePrefillService(
      getRequest: (_) async =>
          '{"status":1,"product":{"product_name":"Greek Yogurt 500 g","brands":"Acme","quantity":"500 g"}}',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    // Card shows OFF data before Create
    expect(find.text('Greek Yogurt 500 g'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    // Form pre-fills: text now appears in both card and form EditableText
    expect(find.widgetWithText(TextField, 'Name'), findsOneWidget);
    expect(find.text('Greek Yogurt 500 g'), findsWidgets);
    expect(find.text('Greek Yogurt'), findsWidgets);
    expect(
      find.textContaining(
        'Suggested from Open Food Facts. Please confirm or edit.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Suggestions from 3 chars'), findsOneWidget);
    // Quantity shows as "0.5" only in form EditableText (card shows "0.5 kg")
    expect(find.text('0.5'), findsOneWidget);
  });

  testWidgets('scan flow no-match pre-fills price from Open Prices', (
    tester,
  ) async {
    final repository = _FakeRepo();
    final prefillService = OpenFoodFactsNamePrefillService(
      getRequest: (_) async =>
          '{"status":1,"product":{"product_name":"Greek Yogurt 500 g","brands":"Acme","quantity":"500 g"}}',
    );
    final pricePrefillService = OpenPricesPricePrefillService(
      getRequest: (_) async =>
          '{"items":[{"price":0.99,"currency":"EUR","date":"2026-04-07","location":{"osm_display_name":"Olot"}}]}',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
          pricePrefillService: pricePrefillService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    expect(find.text('0.99'), findsOneWidget);
  });

  testWidgets('creation sheet button fetches price from Open Prices on demand',
      (
    tester,
  ) async {
    final repository = _FakeRepo();
    var priceCalls = 0;
    final prefillService = OpenFoodFactsNamePrefillService(
      getRequest: (_) async => '{"status":0}',
    );
    final pricePrefillService = OpenPricesPricePrefillService(
      getRequest: (_) async {
        priceCalls += 1;
        if (priceCalls == 1) return '{"items":[]}';
        return '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona"}}]}';
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
          pricePrefillService: pricePrefillService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    expect(find.text('2.49'), findsNothing);

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();

    expect(find.text('2.49'), findsOneWidget);
  });

  testWidgets('creation sheet button reports missing Open Prices price', (
    tester,
  ) async {
    final repository = _FakeRepo();
    final prefillService = OpenFoodFactsNamePrefillService(
      getRequest: (_) async => '{"status":0}',
    );
    final pricePrefillService = OpenPricesPricePrefillService(
      getRequest: (_) async => '{"items":[]}',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
          pricePrefillService: pricePrefillService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();

    expect(find.text('No OpenPrices price found.'), findsOneWidget);
  });

  testWidgets('creation sheet rejects price from non-selected supermarket', (
    tester,
  ) async {
    final repository = _FakeRepo(
      supermarkets: const [
        Supermarket(id: 1, name: 'Mercadona'),
        Supermarket(id: 2, name: 'Lidl'),
      ],
      lastUsedSupermarketId: 2,
    );
    var priceCalls = 0;
    final prefillService = OpenFoodFactsNamePrefillService(
      getRequest: (_) async => '{"status":0}',
    );
    final pricePrefillService = OpenPricesPricePrefillService(
      getRequest: (_) async {
        priceCalls += 1;
        if (priceCalls == 1) return '{"items":[]}';
        return '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona"}}]}';
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
          pricePrefillService: pricePrefillService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();

    expect(find.text('2.49'), findsNothing);
    expect(find.textContaining('another supermarket'), findsOneWidget);
  });

  testWidgets('creation sheet clears fetched price when supermarket changes', (
    tester,
  ) async {
    final repository = _FakeRepo(
      supermarkets: const [
        Supermarket(id: 1, name: 'Mercadona'),
        Supermarket(id: 2, name: 'Lidl'),
      ],
      lastUsedSupermarketId: 1,
    );
    var priceCalls = 0;
    final prefillService = OpenFoodFactsNamePrefillService(
      getRequest: (_) async => '{"status":0}',
    );
    final pricePrefillService = OpenPricesPricePrefillService(
      getRequest: (_) async {
        priceCalls += 1;
        if (priceCalls == 1) return '{"items":[]}';
        return '{"items":[{"price":2.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona"}}]}';
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
          pricePrefillService: pricePrefillService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get price from OpenPrices'));
    await tester.pumpAndSettle();
    expect(find.text('2.49'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lidl').last);
    await tester.pumpAndSettle();

    expect(find.text('2.49'), findsNothing);
  });

  testWidgets(
    'scan flow does not pre-fill price from different country',
    (tester) async {
      tester.binding.platformDispatcher.localeTestValue =
          const Locale('ca', 'ES');

      final repository = _FakeRepo();
      final prefillService = OpenFoodFactsNamePrefillService(
        getRequest: (_) async =>
            '{"status":1,"product":{"product_name":"Product X","brands":"Brand"}}',
      );
      // Price from Poland (country PL vs user ES)
      final pricePrefillService = OpenPricesPricePrefillService(
        getRequest: (_) async =>
            '{"items":[{"price":4.99,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Biedronka","osm_address_country_code":"PL"}}]}',
      );

      await tester.pumpWidget(MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
          pricePrefillService: pricePrefillService,
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tag));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Barcode'),
        'X-NEW',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();

      // OFF card shows (product name available)
      expect(find.text('Product X'), findsWidgets);

      await tester
          .tap(find.widgetWithText(FilledButton, 'Create Product Item'));
      await tester.pumpAndSettle();

      // SnackBar warns about different country
      expect(
        find.textContaining('different country'),
        findsOneWidget,
      );
      // Price field is not pre-filled (starts empty)
      expect(
        find.widgetWithText(TextField, 'Price'),
        findsOneWidget,
      );
      // No "4.99" appears anywhere
      expect(find.text('4.99'), findsNothing);
    },
  );

  testWidgets(
    'scan flow does not pre-fill price from unknown supermarket',
    (tester) async {
      tester.binding.platformDispatcher.localeTestValue =
          const Locale('ca', 'ES');

      final repository = _FakeRepo();
      // Mock OpenPrices with same country (ES) but unknown store name
      final pricePrefillService = OpenPricesPricePrefillService(
        getRequest: (_) async =>
            '{"items":[{"price":3.49,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Biedronka","osm_address_country_code":"ES"}}]}',
      );

      await tester.pumpWidget(MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          pricePrefillService: pricePrefillService,
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tag));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Barcode'),
        'X-NEW',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();

      await tester
          .tap(find.widgetWithText(FilledButton, 'Create Product Item'));
      await tester.pumpAndSettle();

      // SnackBar warns about unknown supermarket
      expect(
        find.textContaining('unknown supermarket'),
        findsOneWidget,
      );
      // Price field is not pre-filled
      expect(find.text('3.49'), findsNothing);
    },
  );

  testWidgets(
    'scan flow pre-fills price when country and store match',
    (tester) async {
      tester.binding.platformDispatcher.localeTestValue =
          const Locale('ca', 'ES');

      final repository = _FakeRepo();
      // Mock OpenPrices with same country (ES) and store name matching
      // the local supermarket "Mercadona"
      final pricePrefillService = OpenPricesPricePrefillService(
        getRequest: (_) async =>
            '{"items":[{"price":1.99,"currency":"EUR","date":"2026-05-01","location":{"osm_name":"Mercadona","osm_address_country_code":"ES"}}]}',
      );

      await tester.pumpWidget(MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          pricePrefillService: pricePrefillService,
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tag));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Barcode'),
        'X-NEW',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();

      await tester
          .tap(find.widgetWithText(FilledButton, 'Create Product Item'));
      await tester.pumpAndSettle();

      // Price IS pre-filled (no warning, price found)
      expect(find.text('1.99'), findsOneWidget);
      expect(
        find.textContaining('unknown supermarket'),
        findsNothing,
      );
      expect(
        find.textContaining('different country'),
        findsNothing,
      );
    },
  );

  testWidgets('scan flow prefers system locale for Open Food Facts name', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('ca');

    final repository = _FakeRepo();
    final prefillService = OpenFoodFactsNamePrefillService(
      getRequest: (_) async =>
          '{"status":1,"product":{"product_name":"Paahdettu maap\u00e4hkin\u00e4","product_name_ca":"Cacauets pelats fregits sense sal","brands":"Alesto","quantity":"200 g"}}',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          namePrefillService: prefillService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Barcode'),
      '20615420',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    expect(
      find.text('Cacauets pelats fregits sense sal'),
      findsAtLeastNWidgets(1),
    );
    expect(find.text('Paahdettu maapähkinä'), findsNothing);
  });

  testWidgets('existing family prefill does not show OFF helper text', (
    tester,
  ) async {
    final repository = _FakeRepo(
      matchesByBarcode: {
        'X-KNOWN': [
          BarcodeMatchResult(
            catalogProduct: CatalogProduct(
              id: 3,
              name: 'Known Yogurt',
              isActive: true,
              productFamilyId: 1,
              barcode: 'X-KNOWN',
              packageQuantityAmount: 1,
              packageQuantityUnit: 'kg',
              normalizedMeasurementUnit: 'kg',
              identityKey: 'barcode:X-KNOWN',
            ),
            priceRecord: PriceRecord(
              id: 10,
              catalogProductId: 3,
              supermarketId: 1,
              price: 2,
              observedAt: DateTime(2026, 1, 1),
              isActive: true,
            ),
            familyName: 'Confirmed Family',
            supermarketName: 'Mercadona',
          ),
        ],
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Barcode'),
      'X-KNOWN',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    expect(find.text('Confirmed Family'), findsOneWidget);
    expect(
      find.text('Suggested from Open Food Facts. Please confirm or edit.'),
      findsNothing,
    );
  });

  testWidgets('scan flow family field shows autocomplete suggestions', (
    tester,
  ) async {
    final repository = _FakeRepo(
      families: const [
        ProductFamily(id: 1, name: 'Milk'),
        ProductFamily(id: 2, name: 'Millet'),
        ProductFamily(id: 3, name: 'Bread'),
      ],
    );

    await tester.pumpWidget(MaterialApp(
      home: ProductItemsPage(
        productItemRepository: repository,
        productFamilyRepository: repository,
        supermarketRepository: repository,
        priceRecordRepository: repository,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Family'), 'Mil');
    await tester.pumpAndSettle();

    expect(find.text('Suggestions from 3 chars'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Millet'), findsOneWidget);
    expect(find.text('Bread'), findsNothing);
  });

  testWidgets('invalid scanned item does not resolve or save family first', (
    tester,
  ) async {
    final repository = _FakeRepo(
      families: const [
        ProductFamily(id: 2, name: 'Milk', shoppingUnit: 'liter'),
      ],
    );

    await tester.pumpWidget(MaterialApp(
      home: ProductItemsPage(
        productItemRepository: repository,
        productFamilyRepository: repository,
        supermarketRepository: repository,
        priceRecordRepository: repository,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Barcode'), 'X-NEW');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Product Item'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Family'), 'Milk');
    await tester.enterText(find.widgetWithText(TextField, 'Price'), '2.5');
    await tester.enterText(find.widgetWithText(TextField, 'Quantity'), '6');
    await tester.tap(find.text('kg').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('unit').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.resolveCalls, 0);
    expect(repository.registerScannedPriceCalls, 0);
  });

  testWidgets(
    'tapping a barcode match opens quick price update and saves changed price',
    (tester) async {
      final repository = _FakeRepo(
        matchesByBarcode: {
          'X-QUICK': [_quickUpdateMatch()],
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProductItemsPage(
            productItemRepository: repository,
            productFamilyRepository: repository,
            supermarketRepository: repository,
            priceRecordRepository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tag));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Barcode'),
        'X-QUICK',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      await tester.tap(find.text('Mercadona · Known Yogurt'));
      await tester.pumpAndSettle();

      expect(find.text('Update current price'), findsOneWidget);
      expect(find.text('Known Yogurt'), findsWidgets);
      expect(find.text('Confirmed Family'), findsOneWidget);
      expect(find.text('Mercadona'), findsOneWidget);
      expect(find.text('1.0 kg'), findsOneWidget);
      expect(find.text('€2.00'), findsOneWidget);
      expect(
        find.text('A new Price Record will be saved with the current date.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextField, 'Name'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);

      await tester.enterText(find.byType(TextField), '3.25');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(repository.registerPriceForCatalogProductCalls, 1);
      expect(repository.lastUpdatedCatalogProductId, 3);
      expect(repository.lastUpdatedSupermarketId, 1);
      expect(repository.lastUpdatedPrice, 3.25);
      expect(find.text('New current price registered.'), findsOneWidget);
      expect(find.text('Barcode matches: X-QUICK'), findsNothing);
    },
  );

  testWidgets(
    'quick price update shows already current feedback without leaving match list',
    (tester) async {
      final repository = _FakeRepo(
        matchesByBarcode: {
          'X-QUICK': [_quickUpdateMatch()],
        },
        quickUpdateOutcome: ScannedPriceRegistrationOutcome.alreadyCurrent,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProductItemsPage(
            productItemRepository: repository,
            productFamilyRepository: repository,
            supermarketRepository: repository,
            priceRecordRepository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tag));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Barcode'),
        'X-QUICK',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mercadona · Known Yogurt'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '2.00');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(repository.registerPriceForCatalogProductCalls, 1);
      expect(
        find.text(
          'Price already current in this supermarket. No new price record created.',
        ),
        findsOneWidget,
      );
      expect(find.text('Barcode matches: X-QUICK'), findsOneWidget);
    },
  );

  testWidgets('quick price update rejects non-positive prices', (tester) async {
    final repository = _FakeRepo(
      matchesByBarcode: {
        'X-QUICK': [_quickUpdateMatch()],
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Barcode'),
      'X-QUICK',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mercadona · Known Yogurt'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.registerPriceForCatalogProductCalls, 0);
    expect(find.text('Price must be greater than zero.'), findsOneWidget);
    expect(find.text('Update current price'), findsOneWidget);
  });

  testWidgets('quick price update cannot be dismissed during a pending save', (
    tester,
  ) async {
    final completer = Completer<ScannedPriceRegistrationResult>();
    final repository = _FakeRepo(
      matchesByBarcode: {
        'X-QUICK': [_quickUpdateMatch()],
      },
      quickUpdateCompleter: completer,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tag));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Barcode'),
      'X-QUICK',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mercadona · Known Yogurt'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '3.25');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();

    expect(repository.registerPriceForCatalogProductCalls, 1);
    expect(find.text('Update current price'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Update current price'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(find.text('Update current price'), findsOneWidget);

    completer.complete(
      const ScannedPriceRegistrationResult(
        created: true,
        outcome: ScannedPriceRegistrationOutcome.newCurrent,
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.lastUpdatedPrice, 3.25);
    expect(find.text('New current price registered.'), findsOneWidget);
    expect(find.text('Barcode matches: X-QUICK'), findsNothing);
  });
}

BarcodeMatchResult _quickUpdateMatch() {
  return BarcodeMatchResult(
    catalogProduct: CatalogProduct(
      id: 3,
      name: 'Known Yogurt',
      isActive: true,
      productFamilyId: 1,
      barcode: 'X-QUICK',
      packageQuantityAmount: 1,
      packageQuantityUnit: 'kg',
      normalizedMeasurementUnit: 'kg',
      identityKey: 'barcode:X-QUICK',
    ),
    priceRecord: PriceRecord(
      id: 10,
      catalogProductId: 3,
      supermarketId: 1,
      price: 2,
      observedAt: DateTime(2026, 1, 1),
      isActive: true,
    ),
    familyName: 'Confirmed Family',
    supermarketName: 'Mercadona',
  );
}

class _FakeRepo
    implements
        ProductItemRepository,
        ProductFamilyRepository,
        SupermarketRepository,
        PriceRecordRepository {
  _FakeRepo({
    this.matchesByBarcode = const {},
    this.families = const [ProductFamily(id: 1, name: 'Milk')],
    this.supermarkets = const [Supermarket(id: 1, name: 'Mercadona')],
    this.lastUsedSupermarketId = 1,
    this.quickUpdateOutcome = ScannedPriceRegistrationOutcome.newCurrent,
    this.quickUpdateCompleter,
  });

  final Map<String, List<BarcodeMatchResult>> matchesByBarcode;
  final List<ProductFamily> families;
  final List<Supermarket> supermarkets;
  final int? lastUsedSupermarketId;
  final ScannedPriceRegistrationOutcome quickUpdateOutcome;
  final Completer<ScannedPriceRegistrationResult>? quickUpdateCompleter;
  int resolveCalls = 0;
  int registerScannedPriceCalls = 0;
  int registerPriceForCatalogProductCalls = 0;
  int? lastUpdatedCatalogProductId;
  int? lastUpdatedSupermarketId;
  double? lastUpdatedPrice;

  @override
  Future<List<BarcodeMatchResult>> findCurrentActiveByBarcode(
    String barcode,
  ) async =>
      matchesByBarcode[barcode] ?? [];

  @override
  Future<int?> getLastUsedSupermarketId() async => lastUsedSupermarketId;

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async =>
      families;

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async =>
      [];

  @override
  Future<List<Supermarket>> getSupermarkets({bool onlyActive = true}) async =>
      supermarkets;

  @override
  Future<ScannedPriceRegistrationResult> registerScannedPrice({
    required String barcode,
    required String productName,
    required int familyId,
    required int supermarketId,
    required double price,
    required double quantity,
    required String unitType,
  }) async {
    registerScannedPriceCalls += 1;
    return const ScannedPriceRegistrationResult(
      created: false,
      outcome: ScannedPriceRegistrationOutcome.barcodeRequired,
    );
  }

  @override
  Future<ScannedPriceRegistrationResult> registerPriceForCatalogProduct({
    required int catalogProductId,
    required int supermarketId,
    required double price,
  }) async {
    registerPriceForCatalogProductCalls += 1;
    lastUpdatedCatalogProductId = catalogProductId;
    lastUpdatedSupermarketId = supermarketId;
    lastUpdatedPrice = price;
    if (quickUpdateCompleter != null) {
      return quickUpdateCompleter!.future;
    }
    return ScannedPriceRegistrationResult(
      created: quickUpdateOutcome == ScannedPriceRegistrationOutcome.newCurrent,
      outcome: quickUpdateOutcome,
    );
  }

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async {
    resolveCalls += 1;
    return 1;
  }

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<int> saveProductItem(ProductItem item) async => 1;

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

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() async => families;

  @override
  Future<int> saveProductFamily(ProductFamily family) async => 1;

  @override
  Future<int> saveSupermarket(Supermarket supermarket) async => 1;
}
