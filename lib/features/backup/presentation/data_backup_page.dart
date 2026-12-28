import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/navigation/app_destination.dart';
import '../../../app/navigation/app_navigation_drawer.dart';
import '../../../l10n/l10n.dart';
import '../../persistence/domain/repositories/backup_repository.dart';
import '../application/backup_import_service.dart';
import '../application/backup_share_service.dart';

class DataBackupPage extends StatefulWidget {
  const DataBackupPage({
    super.key,
    required this.repository,
    this.onExported,
    this.copyToClipboard,
    this.onSharePressed,
    this.onPickFilePressed,
  });

  final BackupRepository repository;

  /// Optional async callback invoked after a successful share with the JSON
  /// payload that was handed to the share sheet.
  final Future<void> Function(String jsonPayload)? onExported;

  /// Optional async callback invoked for the secondary "Copy JSON" action.
  /// When null, the page uses [defaultCopyToClipboard] as a default.
  final Future<void> Function(String jsonPayload)? copyToClipboard;

  /// Optional async callback invoked when the primary "Share backup file"
  /// button is tapped. The page hands the JSON payload; the caller is
  /// responsible for staging the file and presenting the share sheet
  /// (typically via [BackupShareService]). The page also calls [onExported]
  /// after a successful share.
  final Future<void> Function(String jsonPayload)? onSharePressed;

  /// Optional async callback invoked when the primary "Pick backup file"
  /// button is tapped. The callback is expected to open the OS file picker
  /// and read the chosen file (typically via [BackupImportService]) and
  /// return its JSON contents, or `null` if the user cancelled.
  ///
  /// When the callback throws a [BackupImportException] (or any other
  /// error), the page shows the exception's user-facing message in a
  /// snackbar and leaves the existing textarea unchanged.
  final Future<String?> Function()? onPickFilePressed;

  /// Default implementation used by the secondary "Copy JSON" action when
  /// no [copyToClipboard] is provided. Tests can override this to avoid the
  /// platform `Clipboard.setData` channel; production wiring leaves it
  /// untouched.
  @visibleForTesting
  static Future<void> Function(String jsonPayload) defaultCopyToClipboard =
      (json) => Clipboard.setData(ClipboardData(text: json));

  @override
  State<DataBackupPage> createState() => _DataBackupPageState();
}

class _DataBackupPageState extends State<DataBackupPage> {
  bool _isBusy = false;
  final TextEditingController _importController = TextEditingController();

  @override
  void dispose() {
    _importController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      drawer: appNavigationDrawer(
        context,
        currentDestination: AppDestination.dataBackup,
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
        title: Text(l10n.dataBackup),
        actions: const [AppNavigationMenuButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.backupExportDescription,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _isBusy ? null : _shareBackup,
                    icon: const Icon(Icons.ios_share),
                    label: Text(l10n.shareBackupFile),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _isBusy ? null : _exportData,
                    child: Text(l10n.copyJsonToClipboard),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.backupImportDescription,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: _isBusy || widget.onPickFilePressed == null
                        ? null
                        : _pickAndImport,
                    icon: const Icon(Icons.folder_open_outlined),
                    label: Text(l10n.pickBackupFile),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.orPasteJsonContents,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _importController,
                    minLines: 8,
                    maxLines: 14,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      alignLabelWithHint: true,
                      labelText: l10n.backupJson,
                      hintText: '{\n  "schemaVersion": 2,\n  ...\n}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: _isBusy ? null : _confirmImport,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(l10n.importData),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.backupImportWarning,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isBusy) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }

  Future<void> _shareBackup() async {
    await _runBusyAction(() async {
      final backupJson = await widget.repository.exportBackupJson();
      final share = widget.onSharePressed;
      if (share != null) {
        await share(backupJson);
      }
      if (!mounted) return;
      if (widget.onExported != null) {
        await widget.onExported!(backupJson);
      }
      if (!mounted) return;
      _showMessage(context.l10n.backupFileReadyToShare);
    });
  }

  Future<void> _exportData() async {
    await _runBusyAction(() async {
      final backupJson = await widget.repository.exportBackupJson();
      final copyToClipboard =
          widget.copyToClipboard ?? DataBackupPage.defaultCopyToClipboard;
      await copyToClipboard(backupJson);
      if (widget.onExported != null) {
        await widget.onExported!(backupJson);
      }

      if (!mounted) return;
      _showMessage(context.l10n.backupJsonCopied);
    });
  }

  Future<void> _confirmImport() async {
    final confirmed = await _confirmReplacement();
    if (confirmed != true) return;

    await _runBusyAction(() async {
      final contents = _importController.text.trim();
      if (contents.isEmpty) {
        if (!mounted) return;
        _showMessage(context.l10n.pasteBackupBeforeImport);
        return;
      }

      await widget.repository.importBackupJson(contents);
      if (!mounted) return;
      _showMessage(context.l10n.backupImportedSuccessfully);
    });
  }

  Future<void> _pickAndImport() async {
    final picker = widget.onPickFilePressed;
    if (picker == null) return;

    await _runBusyAction(() async {
      final json = await picker();
      if (json == null) return;
      if (!mounted) return;

      final confirmed = await _confirmReplacement();
      if (confirmed != true) return;

      await widget.repository.importBackupJson(json);
      if (!mounted) return;
      _importController.text = json;
      _showMessage(context.l10n.backupImportedSuccessfully);
    });
  }

  Future<bool> _confirmReplacement() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.replaceCurrentDataTitle),
          content: Text(context.l10n.replaceCurrentDataBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.replaceData),
            ),
          ],
        );
      },
    );
    return confirmed == true;
  }

  Future<T?> _runBusyAction<T>(Future<T> Function() action) async {
    if (_isBusy) return null;

    setState(() => _isBusy = true);
    try {
      return await action();
    } on FormatException catch (error) {
      if (!mounted) return null;
      _showMessage(context.l10n.invalidBackupFile(error.message));
      return null;
    } on BackupShareException catch (error) {
      if (!mounted) return null;
      _showMessage(localizeAppMessage(context.l10n, error.message));
      return null;
    } on BackupImportException catch (error) {
      if (!mounted) return null;
      _showMessage(localizeAppMessage(context.l10n, error.message));
      return null;
    } catch (error) {
      if (!mounted) return null;
      _showMessage(context.l10n.backupActionFailed('$error'));
      return null;
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
