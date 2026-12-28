import 'dart:async' show unawaited;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../core/database/drift_database_provider.dart';
import '../../../app/navigation/app_destination.dart';
import '../../../app/navigation/app_navigation.dart';
import '../../../app/navigation/app_navigation_scope.dart';
import '../../backup/application/backup_import_service.dart';
import '../../backup/application/backup_share_service.dart';
import '../../demo/data/demo_seed_service.dart';
import '../../persistence/data/repositories/drift_persistence_repository.dart';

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
    repository =
        widget.repository ??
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
    final l10n = context.l10n;
    final navigation =
        AppNavigationScope.maybeOf(context) ??
        AppNavigation(
          repository: repository,
          shareService: widget.shareService,
          importService: widget.importService,
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shoppingComparator)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 132,
                        ),
                    itemCount: primaryDestinations.length,
                    itemBuilder: (context, index) {
                      final destination = primaryDestinations[index];
                      return _HomeActionTile(
                        destination: destination,
                        onTap: () =>
                            navigation.openDestination(context, destination),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.moreSection,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final destination in moreDestinations)
                          ListTile(
                            leading: Icon(destination.icon),
                            title: Text(destination.label(l10n)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => navigation.openDestination(
                              context,
                              destination,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeActionTile extends StatelessWidget {
  const _HomeActionTile({required this.destination, required this.onTap});

  final AppDestination destination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = destination.label(context.l10n);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: label,
        onTap: onTap,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(destination.icon, size: 40),
                const SizedBox(height: 12),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
