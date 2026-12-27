import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/features/products/domain/open_prices_price_validation.dart';

void main() {
  test('accepts matching country and supermarket', () {
    expect(
      validateOpenPricesPrice(
        priceStoreName: 'Mercadona',
        priceCountryCode: 'ES',
        userCountryCode: 'es',
        expectedSupermarketNames: const ['Mercadona Olot'],
      ),
      isNull,
    );
  });

  test('rejects price from a different country', () {
    final failure = validateOpenPricesPrice(
      priceStoreName: 'Biedronka',
      priceCountryCode: 'PL',
      userCountryCode: 'ES',
      expectedSupermarketNames: const ['Mercadona'],
    );

    expect(failure?.issue, OpenPricesPriceValidationIssue.differentCountry);
    expect(failure?.value, 'PL');
  });

  test('rejects price from a store that does not match expected names', () {
    final failure = validateOpenPricesPrice(
      priceStoreName: 'Carrefour',
      priceCountryCode: 'ES',
      userCountryCode: 'ES',
      expectedSupermarketNames: const ['Mercadona'],
    );

    expect(failure?.issue, OpenPricesPriceValidationIssue.storeMismatch);
    expect(failure?.value, 'Carrefour');
  });

  test('accepts missing store and country metadata', () {
    expect(
      validateOpenPricesPrice(
        priceStoreName: null,
        priceCountryCode: null,
        userCountryCode: 'ES',
        expectedSupermarketNames: const ['Mercadona'],
      ),
      isNull,
    );
  });
}
