import 'dart:math' as math;

import 'label_extraction.dart';
import 'label_ocr_result.dart';

class ShelfLabelParser {
  const ShelfLabelParser();

  static const String _quantityUnitPattern =
      r'(?:kg|mg|g|ml|cl|l|ud\.?|uds\.?|unidad(?:es)?|unitats?|unit(?:s)?|piezas?|peces?|peça|paquet|pack)';
  static const String _unitPriceUnitPattern =
      r'(?:kg|g|ml|l|ud\.?|uds\.?|unidad(?:es)?|unitats?|unit(?:s)?|piezas?|peces?|peça|paquet|pack)';

  static final RegExp _whitespacePattern = RegExp(r'\s+');
  static final RegExp _decimalOcrTokenPattern = RegExp(
    r'(?<![A-Za-zÀ-ÿ])([0-9OoIlIS]{1,6}[.,][0-9OoIlIS]{2})(?![A-Za-zÀ-ÿ])',
  );
  static final RegExp _lettersPattern = RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]');

  static final RegExp _unitPriceAmountFirstPattern = RegExp(
    r'(\d{1,4}(?:[.,]\d{1,2})?)\s*(?:€|EUR|euros?)\s*/\s*(' +
        _unitPriceUnitPattern +
        r')(?![A-Za-zÀ-ÿ])',
    caseSensitive: false,
  );
  static final RegExp _unitPriceCurrencyFirstPattern = RegExp(
    r'(?:€|EUR|euros?)\s*(\d{1,4}(?:[.,]\d{1,2})?)\s*/\s*(' +
        _unitPriceUnitPattern +
        r')(?![A-Za-zÀ-ÿ])',
    caseSensitive: false,
  );
  static final RegExp _unitPriceKeywordFirstPattern = RegExp(
    r'(?:(?:precio|preci|preu)\s*/\s*(' +
        _unitPriceUnitPattern +
        r'))\s*:?\s*(\d{1,4}[.,]\d{1,2})',
    caseSensitive: false,
  );
  static final RegExp _unitPriceCurrencyUnitBeforeAmountPattern = RegExp(
    r'(?:€|EUR|euros?)\s*/\s*(' +
        _unitPriceUnitPattern +
        r')\s*:?\s*(\d{1,4}[.,]\d{1,2})',
    caseSensitive: false,
  );
  static final RegExp _unitPriceAmountSlashUnitPattern = RegExp(
    r'(\d{1,4}[.,]\d{1,2})\s*/\s*(' +
        _unitPriceUnitPattern +
        r')(?![A-Za-zÀ-ÿ])',
    caseSensitive: false,
  );

  static final RegExp _multipackPattern = RegExp(
    r'(?<![\d.,])(\d{1,3})\s*[xX×]\s*(\d+(?:[.,]\d+)?)\s*(' +
        _quantityUnitPattern +
        r')(?![A-Za-zÀ-ÿ])',
    caseSensitive: false,
  );
  static final RegExp _quantityPattern = RegExp(
    r'(?<![\d.,])(\d+(?:[.,]\d+)?)\s*(' +
        _quantityUnitPattern +
        r')(?![A-Za-zÀ-ÿ])',
    caseSensitive: false,
  );

  static final RegExp _priceNumberPattern = RegExp(
    r'(?<![\d.,])(\d{1,4}[.,]\d{2})(?![\d.,])',
  );
  static final RegExp _currencyBeforePattern = RegExp(
    r'(?:€|EUR|euros?)\s*$',
    caseSensitive: false,
  );
  static final RegExp _currencyAfterPattern = RegExp(
    r'^\s*(?:€|EUR|euros?)',
    caseSensitive: false,
  );
  static final RegExp _percentageAfterPattern = RegExp(r'^\s*%');
  static final RegExp _priceKeywordPattern = RegExp(
    r'\b(?:pvp|precio|preu|total|importe|iva)\b',
    caseSensitive: false,
  );

  static final RegExp _promoNoisePattern = RegExp(
    r'\b(?:oferta|ofertas|ofertes?|rebaixa(?:es)?|descuento|descompte|dto|iva|pvp|precio|preci|preu|total|euros?|eur|ahorra|estalvia|pack|paquet|paquete)\b',
    caseSensitive: false,
  );
  static final RegExp _numberTokenPattern = RegExp(r'\b\d+(?:[.,]\d+)?\b');
  static final RegExp _namePunctuationPattern = RegExp(
    r'''[€%*·•|_/\\()\[\]{}:;,.!¡?¿"“”–—-]''',
  );
  static final RegExp _nameEdgeQuotesPattern = RegExp(r'''^['\s]+|['\s]+$''');

  LabelExtractionDraft parse(List<RecognizedLabelLine> inputLines) {
    final lines = _sortLines(
      inputLines.where((line) => line.text.trim().isNotEmpty).toList(),
    );
    if (lines.isEmpty) {
      return const LabelExtractionDraft(
        warnings: [
          LabelExtractionWarning(LabelExtractionWarningCode.noTextDetected),
        ],
      );
    }

    LabelUnitPrice? printedUnitPrice;
    var multipackDetected = false;
    double? quantity;
    String? unitType;
    final rawPriceCandidates = <_PriceCandidate>[];
    final nameCandidates = <_NameCandidate>[];
    var readingOrder = 0;

    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      final normalized = _normalizeLine(line.text);
      if (normalized.isEmpty) continue;

      final unitPrices = _findUnitPrices(normalized);
      if (unitPrices.isNotEmpty) {
        printedUnitPrice ??= LabelUnitPrice(
          amount: unitPrices.first.amount,
          unitType: unitPrices.first.unitType,
        );
      }
      final withoutUnitPrices = _removeSpans(
        normalized,
        unitPrices.map((match) => match.span).toList(),
      );

      final multipackMatches = _multipackPattern
          .allMatches(withoutUnitPrices)
          .toList();
      if (multipackMatches.isNotEmpty) {
        multipackDetected = true;
      }
      final withoutMultipacks = _removeSpans(
        withoutUnitPrices,
        multipackMatches.map((match) => _Span(match.start, match.end)).toList(),
      );

      final quantityMatches = _quantityPattern
          .allMatches(withoutMultipacks)
          .toList();
      for (final match in quantityMatches) {
        final parsed = _parseQuantity(
          amountText: match.group(1)!,
          rawUnit: match.group(2)!,
        );
        if (parsed != null && quantity == null) {
          quantity = parsed.$1;
          unitType = parsed.$2;
        }
      }
      final withoutQuantities = _removeSpans(
        withoutMultipacks,
        quantityMatches.map((match) => _Span(match.start, match.end)).toList(),
      );

      final priceMatches = _priceNumberPattern
          .allMatches(withoutQuantities)
          .toList();
      final hasPriceKeyword = _priceKeywordPattern.hasMatch(withoutQuantities);
      final lineSpans = <_Span>[];
      for (final match in priceMatches) {
        final after = withoutQuantities.substring(
          match.end,
          math.min(withoutQuantities.length, match.end + 8),
        );
        if (_percentageAfterPattern.hasMatch(after)) continue;

        final amount = _parseNumber(match.group(1)!);
        if (amount == null) continue;

        final before = withoutQuantities.substring(
          math.max(0, match.start - 8),
          match.start,
        );
        final hasCurrency =
            _currencyBeforePattern.hasMatch(before) ||
            _currencyAfterPattern.hasMatch(after);
        final score =
            (hasCurrency ? 3.0 : 1.0) +
            (hasPriceKeyword ? 2.0 : 0.0) +
            (line.confidence ?? 0) * 0.1;
        rawPriceCandidates.add(
          _PriceCandidate(amount: amount, score: score, order: readingOrder++),
        );
        lineSpans.add(_Span(match.start, match.end));
      }

      final nameText = _cleanName(_removeSpans(withoutQuantities, lineSpans));
      final letterCount = _lettersPattern.allMatches(nameText).length;
      if (letterCount >= 2) {
        nameCandidates.add(
          _NameCandidate(
            text: nameText,
            index: index,
            letterCount: letterCount,
            confidence: line.confidence,
          ),
        );
      }
    }

    final distinctPrices = _selectPriceCandidates(rawPriceCandidates);
    final name = _selectName(nameCandidates);
    final warnings = <LabelExtractionWarning>[];

    if (name.isEmpty) {
      warnings.add(
        const LabelExtractionWarning(
          LabelExtractionWarningCode.missingProductName,
        ),
      );
    }
    if (distinctPrices.isEmpty) {
      warnings.add(
        const LabelExtractionWarning(LabelExtractionWarningCode.missingPrice),
      );
    } else if (distinctPrices.length > 1) {
      warnings.add(
        const LabelExtractionWarning(LabelExtractionWarningCode.ambiguousPrice),
      );
    }
    if (multipackDetected) {
      warnings.add(
        const LabelExtractionWarning(
          LabelExtractionWarningCode.multipackQuantity,
        ),
      );
    } else if (quantity == null) {
      warnings.add(
        const LabelExtractionWarning(
          LabelExtractionWarningCode.missingQuantity,
        ),
      );
    }

    final price = distinctPrices.isEmpty ? null : distinctPrices.first;
    if (printedUnitPrice != null &&
        price != null &&
        quantity != null &&
        unitType != null &&
        _unitPriceDiffers(
          printed: printedUnitPrice,
          price: price,
          quantity: quantity,
          unitType: unitType,
        )) {
      warnings.add(
        const LabelExtractionWarning(
          LabelExtractionWarningCode.unitPriceMismatch,
        ),
      );
    }

    return LabelExtractionDraft(
      name: name,
      price: price,
      priceCandidates: distinctPrices,
      quantity: quantity,
      unitType: unitType,
      printedUnitPrice: printedUnitPrice,
      warnings: warnings,
    );
  }

  List<RecognizedLabelLine> _sortLines(List<RecognizedLabelLine> lines) {
    if (!lines.every((line) => line.boundingBox != null)) {
      return lines;
    }
    final sorted = List<RecognizedLabelLine>.of(lines);
    sorted.sort((a, b) {
      final aBox = a.boundingBox!;
      final bBox = b.boundingBox!;
      final topComparison = aBox.top.compareTo(bBox.top);
      if (topComparison != 0) return topComparison;
      return aBox.left.compareTo(bBox.left);
    });
    return sorted;
  }

  String _normalizeLine(String text) {
    final collapsed = text.replaceAll(_whitespacePattern, ' ').trim();
    return collapsed.replaceAllMapped(_decimalOcrTokenPattern, (match) {
      final token = match.group(1)!;
      if (!token.contains(RegExp(r'\d'))) return token;
      final buffer = StringBuffer();
      for (final char in token.split('')) {
        buffer.write(switch (char) {
          'O' || 'o' => '0',
          'I' || 'l' => '1',
          'S' => '5',
          _ => char,
        });
      }
      return buffer.toString();
    });
  }

  List<_UnitPriceMatch> _findUnitPrices(String text) {
    final matches = <_UnitPriceMatch>[];
    for (final match in _unitPriceAmountFirstPattern.allMatches(text)) {
      final amount = _parseNumber(match.group(1)!);
      final unit = _normalizeUnitPriceUnit(match.group(2)!);
      if (amount != null && unit != null) {
        matches.add(
          _UnitPriceMatch(
            span: _Span(match.start, match.end),
            amount: amount,
            unitType: unit,
          ),
        );
      }
    }
    for (final match in _unitPriceCurrencyFirstPattern.allMatches(text)) {
      final amount = _parseNumber(match.group(1)!);
      final unit = _normalizeUnitPriceUnit(match.group(2)!);
      if (amount != null && unit != null) {
        matches.add(
          _UnitPriceMatch(
            span: _Span(match.start, match.end),
            amount: amount,
            unitType: unit,
          ),
        );
      }
    }
    for (final match in _unitPriceKeywordFirstPattern.allMatches(text)) {
      final unit = _normalizeUnitPriceUnit(match.group(1)!);
      final amount = _parseNumber(match.group(2)!);
      if (amount != null && unit != null) {
        matches.add(
          _UnitPriceMatch(
            span: _Span(match.start, match.end),
            amount: amount,
            unitType: unit,
          ),
        );
      }
    }
    for (final match in _unitPriceCurrencyUnitBeforeAmountPattern.allMatches(
      text,
    )) {
      final unit = _normalizeUnitPriceUnit(match.group(1)!);
      final amount = _parseNumber(match.group(2)!);
      if (amount != null && unit != null) {
        matches.add(
          _UnitPriceMatch(
            span: _Span(match.start, match.end),
            amount: amount,
            unitType: unit,
          ),
        );
      }
    }
    for (final match in _unitPriceAmountSlashUnitPattern.allMatches(text)) {
      final amount = _parseNumber(match.group(1)!);
      final unit = _normalizeUnitPriceUnit(match.group(2)!);
      if (amount != null && unit != null) {
        matches.add(
          _UnitPriceMatch(
            span: _Span(match.start, match.end),
            amount: amount,
            unitType: unit,
          ),
        );
      }
    }
    matches.sort((a, b) => a.span.start.compareTo(b.span.start));
    final distinct = <_UnitPriceMatch>[];
    for (final match in matches) {
      final overlaps = distinct.any(
        (existing) =>
            match.span.start < existing.span.end &&
            existing.span.start < match.span.end,
      );
      if (!overlaps) distinct.add(match);
    }
    return distinct;
  }

  List<double> _selectPriceCandidates(List<_PriceCandidate> candidates) {
    if (candidates.isEmpty) return const [];
    final sorted = List<_PriceCandidate>.of(candidates)
      ..sort((a, b) {
        final scoreComparison = b.score.compareTo(a.score);
        if (scoreComparison != 0) return scoreComparison;
        return a.order.compareTo(b.order);
      });
    final values = <double>[];
    for (final candidate in sorted) {
      if (!values.any((value) => (value - candidate.amount).abs() < 0.0001)) {
        values.add(candidate.amount);
      }
    }
    return values;
  }

  String _selectName(List<_NameCandidate> candidates) {
    if (candidates.isEmpty) return '';
    final sorted = List<_NameCandidate>.of(candidates)
      ..sort((a, b) {
        final scoreComparison = b.score.compareTo(a.score);
        if (scoreComparison != 0) return scoreComparison;
        return a.index.compareTo(b.index);
      });
    final best = sorted.first;
    _NameCandidate? neighbor;
    for (final candidate in candidates) {
      if (candidate.index == best.index) continue;
      if ((candidate.index - best.index).abs() != 1) continue;
      if (candidate.letterCount < 3) continue;
      if (neighbor == null || candidate.letterCount > neighbor.letterCount) {
        neighbor = candidate;
      }
    }
    if (neighbor == null) return best.text;
    final ordered = [best, neighbor]
      ..sort((a, b) => a.index.compareTo(b.index));
    final combined = ordered.map((candidate) => candidate.text).join(' ');
    if (combined.length > 80) return best.text;
    return combined;
  }

  String _cleanName(String text) {
    var cleaned = text.replaceAll(_promoNoisePattern, ' ');
    cleaned = cleaned.replaceAll(_numberTokenPattern, ' ');
    cleaned = cleaned.replaceAll(_namePunctuationPattern, ' ');
    cleaned = cleaned.replaceAll(_whitespacePattern, ' ').trim();
    return cleaned.replaceAll(_nameEdgeQuotesPattern, '');
  }

  double? _parseNumber(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == null || !value.isFinite || value <= 0) return null;
    return value;
  }

  (double, String)? _parseQuantity({
    required String amountText,
    required String rawUnit,
  }) {
    final amount = _parseNumber(amountText);
    if (amount == null) return null;
    final unit = rawUnit.toLowerCase().replaceAll('.', '').trim();
    switch (unit) {
      case 'kg':
        return (amount, 'kg');
      case 'g':
        return (amount, 'g');
      case 'mg':
        return (amount / 1000, 'g');
      case 'ml':
        return (amount, 'ml');
      case 'cl':
        return (amount * 10, 'ml');
      case 'l':
        return (amount, 'L');
      case 'ud':
      case 'uds':
      case 'unidad':
      case 'unidades':
      case 'unitat':
      case 'unitats':
      case 'unit':
      case 'units':
      case 'pieza':
      case 'piezas':
      case 'peça':
      case 'peces':
      case 'pack':
      case 'paquet':
        return (amount, 'unit');
      default:
        return null;
    }
  }

  String? _normalizeUnitPriceUnit(String rawUnit) {
    switch (rawUnit.toLowerCase().replaceAll('.', '').trim()) {
      case 'kg':
        return 'kg';
      case 'g':
        return 'g';
      case 'ml':
        return 'ml';
      case 'l':
        return 'L';
      case 'ud':
      case 'uds':
      case 'unidad':
      case 'unidades':
      case 'unitat':
      case 'unitats':
      case 'unit':
      case 'units':
      case 'pieza':
      case 'piezas':
      case 'peça':
      case 'peces':
      case 'pack':
      case 'paquet':
        return 'unit';
      default:
        return null;
    }
  }

  bool _unitPriceDiffers({
    required LabelUnitPrice printed,
    required double price,
    required double quantity,
    required String unitType,
  }) {
    final convertedQuantity = _convertQuantity(
      quantity,
      fromUnit: unitType,
      toUnit: printed.unitType,
    );
    if (convertedQuantity == null || convertedQuantity <= 0) return false;
    final computed = price / convertedQuantity;
    final tolerance = math.max(0.05, printed.amount * 0.10);
    return (computed - printed.amount).abs() > tolerance;
  }

  double? _convertQuantity(
    double amount, {
    required String fromUnit,
    required String toUnit,
  }) {
    final from = fromUnit.toLowerCase();
    final to = toUnit.toLowerCase();
    if (from == to) return amount;
    if (from == 'g' && to == 'kg') return amount / 1000;
    if (from == 'kg' && to == 'g') return amount * 1000;
    if (from == 'ml' && to == 'l') return amount / 1000;
    if (from == 'l' && to == 'ml') return amount * 1000;
    return null;
  }

  String _removeSpans(String text, List<_Span> spans) {
    if (spans.isEmpty) return text;
    final sorted = List<_Span>.of(spans)
      ..sort((a, b) => b.start.compareTo(a.start));
    var result = text;
    for (final span in sorted) {
      if (span.start < 0 ||
          span.end > result.length ||
          span.start >= span.end) {
        continue;
      }
      result = result.replaceRange(span.start, span.end, ' ');
    }
    return result;
  }
}

class _Span {
  const _Span(this.start, this.end);

  final int start;
  final int end;
}

class _UnitPriceMatch {
  const _UnitPriceMatch({
    required this.span,
    required this.amount,
    required this.unitType,
  });

  final _Span span;
  final double amount;
  final String unitType;
}

class _PriceCandidate {
  const _PriceCandidate({
    required this.amount,
    required this.score,
    required this.order,
  });

  final double amount;
  final double score;
  final int order;
}

class _NameCandidate {
  const _NameCandidate({
    required this.text,
    required this.index,
    required this.letterCount,
    required this.confidence,
  });

  final String text;
  final int index;
  final int letterCount;
  final double? confidence;

  double get score => letterCount + (confidence ?? 0);
}
