import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_extraction.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_ocr_result.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/shelf_label_parser.dart';

void main() {
  const parser = ShelfLabelParser();

  List<RecognizedLabelLine> lines(List<String> texts) => [
    for (final text in texts) RecognizedLabelLine(text: text),
  ];

  List<LabelExtractionWarningCode> warningCodes(LabelExtractionDraft draft) =>
      draft.warnings.map((warning) => warning.code).toList();

  group('ShelfLabelParser', () {
    test('parses a Spanish packaged label with matching unit price', () {
      final draft = parser.parse(
        lines(['LECHE ENTERA HACENDADO', '1 L', '1,45 €', '1,45 €/L']),
      );

      expect(draft.name, 'LECHE ENTERA HACENDADO');
      expect(draft.price, 1.45);
      expect(draft.priceCandidates, [1.45]);
      expect(draft.quantity, 1);
      expect(draft.unitType, 'L');
      expect(
        draft.printedUnitPrice,
        const LabelUnitPrice(amount: 1.45, unitType: 'L'),
      );
      expect(draft.warnings, isEmpty);
    });

    test(
      'warns when printed unit price differs from calculated unit price',
      () {
        final draft = parser.parse(
          lines(['ARRÒS ROUNDISH', '500 g', '1,99 €', '3,00 €/kg']),
        );

        expect(draft.name, 'ARRÒS ROUNDISH');
        expect(draft.price, 1.99);
        expect(draft.quantity, 500);
        expect(draft.unitType, 'g');
        expect(
          warningCodes(draft),
          contains(LabelExtractionWarningCode.unitPriceMismatch),
        );
      },
    );

    test('flags multipacks instead of guessing package quantity', () {
      final draft = parser.parse(
        lines(['REFRESC COLA', '6 x 33 cl', '3,49 €', '0,18 €/ud']),
      );

      expect(draft.name, 'REFRESC COLA');
      expect(draft.price, 3.49);
      expect(draft.quantity, isNull);
      expect(draft.unitType, isNull);
      expect(
        warningCodes(draft),
        contains(LabelExtractionWarningCode.multipackQuantity),
      );
      expect(
        warningCodes(draft),
        isNot(contains(LabelExtractionWarningCode.missingQuantity)),
      );
    });

    test('exposes multiple price candidates and warns about ambiguity', () {
      final draft = parser.parse(
        lines(['PASTA ESPAGUETI', '1,20 €', '1,50 €']),
      );

      expect(draft.price, 1.2);
      expect(draft.priceCandidates, [1.2, 1.5]);
      expect(
        warningCodes(draft),
        contains(LabelExtractionWarningCode.ambiguousPrice),
      );
    });

    test('prefers a price with a currency symbol over a bare number', () {
      final draft = parser.parse(
        lines(['GALLETES MARIA', '200 g', '1,10 €', '3 4,50']),
      );

      expect(draft.price, 1.1);
      expect(draft.priceCandidates, [1.1, 4.5]);
      expect(draft.quantity, 200);
      expect(draft.unitType, 'g');
    });

    test('repairs OCR letter-for-digit errors in decimal numbers', () {
      final draft = parser.parse(lines(['PA DE MOTLLE', '500 g', '1,9O €']));

      expect(draft.price, 1.9);
      expect(draft.quantity, 500);
      expect(draft.unitType, 'g');
      expect(draft.name, 'PA DE MOTLLE');
    });

    test('does not use a printed unit price as the main price', () {
      final draft = parser.parse(lines(['CAFÈ MÒLT', '500 g', '12,50 €/kg']));

      expect(draft.name, 'CAFÈ MÒLT');
      expect(draft.price, isNull);
      expect(draft.priceCandidates, isEmpty);
      expect(draft.quantity, 500);
      expect(draft.unitType, 'g');
      expect(
        draft.printedUnitPrice,
        const LabelUnitPrice(amount: 12.5, unitType: 'kg'),
      );
      expect(
        warningCodes(draft),
        contains(LabelExtractionWarningCode.missingPrice),
      );
    });

    test(
      'treats currency-per-unit prefix as a unit price, not selling price',
      () {
        final draft = parser.parse(lines(['CAFÈ', '500 g', '€/kg 12,50']));

        expect(draft.price, isNull);
        expect(
          draft.printedUnitPrice,
          const LabelUnitPrice(amount: 12.5, unitType: 'kg'),
        );
        expect(
          warningCodes(draft),
          contains(LabelExtractionWarningCode.missingPrice),
        );
      },
    );

    test('treats amount slash unit as a unit price, not selling price', () {
      final draft = parser.parse(lines(['CAFÈ', '500 g', '12,50 /kg']));

      expect(draft.price, isNull);
      expect(
        draft.printedUnitPrice,
        const LabelUnitPrice(amount: 12.5, unitType: 'kg'),
      );
      expect(
        warningCodes(draft),
        contains(LabelExtractionWarningCode.missingPrice),
      );
    });

    test('parses Catalan per-kilogram keyword and converts units', () {
      final draft = parser.parse(
        lines(['PATATES', '1,5 kg', '6,75 €', 'PREU/KG 4,50']),
      );

      expect(draft.name, 'PATATES');
      expect(draft.price, 6.75);
      expect(draft.quantity, 1.5);
      expect(draft.unitType, 'kg');
      expect(
        draft.printedUnitPrice,
        const LabelUnitPrice(amount: 4.5, unitType: 'kg'),
      );
      expect(
        warningCodes(draft),
        isNot(contains(LabelExtractionWarningCode.unitPriceMismatch)),
      );
    });

    test('preserves Catalan apostrophes in product names', () {
      final draft = parser.parse(
        lines(["OLI D'OLIVA VERGE EXTRA", '750 ml', '9,95 €']),
      );

      expect(draft.name, "OLI D'OLIVA VERGE EXTRA");
      expect(draft.quantity, 750);
      expect(draft.unitType, 'ml');
    });

    test('converts centilitres to millilitres', () {
      final draft = parser.parse(lines(['AIGUA MINERAL', '33 cl', '0,80 €']));

      expect(draft.quantity, 330);
      expect(draft.unitType, 'ml');
    });

    test('returns noTextDetected for empty input', () {
      final draft = parser.parse(const []);

      expect(draft.name, isEmpty);
      expect(draft.price, isNull);
      expect(draft.quantity, isNull);
      expect(warningCodes(draft), [LabelExtractionWarningCode.noTextDetected]);
    });

    test('reports missing fields without using barcode or date digits', () {
      final draft = parser.parse(
        lines(['LECHE', '1234567890123', '12/10/2026']),
      );

      expect(draft.name, 'LECHE');
      expect(draft.price, isNull);
      expect(
        warningCodes(draft),
        containsAll([
          LabelExtractionWarningCode.missingPrice,
          LabelExtractionWarningCode.missingQuantity,
        ]),
      );
    });

    test('uses bounding boxes to read lines in visual order', () {
      final draft = parser.parse(const [
        RecognizedLabelLine(
          text: '1,99 €',
          boundingBox: LabelBoundingBox(
            left: 100,
            top: 90,
            right: 160,
            bottom: 120,
          ),
        ),
        RecognizedLabelLine(
          text: 'CAFÈ',
          boundingBox: LabelBoundingBox(
            left: 10,
            top: 10,
            right: 80,
            bottom: 40,
          ),
        ),
        RecognizedLabelLine(
          text: '250 g',
          boundingBox: LabelBoundingBox(
            left: 10,
            top: 45,
            right: 80,
            bottom: 70,
          ),
        ),
      ]);

      expect(draft.name, 'CAFÈ');
      expect(draft.price, 1.99);
      expect(draft.quantity, 250);
      expect(draft.unitType, 'g');
    });
  });
}
