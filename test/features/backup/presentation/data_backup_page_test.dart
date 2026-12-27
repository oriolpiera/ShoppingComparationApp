import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';

import 'package:shopping_comparation_app/features/backup/application/backup_import_service.dart';
import 'package:shopping_comparation_app/features/backup/application/backup_share_service.dart';
import 'package:shopping_comparation_app/features/backup/presentation/data_backup_page.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/backup_repository.dart';

void main() {
  testWidgets('shareAction_invokesOnSharePressedWithRepositoryJson', (
    tester,
  ) async {
    final repository = _FakeBackupRepository();
    String? sharedJson;

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onSharePressed: (json) async {
            sharedJson = json;
          },
        ),
      ),
    );

    await tester.tap(find.text('Share backup file'));
    await tester.pump();

    expect(sharedJson, repository.exportedJson);
  });

  testWidgets('shareAction_showsShareReadySnackbarOnSuccess', (tester) async {
    final repository = _FakeBackupRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onSharePressed: (_) async {},
        ),
      ),
    );

    await tester.tap(find.text('Share backup file'));
    await tester.pump();

    expect(find.text('Backup file ready to share'), findsOneWidget);
  });

  testWidgets('shareAction_stillInvokesOnExportedOnSuccess', (tester) async {
    final repository = _FakeBackupRepository();
    String? exportedContents;

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onSharePressed: (_) async {},
          onExported: (contents) async {
            exportedContents = contents;
          },
        ),
      ),
    );

    await tester.tap(find.text('Share backup file'));
    await tester.pump();

    expect(exportedContents, repository.exportedJson);
  });

  testWidgets('shareAction_showsFailureSnackbarWhenOnSharePressedThrows', (
    tester,
  ) async {
    final repository = _FakeBackupRepository();
    const userMessage =
        'Could not share the backup file. Try again or use Copy JSON.';

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onSharePressed: (_) async {
            throw BackupShareException(
              const AppMessage(AppMessageCode.backupShareFailed),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Share backup file'));
    await tester.pump();

    expect(find.text(userMessage), findsOneWidget);
  });

  testWidgets('shareAction_doesNotInvokeOnExportedOnFailure', (tester) async {
    final repository = _FakeBackupRepository();
    var exportedCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onSharePressed: (_) async {
            throw BackupShareException(
              const AppMessage(AppMessageCode.backupShareFailed),
            );
          },
          onExported: (_) async {
            exportedCalls += 1;
          },
        ),
      ),
    );

    await tester.tap(find.text('Share backup file'));
    await tester.pump();

    expect(exportedCalls, 0);
  });

  testWidgets('shareAction_disablesButtonsWhileInFlight', (tester) async {
    final completer = Completer<void>();
    final repository = _FakeBackupRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onSharePressed: (_) => completer.future,
        ),
      ),
    );

    await tester.tap(find.text('Share backup file'));
    await tester.pump();

    // While the share future is pending, both buttons must be disabled.
    final inFlightShare = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Share backup file'),
    );
    final inFlightCopy = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Copy JSON to clipboard'),
    );
    expect(inFlightShare.onPressed, isNull);
    expect(inFlightCopy.onPressed, isNull);

    // Resolve and let the busy state clear.
    completer.complete();
    await tester.pumpAndSettle();

    final afterShare = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Share backup file'),
    );
    final afterCopy = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Copy JSON to clipboard'),
    );
    expect(afterShare.onPressed, isNotNull);
    expect(afterCopy.onPressed, isNotNull);
  });

  testWidgets('copyJsonAction_stillCopiesToClipboardViaInjectedCallback', (
    tester,
  ) async {
    final repository = _FakeBackupRepository();
    String? exportedContents;
    String? copiedContents;

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          copyToClipboard: (json) async {
            copiedContents = json;
          },
          onExported: (contents) async {
            exportedContents = contents;
          },
        ),
      ),
    );

    await tester.tap(find.text('Copy JSON to clipboard'));
    await tester.pump();

    expect(copiedContents, repository.exportedJson);
    expect(exportedContents, repository.exportedJson);
    expect(find.text('Backup JSON copied to clipboard'), findsOneWidget);
  });

  testWidgets('copyJsonAction_stillCopiesToClipboardViaDefaultImplementation', (
    tester,
  ) async {
    // Swap the page's default clipboard impl for a test double so we don't
    // need to mock the `flutter/platform` channel (which the test binding
    // shares with the framework's own Title / SystemChrome calls).
    final originalDefault = DataBackupPage.defaultCopyToClipboard;
    String? captured;
    DataBackupPage.defaultCopyToClipboard = (json) async {
      captured = json;
    };
    addTearDown(() {
      DataBackupPage.defaultCopyToClipboard = originalDefault;
    });

    final repository = _FakeBackupRepository();

    await tester
        .pumpWidget(MaterialApp(home: DataBackupPage(repository: repository)));

    await tester.tap(find.text('Copy JSON to clipboard'));
    await tester.pump();

    expect(captured, repository.exportedJson);
    expect(find.text('Backup JSON copied to clipboard'), findsOneWidget);
  });

  testWidgets('importAction_confirmsReplacementBeforeReplacingData', (
    tester,
  ) async {
    final repository = _FakeBackupRepository();

    await tester.pumpWidget(
      MaterialApp(home: DataBackupPage(repository: repository)),
    );

    await tester.enterText(find.byType(TextField), repository.exportedJson);

    final importButton = find.widgetWithText(FilledButton, 'Import data');
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    await tester.tap(importButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('Replace current data?'), findsOneWidget);
    expect(repository.importedPayload, isNull);

    await tester.tap(find.text('Replace data'));
    await tester.pump();

    expect(repository.importedPayload, repository.exportedJson.trim());
    expect(find.text('Backup imported successfully'), findsOneWidget);
  });

  testWidgets('importAction_requiresPastedJson', (tester) async {
    final repository = _FakeBackupRepository();

    await tester
        .pumpWidget(MaterialApp(home: DataBackupPage(repository: repository)));

    final importButton = find.widgetWithText(FilledButton, 'Import data');
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    await tester.tap(importButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace data'));
    await tester.pump();

    expect(find.text('Paste a backup JSON before importing'), findsOneWidget);
    expect(repository.importedPayload, isNull);
  });

  testWidgets('pickFileAction_invokesOnPickFilePressed', (tester) async {
    final repository = _FakeBackupRepository();
    var pickCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onPickFilePressed: () async {
            pickCalls += 1;
            return null;
          },
        ),
      ),
    );

    await tester.tap(find.text('Pick backup file'));
    await tester.pump();

    expect(pickCalls, 1);
    expect(repository.importedPayload, isNull);
  });

  testWidgets('pickFileAction_passesJsonToRepositoryAfterConfirmation', (
    tester,
  ) async {
    final repository = _FakeBackupRepository();
    const pickedJson = '''
{
  "schemaVersion": 1,
  "exportedAt": "2026-06-05T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": []
}
''';

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onPickFilePressed: () async => pickedJson,
        ),
      ),
    );

    await tester.tap(find.text('Pick backup file'));
    await tester.pumpAndSettle();

    expect(find.text('Replace current data?'), findsOneWidget);
    expect(repository.importedPayload, isNull);

    await tester.tap(find.text('Replace data'));
    await tester.pump();

    expect(repository.importedPayload, pickedJson);
    expect(find.text('Backup imported successfully'), findsOneWidget);
  });

  testWidgets('warning and confirmation mention dish replacement behavior', (
    tester,
  ) async {
    final repository = _FakeBackupRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onPickFilePressed: () async => '{}',
        ),
      ),
    );
    await tester.pumpAndSettle();

    const legacyWarning =
        'Legacy backups without dish data clear saved dishes.';
    expect(find.textContaining(legacyWarning), findsOneWidget);

    await tester.tap(find.text('Pick backup file'));
    await tester.pumpAndSettle();

    expect(find.text('Replace current data?'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining(legacyWarning),
      ),
      findsOneWidget,
    );
  });

  testWidgets('pickFileAction_isNoOpWhenPickerReturnsNull', (tester) async {
    final repository = _FakeBackupRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onPickFilePressed: () async => null,
        ),
      ),
    );

    await tester.tap(find.text('Pick backup file'));
    await tester.pumpAndSettle();

    expect(find.text('Replace current data?'), findsNothing);
    expect(repository.importedPayload, isNull);
  });

  testWidgets('pickFileAction_doesNotImportOnPickCancellation', (tester) async {
    final repository = _FakeBackupRepository();
    String? modalWasShown;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataBackupPage(
            repository: repository,
            onPickFilePressed: () async {
              modalWasShown = 'picker_called';
              return null;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pick backup file'));
    await tester.pumpAndSettle();

    expect(modalWasShown, 'picker_called');
    expect(repository.importedPayload, isNull);
    expect(find.text('Replace current data?'), findsNothing);
  });

  testWidgets('pickFileAction_showsSnackbarOnPickError', (tester) async {
    final repository = _FakeBackupRepository();
    const userMessage =
        'Could not read the selected backup file. Try again or paste the JSON manually.';

    await tester.pumpWidget(
      MaterialApp(
        home: DataBackupPage(
          repository: repository,
          onPickFilePressed: () async {
            throw BackupImportException(
              const AppMessage(AppMessageCode.backupImportReadFailed),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Pick backup file'));
    await tester.pump();

    expect(find.text(userMessage), findsOneWidget);
    expect(repository.importedPayload, isNull);
  });

  testWidgets(
    'pickFileAction_preservesTextareaOnCancelAndOverwritesOnConfirm',
    (tester) async {
      final repository = _FakeBackupRepository();
      const typed = 'I was typed by the user';
      const picked = '{"schemaVersion":1}';

      await tester.pumpWidget(
        MaterialApp(
          home: DataBackupPage(
            repository: repository,
            onPickFilePressed: () async => picked,
          ),
        ),
      );

      // Set the textarea content directly to avoid focusing the field.
      // Focusing the TextField would extend its 48px minimum tap target
      // UPWARD, covering the "Pick backup file" button and intercepting
      // the tap below. We just need text in the controller to verify
      // the cancel path does not destroy it.
      final field = tester.widget<TextField>(find.byType(TextField));
      field.controller!.text = typed;
      await tester.pump();

      await tester.tap(find.text('Pick backup file'));
      await tester.pumpAndSettle();

      expect(find.text('Replace current data?'), findsOneWidget);

      // Cancelling the confirmation must NOT destroy the user's textarea.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(repository.importedPayload, isNull);
      expect(field.controller?.text, typed);

      // Picking again and confirming must import and leave the picked
      // payload in the controller (so the user can see what was applied
      // if they look at the textarea afterwards).
      final pickButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Pick backup file'),
      );
      expect(pickButton.onPressed, isNotNull,
          reason: 'pick button must be re-enabled after a cancel');

      await tester.tap(find.text('Pick backup file'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace data'));
      await tester.pump();

      expect(repository.importedPayload, picked);
      expect(field.controller?.text, picked);
    },
  );
}

class _FakeBackupRepository implements BackupRepository {
  String? importedPayload;

  final String exportedJson = '''
{
  "schemaVersion": 1,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": []
}
''';

  @override
  Future<String> exportBackupJson() async => exportedJson;

  @override
  Future<void> importBackupJson(String jsonPayload) async {
    importedPayload = jsonPayload;
  }
}
