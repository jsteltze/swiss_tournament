// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:js_flutter/components/app_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:swiss_tournament/data/player.dart';
import 'package:swiss_tournament/data/tournament.dart';
import 'package:swiss_tournament/data/tournament_storage_db.dart';
import 'package:swiss_tournament/main.dart';
import 'package:swiss_tournament/tournament_details_page.dart';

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
  expect(find.text('Tournament "$title" added'), findsOneWidget);

  // Clear active SnackBars via ScaffoldMessenger
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
  await tester.pump();
}

/// Helper to add multiple players via UI.
Future<void> addPlayersHelper(
  WidgetTester tester,
  List<Map<String, String>> players,
) async {
  for (final player in players) {
    final addPlayerFab = find.byTooltip('Add Player');
    await tester.tap(addPlayerFab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final nameField = find.widgetWithText(TextFormField, 'Player name');
    final ratingField = find.widgetWithText(TextFormField, 'Player rating');

    await tester.enterText(nameField, player['name']!);
    await tester.enterText(ratingField, player['rating']!);
    await tester.pump();

    final savePlayerButton = find.text('Save');
    await tester.tap(savePlayerButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }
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
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify that the tournament appears on the list
      expect(find.text('Spring Chess Cup 2025'), findsOneWidget);
    });

    testWidgets('Tournament title is required', (WidgetTester tester) async {
      await tester.pumpWidget(JsFlutterApp(ChessTournamentApp()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Tap FAB to open New Tournament dialog
      final fab = find.byType(FloatingActionButton);
      expect(fab, findsOneWidget);
      await tester.tap(fab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('New Tournament'), findsOneWidget);

      // Enter rounds but leave title empty
      final roundsField = find.widgetWithText(
        TextFormField,
        'Number of rounds',
      );
      await tester.enterText(roundsField, '5');
      await tester.pump();

      // Tap Save button to trigger validation
      final saveButton = find.text('Save');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pump();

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
      final fab = find.byType(FloatingActionButton);
      expect(fab, findsOneWidget);
      await tester.tap(fab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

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
      final saveButton = find.text('Save');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify duplicate tournament name confirmation dialog appears
      expect(find.text('Confirm Name'), findsOneWidget);

      // Tap 'Back to editing' (cancel) to go back to editing dialog
      final backToEditingButton = find.text('Back to editing');
      expect(backToEditingButton, findsOneWidget);
      await tester.tap(backToEditingButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify confirmation dialog closes and New Tournament dialog remains open
      expect(find.text('Confirm Name'), findsNothing);
      expect(find.text('New Tournament'), findsOneWidget);

      // Tap Save again and now confirm
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Confirm Name'), findsOneWidget);
      final confirmButton = find.text('Confirm');
      expect(confirmButton, findsOneWidget);
      await tester.tap(confirmButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Navigate back to main list
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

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
      final saveButton = find.text('Save');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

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
      final saveButton = find.text('Save');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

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
      final saveButton = find.text('Delete');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check success snackbar
      expect(
        find.text('Tournament "Spring Chess Cup 2025" deleted'),
        findsOneWidget,
      );
      // Clear active SnackBars via ScaffoldMessenger
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pump();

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
      final saveButton = find.text('Delete');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check success snackbar
      expect(
        find.text('Tournament "Spring Chess Cup 2025" deleted'),
        findsOneWidget,
      );
      // Clear active SnackBars via ScaffoldMessenger
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pump();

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
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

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
      final deleteButton = find.text('Delete');
      expect(deleteButton, findsOneWidget);
      await tester.tap(deleteButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check success snackbar
      expect(
        find.text('Tournament "Dismissable Tournament" deleted'),
        findsOneWidget,
      );
      // Clear active SnackBars via ScaffoldMessenger
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pump();

      // Verify tournament card is removed from the list
      expect(find.text('Dismissable Tournament'), findsNothing);
    });
  });
}
