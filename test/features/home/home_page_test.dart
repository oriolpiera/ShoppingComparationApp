import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:shopping_comparation_app/features/home/presentation/home_page.dart';
import 'package:shopping_comparation_app/features/persistence/data/repositories/drift_persistence_repository.dart';

void main() {
  testWidgets('home shows Dishes entry that opens the dish catalog', (
    tester,
  ) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dishes'), findsOneWidget);

    await tester.tap(find.text('Dishes'));
    await tester.pumpAndSettle();

    expect(find.text('No dishes yet'), findsOneWidget);
    expect(find.byTooltip('Add dish'), findsOneWidget);
  });

  testWidgets('home shows Meal plans entry that opens meal plans', (
    tester,
  ) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Meal plans'), findsOneWidget);

    await tester.tap(find.text('Meal plans'));
    await tester.pumpAndSettle();

    expect(find.text('No meal plans yet'), findsOneWidget);
    expect(find.byTooltip('Add meal plan'), findsOneWidget);
  });
}
