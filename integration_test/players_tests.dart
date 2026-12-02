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

import 'widgettesterx.dart';

/// Helper to create a new tournament via UI.
Future<void> createTournamentHelper(
  WidgetTester tester, {
  String title = 'Grand Tournament',
  String rounds = '5',
}) async {
  await tester.clickFAB('Add Tournament');

  final titleField = find.widgetWithText(TextFormField, 'Tournament title');
  final roundsField = find.widgetWithText(TextFormField, 'Number of rounds');
  await tester.enterText(titleField, title);
  await tester.enterText(roundsField, rounds);
  await tester.pump();

  await tester.clickButton('Save');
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

Future<void> selectPlayersMenu(
  WidgetTester tester,
  String player,
  String menu,
) async {
  // Open players three-dot popup menu
  final fionaTile = find.ancestor(
    of: find.text(player),
    matching: find.byType(PlayerTile),
  );
  final fionaMenu = find.descendant(
    of: fionaTile,
    matching: find.byType(PopupMenuButton<String>),
  );
  expect(fionaMenu, findsOneWidget);
  await tester.tap(fionaMenu);
  await tester.pumpAndSettle();

  // Tap option in popup menu
  final withdrawOption = find.text(menu);
  expect(withdrawOption, findsOneWidget);
  await tester.tap(withdrawOption);
  await tester.pumpAndSettle();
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

    testWidgets('Add player that already exists', (WidgetTester tester) async {
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: tournament,
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await addPlayersHelper(tester, [
        {'name': 'Bob Jones', 'rating': '750'},
      ]);

      // Verify duplicate tournament name confirmation dialog appears
      expect(find.text('Confirm Name'), findsOneWidget);

      // Tap 'Back to editing' (cancel) to go back to editing dialog
      await tester.clickButton('Back to editing');

      // Verify confirmation dialog closes and New Tournament dialog remains open
      expect(find.text('Confirm Name'), findsNothing);
      expect(find.text('New Player'), findsOneWidget);

      // Tap Save again and now confirm
      // Tap Save
      await tester.clickButton('Save');

      expect(find.text('Confirm Name'), findsOneWidget);
      await tester.clickButton('Confirm');

      // Verify new list order where Fiona Gallagher (1900) is now at the top
      final updatedPlayerTiles = tester
          .widgetList<PlayerTile>(find.byType(PlayerTile))
          .toList();
      final updatedNames = updatedPlayerTiles
          .map((tile) => tile.player.name)
          .toList();

      expect(updatedNames, [
        'Alice Smith', // 1800
        'Bob Jones', // 1750
        'Charlie Brown', // 1600
        'Diana Prince', // 1550
        'Evan Wright', // 1400
        'Bob Jones', // 750
        'Fiona Gallagher', // N/A
      ]);
    });
  });

  group('Edit Player Tests', () {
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

      await selectPlayersMenu(tester, 'Fiona Gallagher', 'Edit');

      // Update Fiona's rating to 1900 in the Edit Player dialog
      expect(find.text('Edit Player'), findsOneWidget);
      final ratingField = find.widgetWithText(TextFormField, 'Player rating');
      await tester.enterText(ratingField, '1900');
      await tester.pump();

      // Save changes
      await tester.clickButton('Save');

      // Check success snackbar
      await tester.checkSnackbar('Player "Fiona Gallagher" edited');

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
        'Bob Jones', // 750
      ]);
    });
  });

  group('Delete Player Tests', () {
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

      await selectPlayersMenu(tester, 'Fiona Gallagher', 'Delete');

      // Delete confirmation dialog
      expect(find.text('Delete Player'), findsOneWidget);

      // Save changes
      await tester.clickButton('Delete');

      // Check success snackbar
      await tester.checkSnackbar('Player "Fiona Gallagher" deleted');

      expect(find.text('Fiona Gallagher'), findsNothing);
    });

    testWidgets('Delete player by dismissing player card', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: tournament,
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final playerTile = find.ancestor(
        of: find.text('Evan Wright'),
        matching: find.byType(PlayerTile),
      );

      // Swipe / drag the player card to trigger dismiss action
      await tester.drag(playerTile, const Offset(500.0, 0.0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify Delete Tournament confirmation dialog appears
      expect(find.text('Delete Player'), findsOneWidget);

      // Confirm deletion
      await tester.clickButton('Delete');

      // Check success snackbar
      await tester.checkSnackbar('Player "Evan Wright" deleted');

      // Verify tournament card is removed from the list
      expect(find.text('Evan Wright'), findsNothing);
    });

    testWidgets('Delete player by dismissing player card (cancelled)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: tournament,
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final playerTile = find.ancestor(
        of: find.text('Diana Prince'),
        matching: find.byType(PlayerTile),
      );

      // Swipe / drag the player card to trigger dismiss action
      await tester.drag(playerTile, const Offset(500.0, 0.0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify Delete Tournament confirmation dialog appears
      expect(find.text('Delete Player'), findsOneWidget);

      // Cancel deletion
      await tester.clickButton('Cancel');

      // Verify tournament card is removed from the list
      expect(find.text('Diana Prince'), findsOneWidget);
    });
  });

  group('Disable and Filter Player Tests', () {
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

      await selectPlayersMenu(tester, 'Charlie Brown', 'Withdraw');

      // Confirm in Withdraw Player dialog
      expect(find.text('Withdraw Player'), findsOneWidget);
      await tester.clickButton('Disable');

      // Check success snackbar and clear it
      await tester.checkSnackbar('Player "Charlie Brown" disabled');

      // Verify Charlie Brown is still in the list but crossed out
      expect(find.text('Charlie Brown'), findsOneWidget);
      final Text fionaTextWidget = tester.widget(find.text('Charlie Brown'));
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
      expect(find.text('Charlie Brown'), findsNothing);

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

      await selectPlayersMenu(tester, 'Charlie Brown', 'Re-enable');

      // Confirm in Withdraw Player dialog
      expect(find.text('Re-enable Player'), findsOneWidget);
      await tester.clickButton('Re-enable');

      // Check success snackbar and clear it
      await tester.checkSnackbar('Player "Charlie Brown" re-enabled');

      // Verify Charlie Brown is normal in the list
      expect(find.text('Charlie Brown'), findsOneWidget);
      final Text fionaTextWidget = tester.widget(find.text('Charlie Brown'));
      expect(fionaTextWidget.style?.decoration, null);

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
      expect(find.text('Charlie Brown'), findsOneWidget);
    });

    testWidgets('Disable ALL players and filter active players', (
      WidgetTester tester,
    ) async {
      // Launch directly into TournamentDetailsPage
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: Tournament(
              title: 'Masters Tournament',
              numberOfRounds: 5,
              players: [
                Player(name: 'Alice Smith', rating: 1800),
                Player(name: 'Bob Jones', rating: 1750),
              ],
            ),
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await selectPlayersMenu(tester, 'Alice Smith', 'Withdraw');

      // Confirm in Withdraw Player dialog
      expect(find.text('Withdraw Player'), findsOneWidget);
      await tester.clickButton('Disable');

      await selectPlayersMenu(tester, 'Bob Jones', 'Withdraw');

      // Confirm in Withdraw Player dialog
      expect(find.text('Withdraw Player'), findsOneWidget);
      await tester.clickButton('Disable');

      // Expand the player header (ExpansionTile)
      final expansionTile = find.byType(ExpansionTile);
      expect(expansionTile, findsOneWidget);
      await tester.tap(expansionTile);
      await tester.pumpAndSettle();

      // Verify the filter chip is displayed with label "active (5)"
      final filterChip = find.byType(FilterChip);
      expect(filterChip, findsOneWidget);
      expect(find.text('active (0)'), findsOneWidget);

      // Activate the filter chip
      await tester.tap(filterChip);
      await tester.pumpAndSettle();

      expect(find.text('No active players.'), findsOneWidget);

      await tester.clickButton('Clear Filters');
      await tester.pumpAndSettle();

      expect(find.text('Alice Smith'), findsOneWidget);
      expect(find.text('Bob Jones'), findsOneWidget);
    });
  });

  group('Search Player Tests', () {
    testWidgets('Search players by name', (WidgetTester tester) async {
      await tester.pumpWidget(
        JsFlutterApp(
          TournamentDetailsPage(
            tournament: tournament,
            storage: TournamentDB(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open the search bar
      final searchIcon = find.byIcon(Icons.search);
      expect(searchIcon, findsOneWidget);
      await tester.tap(searchIcon);
      await tester.pumpAndSettle();

      final searchInput = find.byType(TextField);
      expect(searchInput, findsOneWidget);

      // Search for "li" -> two players match (Alice Smith, Charlie Brown)
      await tester.enterText(searchInput, 'li');
      await tester.pumpAndSettle();

      expect(find.byType(PlayerTile), findsNWidgets(2));
      expect(find.text('Alice Smith'), findsOneWidget);
      expect(find.text('Charlie Brown'), findsOneWidget);

      // Search for "lic" -> only one player matches (Alice Smith)
      await tester.enterText(searchInput, 'lic');
      await tester.pumpAndSettle();

      expect(find.byType(PlayerTile), findsOneWidget);
      expect(find.text('Alice Smith'), findsOneWidget);
      expect(find.text('Charlie Brown'), findsNothing);

      // Search for "licx" -> no players match and no data tile appears
      await tester.enterText(searchInput, 'licx');
      await tester.pumpAndSettle();

      expect(find.byType(PlayerTile), findsNothing);
      expect(find.text('No players named "licx".'), findsOneWidget);

      // Clear search input -> all players are visible again
      final closeIcon = find.byIcon(Icons.close);
      expect(closeIcon, findsOneWidget);
      await tester.tap(closeIcon);
      await tester.pumpAndSettle();

      expect(find.byType(PlayerTile), findsNWidgets(5));
      expect(find.text('Alice Smith'), findsOneWidget);
      expect(find.text('Bob Jones'), findsNWidgets(2));
      expect(find.text('Charlie Brown'), findsOneWidget);
      expect(find.text('Diana Prince'), findsOneWidget);
    });
  });
}
