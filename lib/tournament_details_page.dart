import 'package:js_flutter/components/floating_action_button.dart';
import 'package:js_flutter/components/modal_bottom_sheet.dart';
import 'package:js_flutter/components/search_field.dart';
import 'package:js_flutter/icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/data/player.dart';
import 'package:swiss_tournament/dialogs/tournament_popup_menu.dart';
import 'package:swiss_tournament/ranking_view.dart';

import 'data/tournament.dart';
import 'data/tournament_storage.dart';
import 'dialogs/player_dialogs.dart';
import 'players_view.dart';
import 'rounds_view.dart';

class TournamentDetailsPage extends StatefulWidget {
  final Tournament tournament;
  final TournamentStorage storage;
  final Function(Tournament)? onDelete;
  final Function(Tournament)? onUpdate;
  final Function(Tournament)? onDuplicate;

  const TournamentDetailsPage({
    super.key,
    required this.storage,
    required this.tournament,
    this.onDelete,
    this.onUpdate,
    this.onDuplicate,
  });

  @override
  State<TournamentDetailsPage> createState() => _TournamentDetailsPageState();
}

class _TournamentDetailsPageState extends State<TournamentDetailsPage> {
  int _selectedIndex = 0;
  String _playerSearch = '';

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onUpdatePlayers() {
    setState(() {
      _playerSearch = '';
    });
    widget.tournament.update();
    widget.onUpdate?.call(widget.tournament);
  }

  void _addPlayer() {
    showEditPlayerDialog(context, widget.tournament, null, _onUpdatePlayers);
  }

  void _onImportPlayers(List<Player> players) {
    for (final Player p in players) {
      widget.tournament.addPlayer(p);
    }
    widget.tournament.sortPlayers();
    _onUpdatePlayers();
  }

  void _onUpdate() {
    setState(() {
      widget.onUpdate?.call(widget.tournament);
    });
  }

  void _applyNewSettings(TournamentSettings settings) {
    widget.tournament.settings = settings;
    widget.tournament.update();
    setState(() {
      _selectedIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyContent;
    switch (_selectedIndex) {
      case 1:
        bodyContent = RoundsView(
          tournament: widget.tournament,
          storage: widget.storage,
          onTournamentFinished: () => setState(() {
            _selectedIndex = 2;
          }),
          onRoundUpdate: _onUpdate,
        );
        break;
      case 2:
        bodyContent = RankingView(
          tournament: widget.tournament,
          onSettingsUpdate: _applyNewSettings,
        );
        break;
      case 0:
      default:
        bodyContent = PlayersView(
          tournament: widget.tournament,
          filter: _playerSearch,
          onPlayersChanged: _onUpdatePlayers,
        );
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).textScaler.scale(65),
        title: Column(
          crossAxisAlignment: .start,
          children: [
            Text(widget.tournament.title),
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  'Rounds: ${widget.tournament.numberOfRounds}',
                  style: Theme.of(context).textTheme.titleSmall!
                      .copyWith(color: Theme.of(context).colorScheme.secondary),
                ),
                widget.tournament.getStateBadge(false),
              ],
            ),
            SizedBox(height: 4),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TournamentPopupMenu(
            tournament: widget.tournament,
            storage: widget.storage,
            onEdit: (_) => _onUpdate(),
            onDelete: (t) {
              widget.onDelete?.call(t);
              Navigator.pop(context);
            },
            onUpdate: (t) {
              widget.onUpdate?.call(t);
              Navigator.pop(context);
            },
            onDuplicate: (t) {
              Navigator.pop(context);
              widget.onDuplicate?.call(t);
            },
          ),
        ],
      ),
      body: bodyContent,
      floatingActionButton: _selectedIndex == 0
          ? Row(
              mainAxisAlignment: .end,
              spacing: 10,
              children: [
                if (widget.tournament.players.isNotEmpty)
                  SearchField(
                    onSearch: (value) {
                      setState(() {
                        _playerSearch = value;
                      });
                    },
                  ),
                if (!widget.tournament.isFinished()) ...[
                  createFAB(
                    context,
                    'Import Players',
                    importIcon,
                    isSecondary: true,
                    () => showMyModalBottomSheet(
                      context,
                      title: 'Import Players',
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            importPlayersFromFile(
                              context,
                              widget.tournament.players,
                              _onImportPlayers,
                            );
                            Navigator.pop(context);
                          },
                          icon: Icon(Icons.file_open, applyTextScaling: true),
                          label: Text('from local file'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            importPlayersFromTournament(
                              context,
                              widget.tournament,
                              widget.storage,
                              _onImportPlayers,
                            );
                            Navigator.pop(context);
                          },
                          icon: Icon(
                            Icons.emoji_events,
                            applyTextScaling: true,
                          ),
                          label: Text('from other tournament'),
                        ),
                      ],
                    ),
                  ),
                  createFAB(context, 'Add Player', addIcon, _addPlayer),
                ],
              ],
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Players'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Rounds'),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Ranking',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        selectedLabelStyle: TextStyle(fontWeight: .bold),
        selectedFontSize: MediaQuery.of(context).textScaler.scale(14.0),
        unselectedFontSize: MediaQuery.of(context).textScaler.scale(14.0),
        onTap: _onItemTapped,
      ),
    );
  }
}
