enum OpenPricesPriceValidationIssue { differentCountry, storeMismatch }

class OpenPricesPriceValidationFailure {
  const OpenPricesPriceValidationFailure({
    required this.issue,
    required this.value,
  });

  final OpenPricesPriceValidationIssue issue;
  final String value;
}

OpenPricesPriceValidationFailure? validateOpenPricesPrice({
  required String? priceStoreName,
  required String? priceCountryCode,
  required String? userCountryCode,
  required Iterable<String> expectedSupermarketNames,
}) {
  if (priceCountryCode != null && userCountryCode != null) {
    if (priceCountryCode.toUpperCase() != userCountryCode.toUpperCase()) {
      return OpenPricesPriceValidationFailure(
        issue: OpenPricesPriceValidationIssue.differentCountry,
        value: priceCountryCode,
      );
    }
  }

  if (priceStoreName != null) {
    final matchesExpected = expectedSupermarketNames.any((name) {
      final lowerStore = priceStoreName.toLowerCase();
      final lowerSupermarket = name.toLowerCase();
      return lowerStore.contains(lowerSupermarket) ||
          lowerSupermarket.contains(lowerStore);
    });
    if (!matchesExpected) {
      return OpenPricesPriceValidationFailure(
        issue: OpenPricesPriceValidationIssue.storeMismatch,
        value: priceStoreName,
      );
    }
  }

  return null;
}
