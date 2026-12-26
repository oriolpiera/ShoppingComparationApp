import '../entities/dish.dart';

abstract class DishRepository {
  Future<List<Dish>> getDishes();

  Future<int> saveDish(Dish dish);

  Future<void> deleteDish(int dishId);
}
