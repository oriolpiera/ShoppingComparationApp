import 'dart:async' show unawaited;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../core/database/drift_database_provider.dart';
import '../../backup/application/backup_import_service.dart';
import '../../backup/application/backup_share_service.dart';
import '../../backup/presentation/data_backup_page.dart';
import '../../demo/data/demo_seed_service.dart';
import '../../dishes/presentation/dishes_page.dart';
import '../../meal_plans/presentation/meal_plans_page.dart';
import '../../persistence/data/repositories/drift_persistence_repository.dart';
import 'pages/product_families_page.dart';
import 'pages/product_items_page.dart';
import 'pages/shopping_list_page.dart';
import 'pages/supermarkets_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.shareService,
    this.importService,
    this.repository,
  });

  /// Optional repository override used by tests.
  final DriftPersistenceRepository? repository;

  /// Service used by the Data Backup page to share the exported JSON as
  /// a file. When null, the page falls back to its clipboard-only path.
  final BackupShareService? shareService;

  /// Service used by the Data Backup page to import a backup from a file
  /// picked through the OS file picker. When null, the page hides the
  /// "Pick backup file" button and keeps only the paste-based flow.
  final BackupImportService? importService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _isWebPreview = bool.fromEnvironment('WEB_PREVIEW');

  late final DriftPersistenceRepository repository;

  @override
  void initState() {
    super.initState();
    repository = widget.repository ??
        DriftPersistenceRepository.fromDatabase(
          AppDriftDatabaseProvider.instance,
        );
    if (_isWebPreview || kDebugMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          DemoSeedService(
            supermarketRepository: repository.supermarketRepository,
            productFamilyRepository: repository.productFamilyRepository,
            productItemRepository: repository.priceRecordRepository,
            shoppingListRepository: repository.shoppingListRepository,
          ).seed(),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shareService = widget.shareService;
    final importService = widget.importService;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shoppingComparator)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.store_outlined),
            title: Text(l10n.supermarkets),
            onTap: () => _open(context,
                SupermarketsPage(repository: repository.supermarketRepository)),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.productFamilies),
            onTap: () => _open(
              context,
              ProductFamiliesPage(
                productFamilyRepository: repository.productFamilyRepository,
                productItemRepository: repository.priceRecordRepository,
                supermarketRepository: repository.supermarketRepository,
                shoppingListRepository: repository.shoppingListRepository,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.restaurant_menu_outlined),
            title: Text(l10n.dishes),
            onTap: () => _open(
              context,
              DishesPage(
                dishRepository: repository.dishRepository,
                productFamilyRepository: repository.productFamilyRepository,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(l10n.mealPlans),
            onTap: () => _open(
              context,
              MealPlansPage(
                mealPlanRepository: repository.mealPlanRepository,
                dishRepository: repository.dishRepository,
                productFamilyRepository: repository.productFamilyRepository,
                shoppingListRepository: repository.shoppingListRepository,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.list_alt_outlined),
            title: Text(l10n.shoppingList),
            onTap: () => _open(
              context,
              ShoppingListPage(
                shoppingListRepository: repository.shoppingListRepository,
                productFamilyRepository: repository.productFamilyRepository,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: Text(l10n.productItems),
            onTap: () => _open(
                context,
                ProductItemsPage(
                  productItemRepository: repository.priceRecordRepository,
                  productFamilyRepository: repository.productFamilyRepository,
                  supermarketRepository: repository.supermarketRepository,
                  priceRecordRepository: repository.priceRecordRepository,
                )),
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(l10n.dataBackup),
            onTap: () => _open(
              context,
              DataBackupPage(
                repository: repository.backupRepository,
                onSharePressed: shareService == null
                    ? null
                    : (json) => shareService.shareBackupJson(json),
                onPickFilePressed: importService == null
                    ? null
                    : () => importService.pickAndRead(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}
