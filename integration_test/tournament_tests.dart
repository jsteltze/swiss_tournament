// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_flutter/components/app_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:swiss_tournament/data/player.dart';
import 'package:swiss_tournament/data/tournament.dart';
import 'package:swiss_tournament/data/tournament_storage_db.dart';
import 'package:swiss_tournament/main.dart';
import 'package:swiss_tournament/tournament_details_page.dart';

import 'widgettesterx.dart';

/// Helper to create a new tournament via UI.
Future<void> createTournamentHelper(
  WidgetTester tester, {
  String title = 'Grand Tournament',
  String rounds = '5',
}) async {
  final fab = find.byType(FloatingActionButton);
  expect(fab, findsOneWidget);
  await tester.tap(fab);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));

  final titleField = find.widgetWithText(TextFormField, 'Tournament title');
  final roundsField = find.widgetWithText(TextFormField, 'Number of rounds');
  await tester.enterText(titleField, title);
  await tester.enterText(roundsField, rounds);
  await tester.pump();

  final saveButton = find.text('Save');
  await tester.tap(saveButton);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));

  // Check success snackbar
  await tester.checkSnackbar('Tournament "$title" added');
}

/// Helper to add multiple players via UI.
Future<void> addPlayersHelper(
  WidgetTester tester,
  List<Map<String, String>> players,
) async {
  for (final player in players) {
    await tester.clickFAB('Add Player');

    final nameField = find.widgetWithText(TextFormField, 'Player name');
    final ratingField = find.widgetWithText(TextFormField, 'Player rating');

    await tester.enterText(nameField, player['name']!);
    await tester.enterText(ratingField, player['rating']!);
    await tester.pump();

    await tester.clickButton('Save');
  }
}

Future<void> selectMainMenu(WidgetTester tester, String menu) async {
  // Open main app popup menu in AppBar
  final menuButton = find.byType(PopupMenuButton<String>);
  expect(menuButton, findsOneWidget);
  await tester.tap(menuButton);
  await tester.pumpAndSettle();

  // Tap menu option
  final exportOption = find.text(menu);
  expect(exportOption, findsOneWidget);
  await tester.tap(exportOption);
  await tester.pumpAndSettle();
}

/// Helper function to configure the test database resource file path.
Future<void> configureTestDatabasePath(String path) async {
  if (path.isNotEmpty) {
    await databaseFactoryFfi.setDatabasesPath(path);
    databaseFactory = databaseFactoryFfi;
  }
}

final tournament = Tournament(
  title: 'Masters Tournament',
  numberOfRounds: 5,
  players: [
    Player(name: 'Alice Smith', rating: 1800),
    Player(name: 'Bob Jones', rating: 1750),
    Player(name: 'Charlie Brown', rating: 1600),
    Player(name: 'Diana Prince', rating: 1550),
    Player(name: 'Evan Wright', rating: 1400),
    Player(name: 'Fiona Gallagher', rating: 0),
  ],
);

void tournamentTests() {
  group('Add Tournament Tests', () {
    testWidgets('Add an tournament', (WidgetTester tester) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await createTournamentHelper(
        tester,
        title: 'Spring Chess Cup 2025',
        rounds: '5',
      );

      // Navigate back from details page to main list
      await tester.back();

      // Verify that the tournament appears on the list
      expect(find.text('Spring Chess Cup 2025'), findsOneWidget);
    });

    testWidgets('Tournament title is required', (WidgetTester tester) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Tap FAB to open New Tournament dialog
      await tester.clickFAB('Add Tournament');

      expect(find.text('New Tournament'), findsOneWidget);

      // Enter rounds but leave title empty
      final roundsField = find.widgetWithText(
        TextFormField,
        'Number of rounds',
      );
      await tester.enterText(roundsField, '5');
      await tester.pump();

      // Tap Save button to trigger validation
      await tester.clickButton('Save');

      // Verify that validator error hint is displayed
      expect(find.text('Please enter a tournament title'), findsOneWidget);
    });

    testWidgets('Duplicate tournament name confirmation and cancellation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Spring Chess Cup 2025'), findsOneWidget);

      // Open New Tournament dialog to create second tournament with same title
      await tester.clickFAB('Add Tournament');

      expect(find.text('New Tournament'), findsOneWidget);

      final titleField = find.widgetWithText(TextFormField, 'Tournament title');
      final roundsField = find.widgetWithText(
        TextFormField,
        'Number of rounds',
      );
      await tester.enterText(titleField, 'Spring Chess Cup 2025');
      await tester.enterText(roundsField, '7');
      await tester.pump();

      // Tap Save
      await tester.clickButton('Save');

      // Verify duplicate tournament name confirmation dialog appears
      expect(find.text('Confirm Name'), findsOneWidget);

      // Tap 'Back to editing' (cancel) to go back to editing dialog
      await tester.clickButton('Back to editing');

      // Verify confirmation dialog closes and New Tournament dialog remains open
      expect(find.text('Confirm Name'), findsNothing);
      expect(find.text('New Tournament'), findsOneWidget);

      // Tap Save again and now confirm
      await tester.clickButton('Save');

      expect(find.text('Confirm Name'), findsOneWidget);
      await tester.clickButton('Confirm');

      // Navigate back to main list
      await tester.back();

      // Verify two tournaments with the same title appear on the list
      expect(find.text('Spring Chess Cup 2025'), findsNWidgets(2));
    });
  });

  group('Edit Tournament Tests', () {
    testWidgets('Edit tournament from the main page', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Verify that the tournament appears on the list
      expect(find.text('Spring Chess Cup 2025'), findsExactly(2));

      // Long-tap on the tournament card to open the popup menu
      final tournamentCard = find.text('Spring Chess Cup 2025').first;
      await tester.longPress(tournamentCard);
      await tester.pumpAndSettle();

      // Wait for the popup menu and tap 'Edit'
      final editOption = find.text('Edit');
      expect(editOption, findsOneWidget);
      await tester.tap(editOption);
      await tester.pumpAndSettle();

      // Verify the edit tournament dialog opens
      expect(find.text('Edit Tournament'), findsOneWidget);

      // Edit the tournament title
      final titleField = find.widgetWithText(TextFormField, 'Tournament title');
      await tester.enterText(titleField, 'Autumn Chess Cup 2025');
      await tester.pump();

      // Edit the tournament rounds
      final roundsField = find.widgetWithText(
        TextFormField,
        'Number of rounds',
      );
      await tester.enterText(roundsField, '11');
      await tester.pump();

      // Submit
      await tester.clickButton('Save');

      // Verify the updated title appears on the main list
      expect(find.text('Autumn Chess Cup 2025'), findsOneWidget);
      expect(find.text('Rounds: 11'), findsOneWidget);
      expect(find.text('Spring Chess Cup 2025'), findsOneWidget);
    });

    testWidgets('Edit tournament from the details page', (
      WidgetTester tester,
    ) async {
      // Launch directly into TournamentDetailsPage
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: tournament,
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify initial title and rounds in AppBar
      expect(find.text('Masters Tournament'), findsOneWidget);
      expect(find.text('Rounds: 5'), findsOneWidget);

      // Open three-dot popup menu in AppBar
      final menuButton = find.byType(PopupMenuButton<String>);
      expect(menuButton, findsWidgets);
      await tester.tap(menuButton.last);
      await tester.pumpAndSettle();

      // Tap 'Edit' option in popup menu
      final editOption = find.text('Edit');
      expect(editOption, findsOneWidget);
      await tester.tap(editOption);
      await tester.pumpAndSettle();

      // Verify Edit Tournament dialog opens
      expect(find.text('Edit Tournament'), findsOneWidget);

      // Change title and rounds both at the same time
      final titleField = find.widgetWithText(TextFormField, 'Tournament title');
      final roundsField = find.widgetWithText(
        TextFormField,
        'Number of rounds',
      );
      expect(titleField, findsOneWidget);
      expect(roundsField, findsOneWidget);

      await tester.enterText(titleField, 'Grandmasters Championship');
      await tester.pump();
      await tester.enterText(roundsField, '9');
      await tester.pump();

      // Save changes
      await tester.clickButton('Save');

      // Verify updated title and rounds appear on the details page AppBar
      expect(find.text('Grandmasters Championship'), findsOneWidget);
      expect(find.text('Rounds: 9'), findsOneWidget);
      expect(find.text('Masters Tournament'), findsNothing);
    });
  });

  group('Delete Tournament Tests', () {
    testWidgets('Delete tournament from the main page', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Long-tap on the tournament card to open the popup menu
      final tournamentCard = find.text('Spring Chess Cup 2025').first;
      await tester.longPress(tournamentCard);
      await tester.pumpAndSettle();

      // Wait for the popup menu and tap 'Delete'
      final deleteOption = find.text('Delete');
      expect(deleteOption, findsOneWidget);
      await tester.tap(deleteOption);
      await tester.pumpAndSettle();

      // Verify the edit tournament dialog opens
      expect(find.text('Delete Tournament'), findsOneWidget);

      // Submit
      await tester.clickButton('Delete');

      // Check success snackbar
      await tester.checkSnackbar('Tournament "Spring Chess Cup 2025" deleted');

      // Verify the deleted title no longer appears on the main list
      expect(find.text('Spring Chess Cup 2025'), findsNothing);
    });

    testWidgets('Delete tournament from the details page', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await createTournamentHelper(
        tester,
        title: 'Spring Chess Cup 2025',
        rounds: '5',
      );

      // Open three-dot popup menu in AppBar
      final menuButton = find.byType(PopupMenuButton<String>);
      expect(menuButton, findsWidgets);
      await tester.tap(menuButton.last);
      await tester.pumpAndSettle();

      // Tap 'Edit' option in popup menu
      final editOption = find.text('Delete');
      expect(editOption, findsOneWidget);
      await tester.tap(editOption);
      await tester.pumpAndSettle();

      // Verify Delete Tournament dialog opens
      expect(find.text('Delete Tournament'), findsOneWidget);

      // Save changes
      await tester.clickButton('Delete');

      // Check success snackbar
      await tester.checkSnackbar('Tournament "Spring Chess Cup 2025" deleted');

      // navigated back to main screen
      expect(find.text('Chess Swiss Tournament'), findsOneWidget);

      expect(find.text('Spring Chess Cup 2025'), findsNothing);
    });

    testWidgets('Delete tournament by dismissing tournament card', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await createTournamentHelper(
        tester,
        title: 'Dismissable Tournament',
        rounds: '5',
      );

      // Navigate back to main list
      await tester.back();

      // Verify tournament card is present on the main list
      final tournamentCard = find.text('Dismissable Tournament');
      expect(tournamentCard, findsOneWidget);

      // Swipe / drag the tournament card to trigger dismiss action
      await tester.drag(tournamentCard, const Offset(500.0, 0.0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify Delete Tournament confirmation dialog appears
      expect(find.text('Delete Tournament'), findsOneWidget);

      // Confirm deletion
      await tester.clickButton('Delete');

      // Check success snackbar
      await tester.checkSnackbar('Tournament "Dismissable Tournament" deleted');

      // Verify tournament card is removed from the list
      expect(find.text('Dismissable Tournament'), findsNothing);
    });

    testWidgets('Delete tournament by dismissing tournament card (cancelled)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await createTournamentHelper(
        tester,
        title: 'Dismissable Tournament',
        rounds: '5',
      );

      // Navigate back to main list
      await tester.back();

      // Verify tournament card is present on the main list
      final tournamentCard = find.text('Dismissable Tournament');
      expect(tournamentCard, findsOneWidget);

      // Swipe / drag the tournament card to trigger dismiss action
      await tester.drag(tournamentCard, const Offset(500.0, 0.0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify Delete Tournament confirmation dialog appears
      expect(find.text('Delete Tournament'), findsOneWidget);

      // Cancel deletion
      await tester.clickButton('Cancel');

      // Verify tournament card is not removed from the list
      expect(find.text('Dismissable Tournament'), findsOneWidget);
    });
  });

  group('Export Tournament Tests', () {
    testWidgets('Export all tournaments and verify file in Downloads folder', (
      WidgetTester tester,
    ) async {
      /*final File exportedFile = File(
        '/storage/emulated/0/Download/tournaments.json',
      );
      if (exportedFile.existsSync()) {
        exportedFile.deleteSync();
      }*/

      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Create two tournaments to export
      await createTournamentHelper(
        tester,
        title: 'Export Test Tournament A',
        rounds: '5',
      );
      await tester.back();

      await createTournamentHelper(
        tester,
        title: 'Export Test Tournament B',
        rounds: '7',
      );
      await tester.back();
      await tester.pumpAndSettle();

      // Verify both tournaments appear on the main page list
      expect(find.text('Export Test Tournament A'), findsOneWidget);
      expect(find.text('Export Test Tournament B'), findsOneWidget);

      await selectMainMenu(tester, 'Export');

      final filename = DateTime.now().millisecondsSinceEpoch.toString();

      // Verify Export Tournaments dialog is open
      expect(find.text('Export Tournaments'), findsOneWidget);
      final fileField = find.widgetWithText(TextFormField, 'Filename');
      await tester.enterText(fileField, filename);

      // Submit export with default filename ('tournaments.json')
      await tester.clickButton('Export Selected (4 / 4)', 3000);

      // Check success snackbar
      await tester.checkSnackbar('"$filename.json" exported to Downloads');

      final File exportedFile = File(
        '/storage/emulated/0/Download/$filename.json',
      );

      // Verify the exported file exists in the Downloads directory
      expect(exportedFile.existsSync(), isTrue);

      // Verify the file content contains both tournament names
      final String fileContent = await exportedFile.readAsString();
      expect(fileContent, contains('Export Test Tournament A'));
      expect(fileContent, contains('Export Test Tournament B'));
      final dynamic decoded = jsonDecode(fileContent);

      List<Tournament> parsedTournaments = [];

      if (decoded is List) {
        // List of tournaments
        parsedTournaments = decoded
            .map((json) => Tournament.fromJson(json))
            .toList();
      } else if (decoded is Map<String, dynamic>) {
        // Single tournament
        parsedTournaments = [Tournament.fromJson(decoded)];
      }
      expect(parsedTournaments.length, 4);
    });

    testWidgets('Export one tournament and verify file in Downloads folder', (
      WidgetTester tester,
    ) async {
      /*final File exportedFile = File(
        '/storage/emulated/0/Download/tournaments.json',
      );
      if (exportedFile.existsSync()) {
        exportedFile.deleteSync();
      }*/

      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await selectMainMenu(tester, 'Export');

      final filename = DateTime.now().millisecondsSinceEpoch.toString();

      // Verify Export Tournaments dialog is open
      expect(find.text('Export Tournaments'), findsOneWidget);
      final fileField = find.widgetWithText(TextFormField, 'Filename');
      await tester.enterText(fileField, filename);

      final cb = find.widgetWithText(
        CheckboxListTile,
        'Export Test Tournament A',
      );
      await tester.tap(cb);
      await tester.pump();
      await tester.pump(Duration(milliseconds: 500));
      final cb2 = find.widgetWithText(
        CheckboxListTile,
        'Export Test Tournament B',
      );
      await tester.tap(cb2);
      await tester.pump();
      await tester.pump(Duration(milliseconds: 500));
      final cb3 = find.widgetWithText(
        CheckboxListTile,
        'Dismissable Tournament',
      );
      await tester.tap(cb3);
      await tester.pump();
      await tester.pump(Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // Submit export with default filename ('tournaments.json')
      await tester.clickButton('Export Selected (1 / 4)', 3000);
      await tester.pumpAndSettle();

      // Check success snackbar
      await tester.checkSnackbar('"$filename.json" exported to Downloads');

      final File exportedFile = File(
        '/storage/emulated/0/Download/$filename.json',
      );

      // Verify the exported file exists in the Downloads directory
      expect(exportedFile.existsSync(), isTrue);

      // Verify the file content contains both tournament names
      final String fileContent = await exportedFile.readAsString();
      expect(fileContent, contains('Autumn Chess Cup 2025'));
      final dynamic decoded = jsonDecode(fileContent);

      List<Tournament> parsedTournaments = [];

      if (decoded is List) {
        // List of tournaments
        parsedTournaments = decoded
            .map((json) => Tournament.fromJson(json))
            .toList();
      } else if (decoded is Map<String, dynamic>) {
        // Single tournament
        parsedTournaments = [Tournament.fromJson(decoded)];
      }
      expect(parsedTournaments.length, 1);
    });

    testWidgets('Export single tournament by long-press on tournament card', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Long-press on a tournament card on the main screen
      final tournamentCard = find.text('Autumn Chess Cup 2025').first;
      expect(tournamentCard, findsOneWidget);
      await tester.longPress(tournamentCard);
      await tester.pumpAndSettle();

      // Tap 'Export' option in the long-press popup menu
      final exportOption = find.text('Export');
      expect(exportOption, findsOneWidget);
      await tester.tap(exportOption);
      await tester.pumpAndSettle();

      // Verify 'Export Tournament' dialog opens
      expect(find.text('Export Tournament'), findsOneWidget);

      final filename = DateTime.now().millisecondsSinceEpoch.toString();
      final filenameField = find.byType(TextField);
      expect(filenameField, findsOneWidget);
      await tester.enterText(filenameField, filename);
      await tester.pump();

      // Tap 'Export' button in the dialog
      await tester.clickButton('Export', 3000);

      // Check success snackbar
      await tester.checkSnackbar('"$filename.json" exported to Downloads');

      // Verify the exported file exists in Downloads directory
      final File exportedFile = File(
        '/storage/emulated/0/Download/$filename.json',
      );
      expect(exportedFile.existsSync(), isTrue);

      // Verify file content contains the single tournament data
      final String fileContent = await exportedFile.readAsString();
      expect(fileContent, contains('Autumn Chess Cup 2025'));

      final dynamic decoded = jsonDecode(fileContent);
      List<Tournament> parsedTournaments = [];
      if (decoded is List) {
        parsedTournaments = decoded
            .map((json) => Tournament.fromJson(json))
            .toList();
      } else if (decoded is Map<String, dynamic>) {
        parsedTournaments = [Tournament.fromJson(decoded)];
      }
      expect(parsedTournaments.length, 1);
      expect(parsedTournaments.first.title, 'Autumn Chess Cup 2025');
    });

    testWidgets(
      'Export single tournament from details page via three-dot menu',
      (WidgetTester tester) async {
        // Launch directly into TournamentDetailsPage
        await tester.pumpWidget(
          JsFlutterApp(
            TournamentDetailsPage(
              tournament: tournament,
              storage: TournamentDB(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify initial title in AppBar
        expect(find.text('Grandmasters Championship'), findsOneWidget);

        // Open three-dot popup menu in AppBar
        final menuButton = find.byType(PopupMenuButton<String>);
        expect(menuButton, findsWidgets);
        await tester.tap(menuButton.last);
        await tester.pumpAndSettle();

        // Tap 'Export' option in popup menu
        final exportOption = find.text('Export');
        expect(exportOption, findsOneWidget);
        await tester.tap(exportOption);
        await tester.pumpAndSettle();

        // Verify 'Export Tournament' dialog opens
        expect(find.text('Export Tournament'), findsOneWidget);

        final filename = DateTime.now().millisecondsSinceEpoch.toString();
        final filenameField = find.byType(TextField);
        expect(filenameField, findsNWidgets(2));
        await tester.enterText(filenameField.last, filename);
        await tester.pump();

        // Tap 'Export' button in the dialog
        await tester.clickButton('Export', 3000);

        // Check success snackbar
        await tester.checkSnackbar('"$filename.json" exported to Downloads');

        // Verify the exported file exists in Downloads directory
        final File exportedFile = File(
          '/storage/emulated/0/Download/$filename.json',
        );
        expect(exportedFile.existsSync(), isTrue);

        // Verify file content contains the tournament data
        final String fileContent = await exportedFile.readAsString();
        expect(fileContent, contains('Grandmasters Championship'));

        final dynamic decoded = jsonDecode(fileContent);
        List<Tournament> parsedTournaments = [];
        if (decoded is List) {
          parsedTournaments = decoded
              .map((json) => Tournament.fromJson(json))
              .toList();
        } else if (decoded is Map<String, dynamic>) {
          parsedTournaments = [Tournament.fromJson(decoded)];
        }
        expect(parsedTournaments.length, 1);
        expect(parsedTournaments.first.title, 'Grandmasters Championship');
      },
    );
  });

  group('Duplicate Tournament Tests', () {
    testWidgets(
      'Duplicate tournament (full) in the main screen by long-press',
      (WidgetTester tester) async {
        await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // Long-press on a tournament card on the main screen
        final tournamentCard = find.text('Autumn Chess Cup 2025').first;
        expect(tournamentCard, findsOneWidget);
        await tester.longPress(tournamentCard);
        await tester.pumpAndSettle();

        // Tap 'Duplicate' option in long-press popup menu
        final duplicateOption = find.text('Duplicate');
        expect(duplicateOption, findsOneWidget);
        await tester.tap(duplicateOption);
        await tester.pumpAndSettle();

        // Verify Duplicate Tournament dialog opens
        expect(find.text('Duplicate Tournament'), findsOneWidget);

        // Submit duplication
        await tester.clickButton('Duplicate', 3000);

        // Check success snackbar
        await tester.checkSnackbar(
          'Tournament "Autumn Chess Cup 2025 (Copy)" added',
        );

        // Verify duplicated tournament appears on the main list
        expect(find.text('Autumn Chess Cup 2025 (Copy)'), findsOneWidget);
        expect(find.text('Autumn Chess Cup 2025'), findsOneWidget);
      },
    );

    testWidgets('Duplicate tournament from the details page', (
      WidgetTester tester,
    ) async {
      // Launch directly into TournamentDetailsPage
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: tournament,
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify initial title in AppBar
      expect(find.text('Grandmasters Championship'), findsOneWidget);

      // Open three-dot popup menu in AppBar
      final menuButton = find.byType(PopupMenuButton<String>);
      expect(menuButton, findsWidgets);
      await tester.tap(menuButton.last);
      await tester.pumpAndSettle();

      // Tap 'Duplicate' option in popup menu
      final duplicateOption = find.text('Duplicate');
      expect(duplicateOption, findsOneWidget);
      await tester.tap(duplicateOption);
      await tester.pumpAndSettle();

      // Verify Duplicate Tournament dialog opens
      expect(find.text('Duplicate Tournament'), findsOneWidget);

      // Submit duplication
      await tester.clickButton('Duplicate', 3000);

      // Check success snackbar
      await tester.checkSnackbar(
        'Tournament "Grandmaster Championship (Copy)" added',
      );

      // Verify returned to main screen and both tournaments exist
      expect(find.text('Chess Swiss Tournament'), findsOneWidget);
      expect(find.text('Masters Tournament (Copy)'), findsOneWidget);
    });
  });
}
