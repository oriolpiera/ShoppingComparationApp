import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../core/database/drift_database_provider.dart';
import '../features/backup/application/backup_import_service.dart';
import '../features/backup/application/backup_share_service.dart';
import '../features/backup/data/file_picker_port_impl.dart';
import '../features/backup/data/file_reader_port_impl.dart';
import '../features/backup/data/file_writer_port_impl.dart';
import '../features/backup/data/path_provider_port_impl.dart';
import '../features/backup/data/share_plus_gateway.dart';
import '../features/backup/data/system_clock.dart';
import '../features/home/presentation/home_page.dart';
import '../features/persistence/data/repositories/drift_persistence_repository.dart';
import 'navigation/app_navigation.dart';
import 'navigation/app_navigation_scope.dart';

class PriceComparatorApp extends StatefulWidget {
  const PriceComparatorApp({super.key, this.shareService, this.importService});

  /// Optional override for the backup share service. When null, a default
  /// service is built using the production [SystemClock],
  /// [PathProviderPortImpl], [SharePlusGateway], and [FileWriterPortImpl].
  final BackupShareService? shareService;

  /// Optional override for the backup import service. When null, a default
  /// service is built using the production [FilePickerPortImpl] and
  /// [FileReaderPortImpl].
  final BackupImportService? importService;

  @override
  State<PriceComparatorApp> createState() => _PriceComparatorAppState();
}

class _PriceComparatorAppState extends State<PriceComparatorApp> {
  late final DriftPersistenceRepository _repository;
  late final AppNavigation _navigation;

  @override
  void initState() {
    super.initState();
    _repository = DriftPersistenceRepository.fromDatabase(
      AppDriftDatabaseProvider.instance,
    );
    _navigation = AppNavigation(
      repository: _repository,
      shareService: widget.shareService ?? _defaultShareService(),
      importService: widget.importService ?? _defaultImportService(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppNavigationScope(
      navigation: _navigation,
      child: MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        theme: ThemeData(useMaterial3: true),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: supportedAppLocales,
        home: HomePage(
          repository: _repository,
          shareService: _navigation.shareService,
          importService: _navigation.importService,
        ),
      ),
    );
  }
}

BackupShareService _defaultShareService() => BackupShareService(
  clock: const SystemClock(),
  pathProvider: const PathProviderPortImpl(),
  shareGateway: const SharePlusGateway(),
  fileWriter: const FileWriterPortImpl(),
);

BackupImportService _defaultImportService() => BackupImportService(
  filePicker: const FilePickerPortImpl(),
  fileReader: const FileReaderPortImpl(),
);
