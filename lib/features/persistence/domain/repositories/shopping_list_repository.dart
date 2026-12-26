import '../entities/shopping_list_entry.dart';
import '../shopping_list_optimizer.dart';

abstract class ShoppingListRepository {
  Future<List<ShoppingListEntry>> getShoppingNeedEntries();

  Future<int> saveShoppingNeedEntry(ShoppingListEntry entry);

  Future<int> addOrIncrementShoppingNeedEntry({
    required int productFamilyId,
    int quantity = 1,
  });

  Future<void> addOrIncrementShoppingNeedEntries({
    required List<ShoppingNeedIncrement> increments,
  });

  Future<void> deleteShoppingNeedEntries(List<int> entryIds);

  Future<ShoppingOptimizationResult> getOptimizedShoppingNeedEntries();
}
