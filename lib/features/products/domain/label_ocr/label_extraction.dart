enum LabelExtractionWarningCode {
  noTextDetected,
  missingProductName,
  missingPrice,
  ambiguousPrice,
  missingQuantity,
  multipackQuantity,
  unitPriceMismatch,
}

class LabelExtractionWarning {
  const LabelExtractionWarning(this.code);

  final LabelExtractionWarningCode code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabelExtractionWarning && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

class LabelUnitPrice {
  const LabelUnitPrice({required this.amount, required this.unitType});

  final double amount;
  final String unitType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabelUnitPrice &&
          other.amount == amount &&
          other.unitType == unitType;

  @override
  int get hashCode => Object.hash(amount, unitType);
}

class LabelExtractionDraft {
  const LabelExtractionDraft({
    this.name = '',
    this.price,
    this.priceCandidates = const [],
    this.quantity,
    this.unitType,
    this.printedUnitPrice,
    this.warnings = const [],
  });

  final String name;
  final double? price;
  final List<double> priceCandidates;
  final double? quantity;
  final String? unitType;
  final LabelUnitPrice? printedUnitPrice;
  final List<LabelExtractionWarning> warnings;
}
