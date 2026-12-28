import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/app/navigation/app_navigation.dart';
import 'package:shopping_comparation_app/app/navigation/app_navigation_scope.dart';
import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:shopping_comparation_app/features/home/presentation/home_page.dart';
import 'package:shopping_comparation_app/features/persistence/data/repositories/drift_persistence_repository.dart';

void main() {
  testWidgets('home primary tiles expose an accessibility tap action', (
    tester,
  ) async {
    final semanticsHandle = tester.ensureSemantics();
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    await tester.pumpWidget(
      MaterialApp(home: HomePage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.bySemanticsLabel('Dishes')),
      isSemantics(label: 'Dishes', isButton: true, hasTapAction: true),
    );

    tester.semantics.tap(find.semantics.byLabel('Dishes'));
    await tester.pumpAndSettle();
    expect(find.text('No dishes yet'), findsOneWidget);
    semanticsHandle.dispose();
  });

  testWidgets('home shows primary action grid and grouped More section', (
    tester,
  ) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    await tester.pumpWidget(
      MaterialApp(home: HomePage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
    for (final label in [
      'Shopping list',
      'Product items',
      'Product families',
      'Meal plans',
      'Dishes',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('More'), findsOneWidget);
    expect(find.text('Supermarkets'), findsOneWidget);
    expect(find.text('Data backup'), findsOneWidget);
  });

  testWidgets('drawer navigates between destinations and replaces the stack', (
    tester,
  ) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);
    final navigation = AppNavigation(repository: repository);

    await tester.pumpWidget(
      AppNavigationScope(
        navigation: navigation,
        child: MaterialApp(home: HomePage(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dishes'));
    await tester.pumpAndSettle();
    expect(find.text('No dishes yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Drawer), matching: find.text('Home')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Shopping list'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Shopping list'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('More'), findsOneWidget);
    expect(find.text('No dishes yet'), findsNothing);
  });

  testWidgets('selecting the current destination from the drawer is a no-op', (
    tester,
  ) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);
    final navigation = AppNavigation(repository: repository);

    await tester.pumpWidget(
      AppNavigationScope(
        navigation: navigation,
        child: MaterialApp(home: HomePage(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dishes'));
    await tester.pumpAndSettle();
    expect(find.text('No dishes yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Dishes')),
    );
    await tester.pumpAndSettle();

    expect(find.text('No dishes yet'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('More'), findsOneWidget);
  });

  testWidgets('home shows Dishes entry that opens the dish catalog', (
    tester,
  ) async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftPersistenceRepository.fromDatabase(db);

    await tester.pumpWidget(
      MaterialApp(home: HomePage(repository: repository)),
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
      MaterialApp(home: HomePage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Meal plans'), findsOneWidget);

    await tester.tap(find.text('Meal plans'));
    await tester.pumpAndSettle();

    expect(find.text('No meal plans yet'), findsOneWidget);
    expect(find.byTooltip('Add meal plan'), findsOneWidget);
  });
}
