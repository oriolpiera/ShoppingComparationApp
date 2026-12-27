import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';
import 'package:shopping_comparation_app/features/home/presentation/home_page.dart';
import 'package:shopping_comparation_app/features/persistence/data/repositories/drift_persistence_repository.dart';
import 'package:shopping_comparation_app/l10n/l10n.dart';

void main() {
  test('supports English and Catalan locales', () {
    final languageCodes =
        AppLocalizations.supportedLocales.map((locale) => locale.languageCode);

    expect(languageCodes, containsAll(['en', 'ca']));
  });

  test('includes diagnostic code and args in toString', () {
    const message = AppMessage(
      AppMessageCode.shoppingPreviewMissingDish,
      {'dishId': 99, 'count': 2},
    );

    expect(message.toString(), contains('shoppingPreviewMissingDish'));
    expect(message.toString(), contains('dishId'));
    expect(message.toString(), contains('99'));
  });

  test('localizes domain messages to Catalan', () {
    final l10n = lookupAppLocalizations(const Locale('ca'));

    expect(
      localizeAppMessage(
        l10n,
        const AppMessage(AppMessageCode.dishNameRequired),
      ),
      'El nom del plat és obligatori.',
    );
    expect(
      localizeAppMessage(
        l10n,
        const AppMessage(
          AppMessageCode.shoppingPreviewMissingDish,
          {'dishId': 99, 'count': 2},
        ),
      ),
      "S'ha omès el plat #99, que no existeix, per a 2 menjars planificats.",
    );
    expect(
      localizeAppMessage(
        l10n,
        const AppMessage(
          AppMessageCode.shoppingPreviewMissingDish,
          {'dishId': 99, 'count': 1},
        ),
      ),
      "S'ha omès el plat #99, que no existeix, per a 1 menjar planificat.",
    );
  });

  testWidgets('falls back to English for unsupported device locale', (
    tester,
  ) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: supportedAppLocales,
        home: HomePage(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shopping Comparator'), findsOneWidget);
    expect(find.text('Comparador de la compra'), findsNothing);
  });

  testWidgets('renders the Catalan UI when locale is ca', (tester) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ca'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomePage(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Comparador de la compra'), findsOneWidget);
    expect(find.text('Supermercats'), findsOneWidget);
    expect(find.text('Famílies de productes'), findsOneWidget);
    expect(find.text('Llista de la compra'), findsOneWidget);

    await tester.tap(find.text('Plats'));
    await tester.pumpAndSettle();

    expect(find.text('Encara no hi ha plats'), findsOneWidget);
    expect(find.byTooltip('Afegeix un plat'), findsOneWidget);
  });
}
