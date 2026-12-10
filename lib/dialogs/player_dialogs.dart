import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:js_flutter/components/badge.dart';
import 'package:js_flutter/components/description.dart';
import 'package:js_flutter/components/info_panel.dart';
import 'package:js_flutter/components/info_table_row.dart';
import 'package:js_flutter/components/input_field.dart';
import 'package:js_flutter/components/input_title.dart';
import 'package:js_flutter/components/popup_menu.dart';
import 'package:js_flutter/components/search_field.dart';
import 'package:js_flutter/components/warning.dart';
import 'package:js_flutter/icons.dart';
import 'package:js_flutter/utils/dialog_utils.dart';
import 'package:js_flutter/utils/logger.dart';
import 'package:js_flutter/utils/snackbar_utils.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:swiss_tournament/components/player_tile.dart';
import 'package:swiss_tournament/components/tournament_card.dart';
import 'package:swiss_tournament/data/tournament.dart';
import 'package:swiss_tournament/data/tournament_storage.dart';

import '../data/encounter.dart';
import '../data/fide_titles.dart';
import '../data/player.dart';
import '../data/player_ratings.dart';

void showPlayerDetailsDialog(
  BuildContext context,
  int index,
  Tournament tournament,
) {
  final rowWidth = 110.0;
  final tableDeco = BoxDecoration(
    color: Theme.of(context).colorScheme.surfaceContainer,
    border: BoxBorder.all(
      color: Theme.of(context).colorScheme.secondary.withAlpha(50),
    ),
  );
  // map to PlayerRatings class
  final ratings = tournament.players
      .map(
        (p) =>
            PlayerRatings(player: p, playerId: tournament.players.indexOf(p)),
      )
      .toList();
  PlayerRatings.calculateRanks(ratings, tournament);
  final r = ratings.firstWhere((r) => r.playerId == index);
  final Title? title = Title.getByName(r.player.name);

  openDialog(
    context,
    title: r.player.name,
    titleIcon: Icons.person,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        InfoPanel(
          Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: rowWidth,
                    child: Text(
                      'Score',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '(Win/Draw/Lose)',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  SizedBox(
                    width: rowWidth,
                    child: Text(
                      r.points!.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.headlineLarge!
                          .copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: .bold,
                          ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '(${r.wins}/${r.draws}/${r.losses})',
                      style: Theme.of(context).textTheme.headlineLarge!
                          .copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                spacing: 5,
                children: [
                  SizedBox(
                    width: rowWidth,
                    child: Text(
                      '${tournament.isFinished() ? 'Final' : 'Current'} Rank:',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '#${r.rank} ${r.sharedPlace.isNotEmpty ? '(shared)' : ''}',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Table(
          columnWidths: const <int, TableColumnWidth>{
            0: IntrinsicColumnWidth(),
            1: FlexColumnWidth(),
          },
          children: [
            InfoRow(
              'Wins - Losses: ',
              '',
              contentWidget: Text(
                r.winsLossesString,
                style: r.winsLossesString.startsWith(RegExp(r'[+\-]'))
                    ? TextStyle(
                        color: r.winsLossesString.startsWith('+')
                            ? Colors.green
                            : Colors.red,
                      )
                    : null,
              ),
            ).build(context),
            InfoRow(
              'Tiebreak: ',
              '${tournament.settings.tb1.formatScore(r.tiebreak1!)} (${tournament.settings.tb1.shortName})',
            ).build(context),
            InfoRow('Start Rank: ', '#${index + 1}').build(context),
            InfoRow(
              'Rating: ',
              r.player.rating > 0 ? r.player.rating.toString() : 'N/A',
            ).build(context),
            if (title != null)
              InfoRow('FIDE-Title: ', title.longName).build(context),
            InfoRow(
              'Performance: ',
              '',
              contentWidget: r.getPerformanceWidget(context),
            ).build(context),
            if (r.player.joinedAt > 0)
              InfoRow(
                'Joined at: ',
                'Round ${r.player.joinedAt}',
              ).build(context),
            InfoRow(
              'Status: ',
              '',
              contentWidget: Row(
                children: [
                  MyBadge(
                    r.player.leftAt == null
                        ? 'active'
                        : 'withdrawn\n(Round ${r.player.leftAt})',
                    maxLines: 2,
                    variant: .outline,
                    icon: r.player.leftAt == null
                        ? Icon(
                            Icons.check,
                            color: Colors.green,
                            applyTextScaling: true,
                            size: 14,
                          )
                        : Icon(
                            Icons.person_off,
                            applyTextScaling: true,
                            size: 14,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                  ),
                ],
              ),
            ).build(context),
          ],
        ),
        if (tournament.rounds.isNotEmpty) ...[
          SizedBox(height: 10),
          Text(
            'Results: ',
            style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
          ),
          Table(
            defaultVerticalAlignment: .intrinsicHeight,
            columnWidths: const <int, TableColumnWidth>{
              0: FlexColumnWidth(),
              1: IntrinsicColumnWidth(),
              2: IntrinsicColumnWidth(),
            },
            children: tournament.rounds.map((r) {
              final encounter = r.encounters.firstWhere(
                (e) => e.playerIdB == index || e.playerIdW == index,
                orElse: () => Encounter(playerIdW: -1, playerIdB: -1),
              );
              String opponentName = '-';
              String opponentRating = '';
              String result = encounter.result;
              if (encounter.playerIdW >= 0 || encounter.playerIdB >= 0) {
                final isWhite = encounter.playerIdW == index;
                if (isWhite) {
                  if (result == '0.5-0.5') result = '½ (w)';
                  if (result == '1-0') result = '1 (w)';
                  if (result == '0-1') result = '0 (w)';
                  if (result == '+ -') result = '+ (w)';
                  if (result == '- +') result = '- (w)';
                } else {
                  if (result == '0.5-0.5') result = '½ (b)';
                  if (result == '1-0') result = '0 (b)';
                  if (result == '0-1') result = '1 (b)';
                  if (result == '+ -') result = '- (b)';
                  if (result == '- +') result = '+ (b)';
                }

                final opponentId = isWhite
                    ? encounter.playerIdB
                    : encounter.playerIdW;
                opponentName = opponentId < 0
                    ? 'Bye'
                    : tournament.players[opponentId].name;
                opponentRating = opponentId < 0
                    ? ''
                    : tournament.players[opponentId].rating.toString();
                if (opponentRating == '0') {
                  opponentRating = 'N/A';
                }
              }
              return TableRow(
                children: [
                  Container(
                    decoration: tableDeco,
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      opponentName,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Container(
                    decoration: tableDeco,
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      opponentRating,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Container(
                    decoration: tableDeco,
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    child: Text(result),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ],
    ),
    closeButtonTitle: 'Close',
  );
}

Future<bool> confirmDuplicatePlayerName(
  BuildContext context,
  Player existing,
) async {
  int result = await openDialog(
    context,
    title: 'Confirm Name',
    child: (ctx, setDialogState, toggleMainAction) => Column(
      crossAxisAlignment: .start,
      children: [
        InfoPanel(
          Text(
            'A player named "${existing.name}" (rating: ${existing.rating}) already exists.',
          ),
        ),
        SizedBox(height: 10),
        Text('Are you sure you want to keep the name?'),
      ],
    ),
    mainAction: DialogAction(
      title: 'Confirm',
      onPressed: (_) => Navigator.of(context).pop(1),
    ),
    closeButtonTitle: 'Back to editing',
  );
  return result == 1;
}

Future<bool> confirmDeletePlayer(
  BuildContext context,
  Tournament tournament,
  Player player,
  VoidCallback? onPlayersChanged,
) async {
  final result = await openDialog(
    context,
    title: 'Delete Player',
    titleIcon: deleteIcon,
    child: (ctx, setDialogState, toggleMainAction) => Text(
      'Are you sure you want to delete "${player.name}"?\n\nYou can also withdraw the player. In this case the player is just disabled and can be re-enabled in future rounds.',
    ),
    mainAction: DialogAction(
      title: 'Delete',
      isDestructive: true,
      onPressed: (_) {
        Navigator.of(context).pop(1);
        FileLogger.log(
          'Deleting player "${player.name}" from tournament ID: ${tournament.id}',
        );
        tournament.players.remove(player);
        onPlayersChanged?.call();
        showSnackbar(context, 'Player "${player.name}" deleted');
      },
    ),
  );
  return result == 1;
}

void confirmDisablePlayer(
  BuildContext context,
  Tournament tournament,
  Player player,
  VoidCallback? onPlayersChanged,
) {
  openDialog(
    context,
    title: 'Withdraw Player',
    titleIcon: Icons.person_off,
    child: (ctx, setDialogState, toggleMainAction) => Text(
      'Are you sure you want to withdraw (disable) "${player.name}"?\nDisabled players will not be paired in future rounds but can be re-enabled.',
    ),
    mainAction: DialogAction(
      title: 'Disable',
      onPressed: (_) {
        Navigator.of(context).pop(1);
        FileLogger.log(
          'Withdrawing player "${player.name}" (left at round ${tournament.rounds.length})',
        );
        player.leftAt = tournament.rounds.length;
        onPlayersChanged?.call();
        showSnackbar(context, 'Player "${player.name}" disabled');
      },
      isDestructive: true,
    ),
  );
}

void confirmReenablePlayer(
  BuildContext context,
  Tournament tournament,
  Player player,
  VoidCallback? onPlayersChanged,
) {
  openDialog(
    context,
    title: 'Re-enable Player',
    titleIcon: Icons.person,
    child: (ctx, setDialogState, toggleMainAction) => Text(
      'Are you sure you want to re-enable "${player.name}"?\nThis player will be paired again in future rounds.',
    ),
    mainAction: DialogAction(
      title: 'Re-enable',
      onPressed: (_) {
        Navigator.of(context).pop(1);
        FileLogger.log('Re-enabling player "${player.name}"');
        player.leftAt = null;
        onPlayersChanged?.call();
        showSnackbar(context, 'Player "${player.name}" re-enabled');
      },
    ),
  );
}

void showEditPlayerDialog(
  BuildContext context,
  Tournament tournament,
  Player? player,
  VoidCallback? onPlayersChanged,
) {
  final TextEditingController nameController = TextEditingController(
    text: player?.name,
  );
  final TextEditingController ratingController = TextEditingController(
    text: player?.rating.toString(),
  );
  final formKey = GlobalKey<FormState>();
  final isLateJoin = player == null && tournament.rounds.isNotEmpty;
  final isEditingAfterStart = player != null && tournament.rounds.isNotEmpty;
  final isAdding = player == null;

  Future<void> onSave() async {
    if (formKey.currentState!.validate()) {
      final newName = nameController.text.trim();
      if (isAdding || player!.name != newName) {
        // check if the player name already exists
        int duplicate = tournament.players.indexWhere((p) => p.name == newName);
        if (duplicate != -1) {
          bool confirm = await confirmDuplicatePlayerName(
            context,
            tournament.players[duplicate],
          );
          if (!confirm) {
            return;
          }
        }
      }

      Navigator.of(context).pop(1);
      player ??= Player(joinedAt: tournament.rounds.length);
      player!.name = newName;
      player!.rating = int.parse(
        ratingController.text.isEmpty ? '0' : ratingController.text,
      );
      if (isAdding) {
        FileLogger.log(
          'Adding new player: ${player!.name} (Rating: ${player!.rating})',
        );
        tournament.addPlayer(player!);
      } else {
        FileLogger.log(
          'Edited player: ${player!.name} (Rating: ${player!.rating})',
        );
        if (!isEditingAfterStart) {
          tournament.sortPlayers();
        }
      }
      onPlayersChanged?.call();
      showSnackbar(
        context,
        'Player "${player!.name}" ${isAdding ? 'added' : 'edited'}',
      );
    }
  }

  openDialog(
    context,
    width: defaultFormularDialogWidth,
    title:
        '${player == null ? 'New' : 'Edit'} Player${isLateJoin ? ' (Late Join)' : ''}',
    titleIcon: player == null ? Icons.person_add_alt_1 : editIcon,
    child: (ctx, setDialogState, toggleMainAction) => Form(
      key: formKey,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          if (isLateJoin) ...[
            const InfoPanel(
              Text(
                'The tournament has already started!\nLate join players will be paired in future rounds. The existing order of players will not be affected (added to the bottom of the list).',
              ),
            ),
            const SizedBox(height: 20),
          ],
          if (isEditingAfterStart) ...[
            const Warning(
              'Changing the players rating after the tournament has started does not change the initial ranking, nor does it affect past rounds.\nChanging the players name is uncritical.',
            ),
            const SizedBox(height: 20),
          ],
          const SizedBox(height: 5),
          InputField('Player name', nameController, autoFocus: !isLateJoin),
          const SizedBox(height: 25),
          InputField(
            'Player rating',
            ratingController,
            isOptional: true,
            inputType: TextInputType.number,
          ),
          if (player == null) ...[
            const SizedBox(height: 25),
            Description(
              'Hint: This Players form is intended to be as simple as possible. No need for attributes that have no effect. All that is needed is the player name to identify the player and the rating.\nIf the name starts with a FIDE title (like "FM") the title will be displayed properly.\nThe rating is needed for the order. Players are sorted automatically by their rating (descending). The order is very important for the Swiss pairing algorithm. The rating is optional. If left empty a rating of 0 will be used (sorted at the bottom of the list).',
              isExpandable: true,
              expandChars: 4,
            ),
          ],
        ],
      ),
    ),
    mainAction: DialogAction(
      title: 'Save',
      onPressed: (_) async {
        await onSave();
      },
    ),
    secondaryActions: isAdding
        ? [
            DialogAction(
              title: 'Save & New',
              onPressed: (_) async {
                await onSave();
                Future.delayed(
                  const Duration(milliseconds: 500),
                  () => showEditPlayerDialog(
                    context,
                    tournament,
                    null,
                    onPlayersChanged,
                  ),
                );
              },
            ),
          ]
        : null,
  );
}

void selectByePlayersDialog(
  BuildContext context,
  Tournament tournament,
  Function(List<int>) onByesSelected,
) {
  List<bool> selected = List.generate(
    tournament.players.length,
    (index) => false,
  );
  List<Player> filteredPlayers = tournament.players.toList();

  openDialog(
    context,
    title: 'Requested Byes',
    titleIcon: Icons.person_off,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        InfoPanel(
          Text(
            'Select the players who requested a bye for the upcoming round ${tournament.rounds.length + 1}.',
          ),
        ),
        InputTitle(
          'Players using a bye get half a point (as if played a draw) and will not be paired in the next round.',
        ),
        Row(
          mainAxisAlignment: .end,
          children: [
            SearchField(
              placeholder: 'Search Player',
              onSearch: (value) {
                setDialogState(() {
                  filteredPlayers = value.isEmpty
                      ? tournament.players.toList()
                      : tournament.players
                            .where(
                              (p) => p.name.toLowerCase().contains(
                                value.toLowerCase(),
                              ),
                            )
                            .toList();
                });
              },
            ),
            SizedBox(width: 10),
          ],
        ),
        ...filteredPlayers.map((player) {
          final realIndex = tournament.players.indexOf(player);
          final byesUsed = tournament.rounds
              .where(
                (r) => r.encounters.any(
                  (e) => e.playerIdW == realIndex && e.playerIdB == -2,
                ),
              )
              .length;
          return CheckboxListTile(
            title: PlayerTile.getTitledPlayerName(context, player.name),
            enabled: byesUsed < tournament.settings.bye,
            subtitle: Text('Byes used: $byesUsed / ${tournament.settings.bye}'),
            value: selected[realIndex],
            onChanged: (val) {
              setDialogState(() {
                selected[realIndex] = val!;
              });
              toggleMainAction(
                true,
                'Continue (${selected.where((s) => s).length} / ${tournament.players.length})',
              );
            },
          );
        }),
      ],
    ),
    mainAction: DialogAction(
      title: 'Continue (0 / ${tournament.players.length})',
      onPressed: (_) {
        Navigator.of(context).pop(1);
        final List<int> playerIds = [];
        for (final (index, s) in selected.indexed) {
          if (s) playerIds.add(index);
        }
        onByesSelected.call(playerIds);
      },
    ),
  );
}

Future<void> importPlayersFromFile(
  BuildContext context,
  List<Player> existing,
  void Function(List<Player>) onImportComplete,
) async {
  try {
    FileLogger.log('Picking file for import...');
    PlatformFile? result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.path != null) {
      FileLogger.log('Importing from file: ${result.path}');
      final uint8List = await result.readAsBytes();
      final dynamic decoded = jsonDecode(utf8.decode(uint8List));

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

      List<Player> players = [];
      List<int> tournamentIds = [];
      for (int tIndex = 0; tIndex < parsedTournaments.length; tIndex++) {
        for (final player in parsedTournaments[tIndex].players) {
          int index = players.indexWhere((p) => p.name == player.name);
          if (index == -1) {
            // name not found
            players.add(player);
            tournamentIds.add(tIndex);
          } else {
            // name already exists
            // -> take the player from the tournament which started more recent
            Tournament oldT = parsedTournaments[tournamentIds[index]];
            if (oldT.createdAt.compareTo(parsedTournaments[tIndex].createdAt) <
                0) {
              // switch because this tournament is more recent
              players[index] = player;
              tournamentIds[index] = tIndex;
              FileLogger.log(
                'Duplicate player ${player.name} -> switch (rating ${player.rating})',
              );
            } else {
              FileLogger.log(
                'Duplicate player ${players[index].name} -> keep (rating ${players[index].rating})',
              );
            }
          }
        }
      }

      FileLogger.log('Parsed ${players.length} players from import');

      if (players.isNotEmpty && context.mounted) {
        showImportConfirmationDialog(
          context,
          result.name,
          players,
          existing,
          onImportComplete,
        );
      }
    } else {
      FileLogger.log('Import cancelled by user');
    }
  } catch (e) {
    FileLogger.log('Error importing: $e');
    if (context.mounted) {
      showSnackbar(context, 'Error importing: $e');
    }
  }
}

void importPlayersFromTournament(
  BuildContext context,
  Tournament init,
  TournamentStorage storage,
  void Function(List<Player>) onImportComplete,
) async {
  List<Tournament> all = await storage.loadTournaments();
  openDialog(
    context,
    title: 'Import players from tournament',
    titleIcon: importIcon,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisAlignment: .center,
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: <Widget>[
        InputTitle("Select the tournament from which to import players:"),
        ...all
            .where((t) => t.id != init.id)
            .map(
              (t) => TournamentCard(
                tournament: t,
                onTap: (_) {
                  Navigator.of(context).pop();
                  showImportConfirmationDialog(
                    context,
                    t.title,
                    t.players,
                    init.players,
                    onImportComplete,
                  );
                },
              ),
            ),
      ],
    ),
  );
}

void showImportConfirmationDialog(
  BuildContext context,
  String filename,
  List<Player> players,
  List<Player> existing,
  void Function(List<Player>) onImportComplete,
) {
  List<bool> selected = List.generate(players.length, (index) => false);

  openDialog(
    context,
    title: 'Select Players to Import',
    titleIcon: importIcon,
    mainActionEnabled: false,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisAlignment: .center,
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: <Widget>[
        InfoPanel(
          Text(
            '$filename: contains ${players.length} players(s) that can be imported.',
          ),
        ),
        const SizedBox(height: 10),
        const InputTitle('Select players(s) to import:'),
        Column(
          crossAxisAlignment: .end,
          children: [
            Padding(
              padding: EdgeInsetsGeometry.only(right: 20),
              child: createPopupMenu([
                DialogAction(
                  title: 'select all',
                  icon: Icons.check_box_outlined,
                  onPressed: (_) => setDialogState(() {
                    selected = List.generate(players.length, (index) => true);
                    toggleMainAction(
                      true,
                      'Import Selected (${players.length} / ${players.length})',
                    );
                  }),
                ),
                DialogAction(
                  title: 'select all non-conflicting',
                  icon: Icons.indeterminate_check_box_outlined,
                  onPressed: (_) => setDialogState(() {
                    selected = List.generate(
                      players.length,
                      (index) =>
                          selected[index] ||
                          !existing.any((e) => e.name == players[index].name),
                    );
                    toggleMainAction(
                      selected.contains(true),
                      'Import Selected (${selected.where((s) => s).length} / ${players.length})',
                    );
                  }),
                ),
                DialogAction(
                  title: 'deselect all',
                  icon: Icons.check_box_outline_blank,
                  onPressed: (_) => setDialogState(() {
                    selected = List.generate(players.length, (index) => false);
                    toggleMainAction(
                      false,
                      'Import Selected (0 / ${players.length})',
                    );
                  }),
                ),
              ]),
            ),
            ...players.map((p) {
              final index = players.indexOf(p);
              return CheckboxListTile(
                title: Wrap(
                  spacing: 5,
                  children: [
                    Text(p.name),
                    MyBadge(
                      p.rating == 0 ? 'N/A' : p.rating.toString(),
                      variant: .tertiary,
                    ),
                  ],
                ),
                subtitle: existing.any((e) => e.name == p.name)
                    ? Warning('Name already exists.', small: true)
                    : null,
                value: selected[index],
                onChanged: (val) {
                  setDialogState(() {
                    selected[index] = val!;
                    toggleMainAction(
                      selected.contains(true),
                      'Import Selected (${selected.where((s) => s).length} / ${players.length})',
                    );
                  });
                },
              );
            }),
          ],
        ),
      ],
    ),
    mainAction: DialogAction(
      title: 'Import Selected (0 / ${players.length})',
      onPressed: (_) {
        Navigator.of(context).pop(1);
        FileLogger.log(
          'Importing ${selected.where((s) => s).length} players from $filename',
        );
        List<Player> imported = [];
        for (int i = 0; i < selected.length; i++) {
          if (selected[i]) {
            imported.add(
              Player(name: players[i].name, rating: players[i].rating),
            );
          }
        }
        onImportComplete(imported);
        if (context.mounted) {
          showSnackbar(context, 'Imported ${imported.length} players(s)');
        }
      },
    ),
  );
}
