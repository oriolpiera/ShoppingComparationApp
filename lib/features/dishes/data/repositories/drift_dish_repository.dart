import 'package:drift/drift.dart';

import '../../../../core/database/dao/persistence_dao.dart';
import '../../../../core/database/drift_database.dart';
import '../../domain/entities/dish.dart';
import '../../domain/entities/dish_ingredient.dart';
import '../../domain/repositories/dish_repository.dart';
import '../../domain/validation/dish_validation.dart';

class DriftDishRepository implements DishRepository {
  final PersistenceDao dao;

  DriftDishRepository(this.dao);

  @override
  Future<List<Dish>> getDishes() async {
    final dishRows = await dao.getDishes();
    final ingredientRows = await dao.getDishIngredients();
    final ingredientsByDishId = <int, List<DishIngredient>>{};

    for (final row in ingredientRows) {
      ingredientsByDishId.putIfAbsent(row.dishId, () => []).add(
            DishIngredient(
              id: row.id,
              productFamilyId: row.productFamilyId,
              quantity: row.quantity,
            ),
          );
    }

    return dishRows
        .map(
          (row) => Dish(
            id: row.id,
            name: row.nom,
            baseServings: row.baseServings,
            ingredients: ingredientsByDishId[row.id] ?? const [],
          ),
        )
        .toList();
  }

  @override
  Future<int> saveDish(Dish dish) async {
    final errors = validateDish(dish);
    if (errors.isNotEmpty) {
      throw ArgumentError(errors.join(' '));
    }

    for (final ingredient in dish.ingredients) {
      final familyRow = await dao.db.customSelect(
        'SELECT shopping_unit FROM product_family WHERE id = ? LIMIT 1;',
        variables: [Variable.withInt(ingredient.productFamilyId)],
      ).getSingleOrNull();
      final shoppingUnit = familyRow?.data['shopping_unit'] as String?;
      if (familyRow == null ||
          shoppingUnit == null ||
          shoppingUnit.trim().isEmpty) {
        throw ArgumentError(
          'Product family ${ingredient.productFamilyId} must define a Shopping Unit.',
        );
      }
    }

    return dao.db.transaction(() async {
      final int dishId;
      if (dish.id == null) {
        dishId = await dao.saveDish(
          DishTableCompanion(
            nom: Value(dish.name.trim()),
            baseServings: Value(dish.baseServings),
          ),
        );
      } else {
        dishId = dish.id!;
        await dao.saveDish(
          DishTableCompanion(
            id: Value(dishId),
            nom: Value(dish.name.trim()),
            baseServings: Value(dish.baseServings),
          ),
        );
        await dao.deleteDishIngredientsByDishId(dishId);
      }

      for (final ingredient in dish.ingredients) {
        await dao.saveDishIngredient(
          DishIngredientTableCompanion(
            dishId: Value(dishId),
            productFamilyId: Value(ingredient.productFamilyId),
            quantity: Value(ingredient.quantity),
          ),
        );
      }

      return dishId;
    });
  }

  @override
  Future<void> deleteDish(int dishId) async {
    await dao.db.transaction(() async {
      await dao.deletePlannedMealsByDishId(dishId);
      await dao.deleteDishIngredientsByDishId(dishId);
      await dao.deleteDishById(dishId);
    });
  }
}
