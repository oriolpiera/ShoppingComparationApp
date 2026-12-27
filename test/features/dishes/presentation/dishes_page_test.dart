import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/dishes/domain/repositories/dish_repository.dart';
import 'package:shopping_comparation_app/features/dishes/presentation/dishes_page.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';

void main() {
  testWidgets('lists dishes with base servings and ingredient summary', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Pasta',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 0.5),
            DishIngredient(productFamilyId: 2, quantity: 1),
          ],
        ),
      ],
    );
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(
          id: 1,
          name: 'Flour',
          shoppingUnit: 'kilogram',
        ),
        ProductFamily(
          id: 2,
          name: 'Milk',
          shoppingUnit: 'liter',
        ),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    expect(find.text('Pasta'), findsOneWidget);
    expect(find.textContaining('Base servings: 2'), findsOneWidget);
    expect(find.textContaining('Flour 0.5 kg'), findsOneWidget);
    expect(find.textContaining('Milk 1 L'), findsOneWidget);
  });

  testWidgets('creates a dish and a missing product family on the fly', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 10, name: 'Milk', shoppingUnit: 'liter'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    expect(find.text('No dishes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add dish'), findsOneWidget);

    await tester.enterText(_textFieldWithLabel('Name'), 'Pancakes');
    await tester.enterText(_textFieldWithLabel('Base servings'), '3');

    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Flour',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create new family'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create family'));
    await tester.pumpAndSettle();

    expect(find.text('Flour'), findsOneWidget);
    expect(
      familyRepository.savedFamilies.map((family) => family.name).toList(),
      ['Flour'],
    );
    expect(familyRepository.savedFamilies.single.name, 'Flour');
    expect(familyRepository.savedFamilies.single.shoppingUnit, 'kilogram');

    await tester.enterText(_textFieldWithLabel('Quantity'), '0.5');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(dishRepository.savedDishes, hasLength(1));
    final saved = dishRepository.savedDishes.single;
    expect(saved.name, 'Pancakes');
    expect(saved.baseServings, 3);
    expect(saved.ingredients, hasLength(1));
    expect(saved.ingredients.single.productFamilyId, 11);
    expect(saved.ingredients.single.quantity, 0.5);

    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.textContaining('Base servings: 3'), findsOneWidget);
  });

  testWidgets('ignores repeated Save taps while a dish write is in flight', (
    tester,
  ) async {
    final gate = Completer<void>();
    final dishRepository = _FakeDishRepository(
      onSaveDish: (_) => gate.future,
    );
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(_textFieldWithLabel('Name'), 'Bread');
    await tester.enterText(_textFieldWithLabel('Base servings'), '1');
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Flour',
    );
    await tester.enterText(_textFieldWithLabel('Quantity'), '2');

    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pump();

    expect(dishRepository.savedDishes, hasLength(1));
    final saveButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Save'),
    );
    expect(saveButton.onPressed, isNull);

    gate.complete();
    await tester.pumpAndSettle();
    expect(dishRepository.dishes, hasLength(1));
  });

  testWidgets('ignores repeated Create family taps while creating', (
    tester,
  ) async {
    final gate = Completer<void>();
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository(
      onSaveProductFamily: (_) => gate.future,
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Flour',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create new family'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create family'));
    await tester.tap(
      find.widgetWithText(FilledButton, 'Create family'),
      warnIfMissed: false,
    );
    await tester.pump();

    expect(familyRepository.savedFamilies, hasLength(1));
    final createButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Create family'),
    );
    expect(createButton.onPressed, isNull);
    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Select product family'))
          .enabled,
      isFalse,
    );

    gate.complete();
    await tester.pumpAndSettle();
    expect(familyRepository.families, hasLength(1));
  });

  testWidgets(
    'keeps later ingredient family creation when an earlier row is removed',
    (tester) async {
      final gate = Completer<void>();
      final dishRepository = _FakeDishRepository();
      final familyRepository = _FakeProductFamilyRepository(
        onSaveProductFamily: (_) => gate.future,
      );

      await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(_textFieldWithLabel('Name'), 'Pancakes');
      await tester.enterText(_textFieldWithLabel('Base servings'), '2');
      await tester.tap(find.text('Add ingredient'));
      await tester.pumpAndSettle();

      final familyFields = find.ancestor(
        of: find.text('Select product family'),
        matching: find.byType(TextField),
      );
      expect(familyFields, findsNWidgets(2));
      await tester.enterText(familyFields.last, 'Flour');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create new family'));
      await tester.pumpAndSettle();
      final createButton = find.widgetWithText(FilledButton, 'Create family');
      await tester.ensureVisible(createButton);
      await tester.pumpAndSettle();
      await tester.tap(createButton);
      await tester.pump();

      final removeFirst = find.byTooltip('Remove ingredient').first;
      await tester.ensureVisible(removeFirst);
      await tester.pumpAndSettle();
      await tester.tap(removeFirst);
      await tester.pump();

      gate.complete();
      await tester.pumpAndSettle();

      await tester.enterText(_textFieldWithLabel('Quantity'), '0.5');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(dishRepository.savedDishes, hasLength(1));
      final saved = dishRepository.savedDishes.single;
      expect(saved.ingredients, hasLength(1));
      expect(saved.ingredients.single.productFamilyId, 1);
      expect(saved.ingredients.single.quantity, 0.5);
    },
  );

  testWidgets('selects an existing family from normalized suggestions', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(_textFieldWithLabel('Name'), 'Bread');
    await tester.enterText(_textFieldWithLabel('Base servings'), '1');

    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'flo',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flour').last);
    await tester.pumpAndSettle();

    await tester.enterText(_textFieldWithLabel('Quantity'), '2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(dishRepository.savedDishes, hasLength(1));
    expect(dishRepository.savedDishes.single.ingredients.single.productFamilyId,
        1);
    expect(dishRepository.savedDishes.single.ingredients.single.quantity, 2);
    expect(familyRepository.savedFamilies, isEmpty);
  });

  testWidgets('commits a highlighted family suggestion on keyboard submit', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(_textFieldWithLabel('Name'), 'Bread');
    await tester.enterText(_textFieldWithLabel('Base servings'), '1');
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'flo',
    );
    await tester.pumpAndSettle();

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Select product family'))
          .controller!
          .text,
      'Flour',
    );
    await tester.enterText(_textFieldWithLabel('Quantity'), '2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(dishRepository.savedDishes, hasLength(1));
    expect(dishRepository.savedDishes.single.ingredients.single.productFamilyId,
        1);
  });

  testWidgets('blocks saving invalid dishes with clear validation feedback', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository();

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Dish name is required.'), findsOneWidget);
    expect(
      find.text('Base servings must be a positive whole number.'),
      findsOneWidget,
    );
    expect(
      find.text('Select a product family for every ingredient.'),
      findsOneWidget,
    );
    expect(
      find.text('Ingredient quantity must be greater than zero.'),
      findsOneWidget,
    );
    expect(dishRepository.savedDishes, isEmpty);
    expect(find.text('Add dish'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove ingredient'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Add at least one ingredient.'), findsOneWidget);
    expect(dishRepository.savedDishes, isEmpty);
  });

  testWidgets('rejects an ingredient family without a Shopping Unit', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Mystery'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(_textFieldWithLabel('Name'), 'Stew');
    await tester.enterText(_textFieldWithLabel('Base servings'), '2');

    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Mystery',
    );
    await tester.enterText(_textFieldWithLabel('Quantity'), '1');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Select a product family with a Shopping Unit for every ingredient.',
      ),
      findsOneWidget,
    );
    expect(dishRepository.savedDishes, isEmpty);
    expect(find.text('Add dish'), findsOneWidget);
  });

  testWidgets('keeps entered values and shows retry message on save failure', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository(
      onSaveDish: (_) async => throw StateError('disk full'),
    );
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(_textFieldWithLabel('Name'), 'Bread');
    await tester.enterText(_textFieldWithLabel('Base servings'), '1');
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Flour',
    );
    await tester.enterText(_textFieldWithLabel('Quantity'), '2');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save dish. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Add dish'), findsOneWidget);
    expect(dishRepository.dishes, isEmpty);
    expect(
      tester.widget<TextField>(_textFieldWithLabel('Name')).controller!.text,
      'Bread',
    );
    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Base servings'))
          .controller!
          .text,
      '1',
    );
    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Quantity'))
          .controller!
          .text,
      '2',
    );
  });

  testWidgets('shows retry message when deleting a dish fails', (tester) async {
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Toast',
          baseServings: 1,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 1),
          ],
        ),
      ],
      onDeleteDish: (_) async => throw StateError('disk error'),
    );
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Bread', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Toast'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not delete dish. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Edit dish'), findsOneWidget);
    expect(dishRepository.dishes, hasLength(1));
  });

  testWidgets('shows retry error inline when family creation fails', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository(
      onSaveProductFamily: (_) async => throw StateError('write failed'),
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Flour',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create new family'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create family'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not create product family. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Create new family'), findsOneWidget);
    expect(familyRepository.families, isEmpty);
    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Select product family'))
          .controller!
          .text,
      'Flour',
    );
  });

  testWidgets('creates a new family with the selected shopping unit', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository();

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Eggs',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create new family'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('piece').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create family'));
    await tester.pumpAndSettle();

    expect(familyRepository.savedFamilies, hasLength(1));
    expect(familyRepository.savedFamilies.single.shoppingUnit, 'piece');
    expect(familyRepository.savedFamilies.single.purchaseMode, 'piece');
    expect(find.text('Eggs'), findsOneWidget);
  });

  testWidgets('reloads existing family units when duplicate creates are found',
      (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository();

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    familyRepository.families.add(
      const ProductFamily(
        id: 42,
        name: 'Eggs',
        shoppingUnit: 'piece',
        purchaseMode: 'piece',
      ),
    );

    await tester.enterText(_textFieldWithLabel('Name'), 'Omelette');
    await tester.enterText(_textFieldWithLabel('Base servings'), '1');
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      'Eggs',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create new family'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create family'));
    await tester.pumpAndSettle();

    expect(familyRepository.savedFamilies, isEmpty);
    expect(find.text('Eggs'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(_textFieldWithLabel('Quantity'))
          .decoration
          ?.suffixText,
      'piece',
    );

    await tester.enterText(_textFieldWithLabel('Quantity'), '2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(dishRepository.savedDishes, hasLength(1));
    final saved = dishRepository.savedDishes.single;
    expect(saved.ingredients.single.productFamilyId, 42);
    expect(saved.ingredients.single.quantity, 2);
  });

  testWidgets('does not offer creation when the family already exists', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository();
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(_textFieldWithLabel('Name'), 'Bread');
    await tester.enterText(_textFieldWithLabel('Base servings'), '1');
    await tester.enterText(
      _textFieldWithLabel('Select product family'),
      '  flour ',
    );
    await tester.pumpAndSettle();

    expect(find.text('Create new family'), findsNothing);

    await tester.enterText(_textFieldWithLabel('Quantity'), '2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(familyRepository.savedFamilies, isEmpty);
    expect(dishRepository.savedDishes.single.ingredients.single.productFamilyId,
        1);
  });

  testWidgets('edits and deletes an existing dish', (tester) async {
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Toast',
          baseServings: 1,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 1),
          ],
        ),
      ],
    );
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Bread', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Toast'));
    await tester.pumpAndSettle();
    expect(find.text('Edit dish'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);

    await tester.enterText(_textFieldWithLabel('Name'), 'Cheese toast');
    await tester.enterText(_textFieldWithLabel('Base servings'), '2');
    await tester.enterText(_textFieldWithLabel('Quantity'), '2.5');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(dishRepository.savedDishes, hasLength(1));
    final saved = dishRepository.savedDishes.single;
    expect(saved.id, 1);
    expect(saved.name, 'Cheese toast');
    expect(saved.baseServings, 2);
    expect(saved.ingredients.single.quantity, 2.5);

    expect(find.text('Cheese toast'), findsOneWidget);

    await tester.tap(find.text('Cheese toast'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete dish?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(dishRepository.dishes, hasLength(1));
    expect(dishRepository.dishes.single.isActive, isFalse);
    expect(find.text('No dishes yet'), findsOneWidget);
  });

  testWidgets('filters dishes by active status with active default', (
    tester,
  ) async {
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Pancakes',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 1),
          ],
        ),
        const Dish(
          id: 2,
          name: 'Old soup',
          baseServings: 2,
          isActive: false,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 1),
          ],
        ),
      ],
    );
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Flour', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.text('Old soup'), findsNothing);

    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();

    expect(find.text('Pancakes'), findsNothing);
    expect(find.text('Old soup'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.text('Old soup'), findsOneWidget);
  });

  testWidgets('edits active status from the dish form', (tester) async {
    final dishRepository = _FakeDishRepository(
      dishes: [
        const Dish(
          id: 1,
          name: 'Toast',
          baseServings: 1,
          ingredients: [
            DishIngredient(productFamilyId: 1, quantity: 1),
          ],
        ),
      ],
    );
    final familyRepository = _FakeProductFamilyRepository(
      families: const [
        ProductFamily(id: 1, name: 'Bread', shoppingUnit: 'kilogram'),
      ],
    );

    await tester.pumpWidget(_buildApp(dishRepository, familyRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Toast'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(dishRepository.savedDishes.single.isActive, isFalse);
    expect(find.text('No dishes yet'), findsOneWidget);

    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();
    expect(find.text('Toast'), findsOneWidget);
  });
}

Widget _buildApp(
  DishRepository dishRepository,
  ProductFamilyRepository productFamilyRepository,
) {
  return MaterialApp(
    home: DishesPage(
      dishRepository: dishRepository,
      productFamilyRepository: productFamilyRepository,
    ),
  );
}

Finder _textFieldWithLabel(String label) {
  return find.ancestor(
    of: find.text(label),
    matching: find.byType(TextField),
  );
}

class _FakeDishRepository implements DishRepository {
  _FakeDishRepository({
    List<Dish>? dishes,
    this.onSaveDish,
    this.onDeleteDish,
  }) : dishes = List<Dish>.of(dishes ?? const []);

  final List<Dish> dishes;
  final List<Dish> savedDishes = [];
  final Future<void> Function(Dish dish)? onSaveDish;
  final Future<void> Function(int dishId)? onDeleteDish;
  int _nextId = 1;

  @override
  Future<List<Dish>> getDishes() async {
    final copy = List<Dish>.of(dishes)
      ..sort((a, b) => a.name.compareTo(b.name));
    return copy;
  }

  @override
  Future<int> saveDish(Dish dish) async {
    savedDishes.add(dish);
    if (onSaveDish != null) {
      await onSaveDish!(dish);
    }
    final id = dish.id ?? _nextId++;
    final stored = Dish(
      id: id,
      name: dish.name,
      baseServings: dish.baseServings,
      isActive: dish.isActive,
      ingredients: List<DishIngredient>.of(dish.ingredients),
    );
    final index = dishes.indexWhere((existing) => existing.id == id);
    if (index >= 0) {
      dishes[index] = stored;
    } else {
      dishes.add(stored);
    }
    return id;
  }

  @override
  Future<void> deleteDish(int dishId) async {
    if (onDeleteDish != null) {
      await onDeleteDish!(dishId);
    }
    final index = dishes.indexWhere((dish) => dish.id == dishId);
    if (index < 0) return;
    final dish = dishes[index];
    dishes[index] = Dish(
      id: dish.id,
      name: dish.name,
      baseServings: dish.baseServings,
      isActive: false,
      ingredients: dish.ingredients,
    );
  }
}

class _FakeProductFamilyRepository implements ProductFamilyRepository {
  _FakeProductFamilyRepository({
    List<ProductFamily>? families,
    this.onSaveProductFamily,
  }) : families = List<ProductFamily>.of(families ?? const []) {
    _nextId = this.families.fold<int>(1, (nextId, family) {
      final id = family.id ?? 0;
      return id >= nextId ? id + 1 : nextId;
    });
  }

  final List<ProductFamily> families;
  final List<ProductFamily> savedFamilies = [];
  final Future<void> Function(ProductFamily family)? onSaveProductFamily;
  late int _nextId;

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async {
    if (!onlyActive) return List<ProductFamily>.of(families);
    return families.where((family) => family.isActive).toList();
  }

  @override
  Future<int> saveProductFamily(ProductFamily family) async {
    savedFamilies.add(family);
    if (onSaveProductFamily != null) {
      await onSaveProductFamily!(family);
    }
    final id = family.id ?? _nextId++;
    final stored = ProductFamily(
      id: id,
      name: family.name,
      isActive: family.isActive,
      shoppingUnit: family.shoppingUnit,
      purchaseMode: family.purchaseMode,
    );
    final index = families.indexWhere((existing) => existing.id == id);
    if (index >= 0) {
      families[index] = stored;
    } else {
      families.add(stored);
    }
    return id;
  }

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async {
    final target = familyName.trim().toLowerCase();
    for (final family in families) {
      if (family.isActive && family.name.trim().toLowerCase() == target) {
        return family.id;
      }
    }
    return null;
  }

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async {
    final existing = await findProductFamilyIdByName(familyName);
    if (existing != null) return existing;
    return saveProductFamily(ProductFamily(name: familyName));
  }

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() =>
      getProductFamilies();
}
