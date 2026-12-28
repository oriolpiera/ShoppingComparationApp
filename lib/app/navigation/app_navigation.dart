import 'package:flutter/material.dart';

import '../../features/backup/application/backup_import_service.dart';
import '../../features/backup/application/backup_share_service.dart';
import '../../features/backup/presentation/data_backup_page.dart';
import '../../features/dishes/presentation/dishes_page.dart';
import '../../features/home/presentation/pages/product_families_page.dart';
import '../../features/home/presentation/pages/product_items_page.dart';
import '../../features/home/presentation/pages/shopping_list_page.dart';
import '../../features/home/presentation/pages/supermarkets_page.dart';
import '../../features/meal_plans/presentation/meal_plans_page.dart';
import '../../features/persistence/data/repositories/drift_persistence_repository.dart';
import 'app_destination.dart';

/// Builds destination pages and navigates between top-level destinations.
class AppNavigation {
  const AppNavigation({
    required this.repository,
    this.shareService,
    this.importService,
  });

  final DriftPersistenceRepository repository;
  final BackupShareService? shareService;
  final BackupImportService? importService;

  Widget buildPage(AppDestination destination) {
    switch (destination) {
      case AppDestination.home:
        throw ArgumentError.value(
          destination,
          'destination',
          'Home is the root destination and cannot be pushed.',
        );
      case AppDestination.shoppingList:
        return ShoppingListPage(
          shoppingListRepository: repository.shoppingListRepository,
          productFamilyRepository: repository.productFamilyRepository,
        );
      case AppDestination.productItems:
        return ProductItemsPage(
          productItemRepository: repository.priceRecordRepository,
          productFamilyRepository: repository.productFamilyRepository,
          supermarketRepository: repository.supermarketRepository,
          priceRecordRepository: repository.priceRecordRepository,
        );
      case AppDestination.productFamilies:
        return ProductFamiliesPage(
          productFamilyRepository: repository.productFamilyRepository,
          productItemRepository: repository.priceRecordRepository,
          supermarketRepository: repository.supermarketRepository,
          shoppingListRepository: repository.shoppingListRepository,
        );
      case AppDestination.mealPlans:
        return MealPlansPage(
          mealPlanRepository: repository.mealPlanRepository,
          dishRepository: repository.dishRepository,
          productFamilyRepository: repository.productFamilyRepository,
          shoppingListRepository: repository.shoppingListRepository,
        );
      case AppDestination.dishes:
        return DishesPage(
          dishRepository: repository.dishRepository,
          productFamilyRepository: repository.productFamilyRepository,
        );
      case AppDestination.supermarkets:
        return SupermarketsPage(repository: repository.supermarketRepository);
      case AppDestination.dataBackup:
        return DataBackupPage(
          repository: repository.backupRepository,
          onSharePressed: shareService == null
              ? null
              : (json) => shareService!.shareBackupJson(json),
          onPickFilePressed: importService == null
              ? null
              : () => importService!.pickAndRead(),
        );
    }
  }

  /// Replaces the navigation stack with the selected destination root.
  ///
  /// Selecting the destination that is already the current root closes the
  /// drawer without changing the stack.
  void openDestination(
    BuildContext context,
    AppDestination destination, {
    AppDestination? currentDestination,
  }) {
    if (destination == currentDestination) {
      final scaffold = Scaffold.maybeOf(context);
      if (scaffold != null && scaffold.isDrawerOpen) {
        scaffold.closeDrawer();
      }
      return;
    }

    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    if (destination == AppDestination.home) return;

    navigator.push(MaterialPageRoute(builder: (_) => buildPage(destination)));
  }
}
