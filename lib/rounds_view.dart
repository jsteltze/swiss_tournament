import 'package:js_flutter/components/info_panel.dart';
import 'package:js_flutter/components/list_view_scroll_indicator.dart';
import 'package:js_flutter/components/no_data_tile.dart';
import 'package:js_flutter/components/styled_text.dart';
import 'package:js_flutter/components/warning.dart';
import 'package:js_flutter/icons.dart';
import 'package:js_flutter/utils/dialog_utils.dart';
import 'package:js_flutter/utils/logger.dart';
import 'package:js_flutter/utils/snackbar_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/dialogs/player_dialogs.dart';
import 'package:swiss_tournament/encounters_view.dart';

import 'data/encounter.dart';
import 'data/tournament.dart';
import 'data/tournament_storage.dart';
import 'utils/javafo_utils.dart';

// stores ExpansionPanel state information
class RoundsPanel {
  RoundsPanel({
    required this.expandedValue,
    required this.headerValue,
    required this.headerIcon,
    this.isExpanded = false,
  });

  Widget expandedValue;
  String headerValue;
  Icon headerIcon;
  bool isExpanded;
}

final roundFinishedIcon = Icon(
  Icons.check_circle,
  applyTextScaling: true,
  color: Colors.green.withAlpha(150),
);

RoundsPanel generateItem(
  Tournament tournament,
  int index,
  VoidCallback? updateParent,
  VoidCallback? deleteRound,
) {
  int numberOfItems = tournament.rounds.length;
  return RoundsPanel(
    headerValue: 'Round ${index + 1}',
    headerIcon:
        index == numberOfItems - 1 &&
            tournament.rounds[index].encounters.any((e) => e.result.isEmpty)
        ? Icon(
            Icons.change_circle,
            applyTextScaling: true,
            color: Colors.grey.withAlpha(200),
          )
        : roundFinishedIcon,
    expandedValue: EncountersView(
      tournament: tournament,
      roundIndex: index,
      notifyRoundFinished: updateParent,
      deleteRound: deleteRound,
    ),
    isExpanded: index == numberOfItems - 1,
  );
}

class RoundsView extends StatefulWidget {
  final Tournament tournament;
  final TournamentStorage storage;
  final VoidCallback? onTournamentFinished;
  final VoidCallback? onRoundUpdate;

  const RoundsView({
    super.key,
    required this.storage,
    required this.tournament,
    this.onTournamentFinished,
    this.onRoundUpdate,
  });

  @override
  State<RoundsView> createState() => _RoundsViewState();
}

class _RoundsViewState extends State<RoundsView> {
  final List<RoundsPanel> _data = [];
  final GlobalKey<ListViewScrollIndicatorState> scrollViewKey =
      GlobalKey<ListViewScrollIndicatorState>();
  bool _isLoadingNewRound = false;
  ScrollController controller = ScrollController();

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.tournament.rounds.length; i++) {
      _data.add(
        generateItem(
          widget.tournament,
          i,
          _finishLastRound,
          () => _deleteRound(i),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.tournament.players.isEmpty
        ? NoDataTile(
            text: 'First add some players to the tournament.',
            icon: Icons.list,
          )
        : _buildPanel();
  }

  Widget _buildPanel() {
    return ListViewScrollIndicator(
      key: scrollViewKey,
      controller: controller,
      child: ListView(
        controller: controller,
        children: [
          ExpansionPanelList(
            expansionCallback: (int index, bool isExpanded) {
              setState(() {
                _data[index].isExpanded = isExpanded;
              });
              Future.delayed(
                Duration(milliseconds: 200),
                () =>
                    scrollViewKey.currentState?.onUpdate(flashScrollbar: true),
              );
            },
            children: _data.map<ExpansionPanel>((RoundsPanel item) {
              return ExpansionPanel(
                headerBuilder: (BuildContext context, bool isExpanded) {
                  return ListTile(
                    title: Text(item.headerValue),
                    leading: item.headerIcon,
                    //tileColor: Theme.of(context).colorScheme.secondaryContainer,
                  );
                },
                // Only construct EncountersView when the panel is actually open:
                body: item.isExpanded
                    ? item.expandedValue
                    : const SizedBox.shrink(),
                isExpanded: item.isExpanded,
              );
            }).toList(),
          ),
          if (_data.length < widget.tournament.numberOfRounds)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
                icon: _isLoadingNewRound
                    ? Container(
                        width: 24,
                        height: 24,
                        padding: const EdgeInsets.all(2.0),
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : Icon(
                        Icons.play_arrow,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                label: Text(
                  'Start Round ${widget.tournament.rounds.length + 1}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                onPressed: _isLoadingNewRound ? null : _startNewRound,
              ),
            ),
        ],
      ),
    );
  }

  void notifyUnfinishedEncounters(List<Encounter> encounters) {
    var unfinished = encounters.where((e) => e.result.isEmpty).toList();

    openDialog(
      context,
      title: 'Missing results',
      titleIcon: Icons.link_off_sharp,
      child: (ctx, setDialogState, toggleMainAction) => ListBody(
        children: <Widget>[
          Warning(
            'Cannot proceed to the next round because there ${unfinished.length == 1 ? 'is one missing result' : 'are ${unfinished.length} missing results'}:',
          ),
          const SizedBox(height: 10),
          ...unfinished.map(
            (e) => Text(
              ' - ${widget.tournament.players[e.playerIdW].name} vs ${widget.tournament.players[e.playerIdB].name}',
            ),
          ),
          const SizedBox(height: 10),
          InfoPanel(
            StyledText(
              '**Postpone a game:**\nTo postpone a game, you can temporarily select draw as the result. Then the next round can be started. When the game has been played the result can be changed.',
            ),
          ),
        ],
      ),
      closeButtonTitle: 'OK',
    );
  }

  void notifyTournamentFinished() {
    openDialog(
      context,
      title: 'Tournament finished',
      titleIcon: Icons.emoji_events_outlined,
      child: (ctx, setDialogState, toggleMainAction) => const Text(
        'Congratulations!\nThe tournament is finished.\n\nYou can now view the ranking.',
      ),
      closeButtonTitle: 'Close',
      mainAction: DialogAction(
        title: 'Go to ranking',
        onPressed: (_) {
          Navigator.of(context).pop(1);
          widget.onTournamentFinished?.call();
        },
      ),
    );
  }

  void notifyNotEnoughPlayers() {
    openDialog(
      context,
      title: 'Not enough players',
      titleIcon: Icons.error_outline,
      child: (ctx, setDialogState, toggleMainAction) => const Warning(
        'The number of (active) players is less or equal than the number of rounds.\nA Swiss tournament is not advisable for this conditions.\n\nIf the number of players is relatively small think about different tournament modes (like Round-Robin). Otherwise add more players or reduce the number of rounds.',
      ),
      closeButtonTitle: 'Close',
    );
  }

  void _startNewRound() async {
    var currentDbState = await widget.storage.getTournament(
      widget.tournament.id!,
    );
    if (currentDbState == null) {
      FileLogger.log('Error: Tournament not found in database!');
      return;
    }
    if (currentDbState.rounds.isNotEmpty &&
        currentDbState.rounds.last.encounters.any((e) => e.result.isEmpty)) {
      FileLogger.log('Cannot start new round: some encounters are unfinished.');
      notifyUnfinishedEncounters(currentDbState.rounds.last.encounters);
      return;
    }
    if (currentDbState.numberOfRounds >= currentDbState.players.length) {
      FileLogger.log('notify: not enough players');
      notifyNotEnoughPlayers();
      return;
    }
    if (currentDbState.settings.bye > 0) {
      FileLogger.log('open bye selection dialog');
      selectByePlayersDialog(context, currentDbState, _callJaVaFo);
      return;
    }

    _callJaVaFo([]);
  }

  void _callJaVaFo(List<int> byes) async {
    setState(() {
      _isLoadingNewRound = true;
    });
    FileLogger.log(
      'Starting new round for tournament ID: ${widget.tournament.id}',
    );
    try {
      var round = callJavaFo(widget.tournament, byes);
      widget.tournament.rounds.add(round);
      widget.tournament.update();
      setState(() {
        for (var item in _data) {
          item.isExpanded = false;
        }
        _data.add(
          generateItem(
            widget.tournament,
            widget.tournament.rounds.length - 1,
            _finishLastRound,
            () => _deleteRound(widget.tournament.rounds.length - 1),
          ),
        );
      });
      widget.onRoundUpdate?.call();
      showSnackbar(context, 'Round ${widget.tournament.rounds.length} started');
    } catch (ex) {
      if (mounted) {
        showErrorDialog(context, ex.toString());
      }
    } finally {
      setState(() {
        _isLoadingNewRound = false;
      });
      Future.delayed(
        Duration(milliseconds: 1000),
        () => scrollViewKey.currentState?.onUpdate(flashScrollbar: true),
      );
    }
  }

  void _deleteRound(int roundIndex) {
    openDialog(
      context,
      title: 'Delete round',
      titleIcon: deleteIcon,
      child: (ctx, setDialogState, toggleMainAction) =>
          roundIndex == widget.tournament.rounds.length - 1
          ? Text(
              'Are you sure you want to delete round ${roundIndex + 1}?\nAll entered results will be lost.',
            )
          : Warning('Only the last round can be deleted!'),
      mainAction: DialogAction(
        title: 'Delete',
        isDestructive: true,
        onPressed: roundIndex == widget.tournament.rounds.length - 1
            ? (_) {
                Navigator.of(context).pop(1);
                FileLogger.log(
                  'Deleting round ${roundIndex + 1} from tournament ${widget.tournament.id}',
                );
                widget.tournament.rounds.removeLast();
                widget.tournament.update();
                setState(() {
                  _data.removeLast();
                });
                widget.onRoundUpdate?.call();
                showSnackbar(context, 'Round ${roundIndex + 1} deleted');
                Future.delayed(
                  Duration(milliseconds: 500),
                  () => scrollViewKey.currentState?.onUpdate(
                    flashScrollbar: true,
                  ),
                );
              }
            : null,
      ),
    );
  }

  void _finishLastRound() {
    FileLogger.log(
      'Finishing last round of tournament ${widget.tournament.id}',
    );
    setState(() {
      _data.last.headerIcon = roundFinishedIcon;
      widget.tournament.rounds.last.finishedAt = DateTime.now();
      widget.tournament.update();
      widget.onRoundUpdate?.call();
    });
    if (widget.tournament.rounds.length == widget.tournament.numberOfRounds) {
      FileLogger.log('Tournament ${widget.tournament.id} finished!');
      Future.delayed(const Duration(seconds: 1), () {
        notifyTournamentFinished();
      });
    }
  }
}
