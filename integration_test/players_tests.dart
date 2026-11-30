// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:js_flutter/components/app_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/components/player_tile.dart';
import 'package:swiss_tournament/data/player.dart';
import 'package:swiss_tournament/data/tournament.dart';
import 'package:swiss_tournament/data/tournament_storage_db.dart';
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

void playerTests() {
  group('Add Player Tests', () {
    testWidgets('Add 6 players to tournament', (WidgetTester tester) async {
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: Tournament(
              title: 'Masters Tournament',
              numberOfRounds: 5,
            ),
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('No players added yet.'), findsOneWidget);

      final players = [
        {'name': 'Diana Prince', 'rating': '1550'},
        {'name': 'Alice Smith', 'rating': '1800'},
        {'name': 'Evan Wright', 'rating': '1400'},
        {'name': 'Fiona Gallagher', 'rating': ''},
        {'name': 'Bob Jones', 'rating': '1750'},
        {'name': 'Charlie Brown', 'rating': '1600'},
      ];

      await addPlayersHelper(tester, players);

      // Verify all 6 players appear on the list ordered by rating desc
      final playerTiles = tester
          .widgetList<PlayerTile>(find.byType(PlayerTile))
          .toList();
      final displayedNames = playerTiles
          .map((tile) => tile.player.name)
          .toList();

      expect(displayedNames, [
        'Alice Smith', // 1800
        'Bob Jones', // 1750
        'Charlie Brown', // 1600
        'Diana Prince', // 1550
        'Evan Wright', // 1400
        'Fiona Gallagher', // N/A
      ]);
    });

    testWidgets('Edit player rating on pre-populated tournament state', (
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

      // Open three-dot popup menu for Fiona Gallagher
      final fionaTile = find.ancestor(
        of: find.text('Fiona Gallagher'),
        matching: find.byType(PlayerTile),
      );
      final fionaMenu = find.descendant(
        of: fionaTile,
        matching: find.byType(PopupMenuButton<String>),
      );
      expect(fionaMenu, findsOneWidget);
      await tester.tap(fionaMenu);
      await tester.pumpAndSettle();

      // Tap 'Edit' option in popup menu
      final editOption = find.text('Edit');
      expect(editOption, findsOneWidget);
      await tester.tap(editOption);
      await tester.pumpAndSettle();

      // Update Fiona's rating to 1900 in the Edit Player dialog
      expect(find.text('Edit Player'), findsOneWidget);
      final ratingField = find.widgetWithText(TextFormField, 'Player rating');
      await tester.enterText(ratingField, '1900');
      await tester.pump();

      // Save changes
      final savePlayerButton = find.text('Save');
      await tester.tap(savePlayerButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check success snackbar
      expect(find.text('Player "Fiona Gallagher" edited'), findsOneWidget);

      // Verify new list order where Fiona Gallagher (1900) is now at the top
      final updatedPlayerTiles = tester
          .widgetList<PlayerTile>(find.byType(PlayerTile))
          .toList();
      final updatedNames = updatedPlayerTiles
          .map((tile) => tile.player.name)
          .toList();

      expect(updatedNames, [
        'Fiona Gallagher', // 1900 (moved to #1)
        'Alice Smith', // 1800
        'Bob Jones', // 1750
        'Charlie Brown', // 1600
        'Diana Prince', // 1550
        'Evan Wright', // 1400
      ]);
    });

    testWidgets('Delete player', (WidgetTester tester) async {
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

      // Open three-dot popup menu for Fiona Gallagher
      final fionaTile = find.ancestor(
        of: find.text('Fiona Gallagher'),
        matching: find.byType(PlayerTile),
      );
      final fionaMenu = find.descendant(
        of: fionaTile,
        matching: find.byType(PopupMenuButton<String>),
      );
      expect(fionaMenu, findsOneWidget);
      await tester.tap(fionaMenu);
      await tester.pumpAndSettle();

      // Tap 'Edit' option in popup menu
      final editOption = find.text('Delete');
      expect(editOption, findsOneWidget);
      await tester.tap(editOption);
      await tester.pumpAndSettle();

      // Delete confirmation dialog
      expect(find.text('Delete Player'), findsOneWidget);

      // Save changes
      final savePlayerButton = find.text('Delete');
      await tester.tap(savePlayerButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check success snackbar
      expect(find.text('Player "Fiona Gallagher" deleted'), findsOneWidget);
      // Clear active SnackBars via ScaffoldMessenger
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pump();

      expect(find.text('Fiona Gallagher'), findsNothing);
    });

    testWidgets('Disable a player and filter active players', (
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

      // Open three-dot popup menu for Bob Jones
      final fionaTile = find.ancestor(
        of: find.text('Bob Jones'),
        matching: find.byType(PlayerTile),
      );
      final fionaMenu = find.descendant(
        of: fionaTile,
        matching: find.byType(PopupMenuButton<String>),
      );
      expect(fionaMenu, findsOneWidget);
      await tester.tap(fionaMenu);
      await tester.pumpAndSettle();

      // Tap 'Withdraw' option in popup menu to disable player
      final withdrawOption = find.text('Withdraw');
      expect(withdrawOption, findsOneWidget);
      await tester.tap(withdrawOption);
      await tester.pumpAndSettle();

      // Confirm in Withdraw Player dialog
      expect(find.text('Withdraw Player'), findsOneWidget);
      final disableButton = find.text('Disable');
      expect(disableButton, findsOneWidget);
      await tester.tap(disableButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check success snackbar and clear it
      expect(find.text('Player "Bob Jones" disabled'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pump();

      // Verify Bob Jones is still in the list but crossed out
      expect(find.text('Bob Jones'), findsOneWidget);
      final Text fionaTextWidget = tester.widget(find.text('Bob Jones'));
      expect(fionaTextWidget.style?.decoration, TextDecoration.lineThrough);

      // Expand the player header (ExpansionTile)
      final expansionTile = find.byType(ExpansionTile);
      expect(expansionTile, findsOneWidget);
      await tester.tap(expansionTile);
      await tester.pumpAndSettle();

      // Verify the filter chip is displayed with label "active (5)"
      final filterChip = find.byType(FilterChip);
      expect(filterChip, findsOneWidget);
      expect(find.text('active (4)'), findsOneWidget);

      // Activate the filter chip
      await tester.tap(filterChip);
      await tester.pumpAndSettle();

      // Verify disabled player disappears from the list
      expect(find.text('Bob Jones'), findsNothing);

      // Verify active players remain in the list
      expect(find.text('Alice Smith'), findsOneWidget);
    });

    testWidgets('Re-enable a player and filter active players', (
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

      // Open three-dot popup menu for Bob Jones
      final fionaTile = find.ancestor(
        of: find.text('Bob Jones'),
        matching: find.byType(PlayerTile),
      );
      final fionaMenu = find.descendant(
        of: fionaTile,
        matching: find.byType(PopupMenuButton<String>),
      );
      expect(fionaMenu, findsOneWidget);
      await tester.tap(fionaMenu);
      await tester.pumpAndSettle();

      // Tap 'Withdraw' option in popup menu to disable player
      final withdrawOption = find.text('Re-enable');
      expect(withdrawOption, findsOneWidget);
      await tester.tap(withdrawOption);
      await tester.pumpAndSettle();

      // Confirm in Withdraw Player dialog
      expect(find.text('Re-enable Player'), findsOneWidget);
      final disableButton = find.text('Re-enable');
      expect(disableButton, findsOneWidget);
      await tester.tap(disableButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Check success snackbar and clear it
      expect(find.text('Player "Bob Jones" re-enabled'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pump();

      // Verify Bob Jones is still in the list but crossed out
      expect(find.text('Bob Jones'), findsOneWidget);
      final Text fionaTextWidget = tester.widget(find.text('Bob Jones'));
      expect(fionaTextWidget.style?.decoration, TextDecoration.none);

      // Expand the player header (ExpansionTile)
      final expansionTile = find.byType(ExpansionTile);
      expect(expansionTile, findsOneWidget);
      await tester.tap(expansionTile);
      await tester.pumpAndSettle();

      // Verify the filter chip is displayed with label "active (5)"
      final filterChip = find.byType(FilterChip);
      expect(filterChip, findsOneWidget);
      expect(find.text('active (5)'), findsOneWidget);

      // Activate the filter chip
      await tester.tap(filterChip);
      await tester.pumpAndSettle();

      // Verify re-enabled player is the list
      expect(find.text('Bob Jones'), findsOneWidget);
    });
  });
}
