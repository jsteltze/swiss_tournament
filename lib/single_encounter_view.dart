import 'package:js_flutter/components/badge.dart';
import 'package:js_flutter/components/info_panel.dart';
import 'package:js_flutter/components/input_title.dart';
import 'package:js_flutter/components/warning.dart';
import 'package:js_flutter/icons.dart';
import 'package:js_flutter/utils/dialog_utils.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:swiss_tournament/components/player_tile.dart';
import 'package:swiss_tournament/components/result_tile.dart';
import 'package:swiss_tournament/data/encounter.dart';
import 'package:swiss_tournament/data/tournament.dart';

import 'data/fide_titles.dart';
import 'data/player.dart';
import 'data/player_ratings.dart';

class SingleEncounterView extends StatelessWidget {
  final int roundIndex;
  final Encounter encounter;
  final Tournament tournament;
  final VoidCallback updateParent;

  const SingleEncounterView({
    super.key,
    required this.roundIndex,
    required this.encounter,
    required this.tournament,
    required this.updateParent,
  });

  @override
  Widget build(BuildContext context) {
    final index = tournament.rounds[roundIndex].encounters.indexOf(encounter);
    final playerW = encounter.playerIdW < 0
        ? Player.bye
        : tournament.players[encounter.playerIdW];
    final playerB = encounter.playerIdB < 0
        ? Player.bye
        : tournament.players[encounter.playerIdB];
    var pointsW = PlayerRatings.getPoints(
      tournament.rounds,
      encounter.playerIdW,
      roundIndex,
    );
    var pointsB = PlayerRatings.getPoints(
      tournament.rounds,
      encounter.playerIdB,
      roundIndex,
    );

    return Card(
      key: ValueKey('${encounter.playerIdW}-${encounter.playerIdB}-card'),
      elevation: 2,
      surfaceTintColor: encounter.result.isNotEmpty
          ? Theme.of(context).colorScheme.primary.withAlpha(20)
          : Colors.transparent,
      child: InkWell(
        onTap: () => _showResultDialog(encounter, context),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary
                    .withAlpha(encounter.result.isEmpty ? 20 : 0),
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              width: .infinity,
              alignment: .center,
              child: Text(
                '#${index + 1}',
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  color: Theme.of(context).colorScheme.primary.withAlpha(160),
                ),
              ),
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: PlayerTile(
                    player: playerW,
                    points: pointsW,
                    index: encounter.playerIdW,
                  ),
                ),
                ResultTile(
                  result: encounter.result,
                  key: ValueKey(
                    '${encounter.playerIdW}-${encounter.playerIdB}-res',
                  ),
                ),
                Expanded(
                  child: PlayerTile(
                    player: playerB,
                    points: pointsB,
                    index: encounter.playerIdB,
                    alignLeft: false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showResultDialog(Encounter encounter, BuildContext context) {
    final possibleResults1 = ["1-0", "0.5-0.5", "0-1"];
    final possibleResults2 = ["+ -", "- +"];
    if (encounter.playerIdW < 0 || encounter.playerIdB < 0) {
      String reason = encounter.playerIdW == -1 || encounter.playerIdB == -1
          ? 'Reason: The player (currently last place in the standings among the players who have not yet sat out a round) is granted a full point due to an odd number of players in this round.'
          : 'Reason: The player has chosen to request a voluntary half-point bye.';
      openDialog(
        context,
        title: 'Bye information',
        titleIcon: Icons.safety_divider,
        child: (ctx, setDialogState, toggleMainAction) => Column(
          children: [
            InfoPanel(
              Text('This is an automatic result that cannot be changed.'),
            ),
            Text(reason),
          ],
        ),
        closeButtonTitle: 'Close',
      );
      return;
    }

    String? selectedResult = encounter.result;
    final selectedResultsBool1 = possibleResults1
        .map((p) => p == encounter.result)
        .toList();
    final selectedResultsBool2 = possibleResults2
        .map((p) => p == encounter.result)
        .toList();

    String playerNameW = tournament.players[encounter.playerIdW].name;
    String playerNameB = tournament.players[encounter.playerIdB].name;
    Title? titleW = Title.getByName(playerNameW);
    Title? titleB = Title.getByName(playerNameB);
    if (titleW != null) {
      playerNameW = playerNameW.substring(titleW.shortName.length + 1);
    }
    if (titleB != null) {
      playerNameB = playerNameB.substring(titleB.shortName.length + 1);
    }

    openDialog(
      context,
      titleIcon: Icons.safety_divider,
      child: (ctx, setDialogState, toggleMainAction) => Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          IntrinsicHeight(
            child: Stack(
              alignment: .center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        constraints: BoxConstraints.expand(),
                        padding: EdgeInsets.only(
                          left: 10,
                          top: 10,
                          bottom: 10,
                          right: 25,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary
                                .withAlpha(40),
                          ),
                          color: Theme.of(context).colorScheme.surfaceBright,
                        ),
                        alignment: .centerLeft,
                        child: Column(
                          crossAxisAlignment: .start,
                          mainAxisAlignment: .center,
                          children: [
                            if (titleW != null)
                              MyBadge(titleW.shortName, variant: .secondary),
                            Text(
                              playerNameW,
                              textAlign: .start,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            MyBadge(
                              tournament.players[encounter.playerIdW]
                                  .getRatingText(false),
                              variant: .tertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        constraints: BoxConstraints.expand(),
                        padding: EdgeInsets.only(
                          left: 25,
                          top: 10,
                          bottom: 10,
                          right: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary
                                .withAlpha(40),
                          ),
                          color: Theme.of(context).colorScheme.surfaceDim,
                        ),
                        alignment: .centerRight,
                        child: Column(
                          crossAxisAlignment: .end,
                          mainAxisAlignment: .center,
                          children: [
                            if (titleB != null)
                              MyBadge(titleB.shortName, variant: .secondary),
                            Text(
                              playerNameB,
                              textAlign: .end,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            MyBadge(
                              tournament.players[encounter.playerIdB]
                                  .getRatingText(false),
                              variant: .tertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary
                          .withAlpha(40),
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(24.0)),
                    color: Theme.of(context).colorScheme.surfaceContainer,
                  ),
                  alignment: .center,
                  child: Text(
                    'vs',
                    textAlign: .center,
                    style: TextStyle(
                      fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: .bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Center(child: InputTitle('Select Result:')),
          Center(
            child: Stack(
              alignment: .center,
              children: [
                Row(
                  mainAxisAlignment: .center,
                  spacing: 1,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 1),
                      padding: EdgeInsets.all(5),
                      constraints: const BoxConstraints(
                        minHeight: 50.0,
                        minWidth: 80.0,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8.0),
                          bottomLeft: Radius.circular(8.0),
                        ),
                        color: Theme.of(context).colorScheme.surfaceBright,
                      ),
                      child: Column(
                        children: [
                          Text(
                            '1-0',
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(
                                  fontWeight: .bold,
                                  color: Colors.transparent,
                                ),
                          ),
                          Text(
                            'white win',
                            style: TextStyle(color: Colors.transparent),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 1),
                      padding: EdgeInsets.all(5),
                      constraints: const BoxConstraints(
                        minHeight: 50.0,
                        minWidth: 80.0,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.surfaceBright,
                            Theme.of(context).colorScheme.surfaceDim,
                          ],
                          begin: const FractionalOffset(0.2, 0.0),
                          end: const FractionalOffset(0.8, 0.0),
                          stops: [0.0, 1.0],
                          tileMode: TileMode.clamp,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '\u{00BD} - \u{00BD}',
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(
                                  fontWeight: .bold,
                                  color: Colors.transparent,
                                ),
                          ),
                          Text(
                            'draw',
                            style: TextStyle(color: Colors.transparent),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 1),
                      padding: EdgeInsets.all(5),
                      constraints: const BoxConstraints(
                        minHeight: 50.0,
                        minWidth: 80.0,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(8.0),
                          bottomRight: Radius.circular(8.0),
                        ),
                        color: Theme.of(context).colorScheme.surfaceDim,
                      ),
                      child: Column(
                        children: [
                          Text(
                            '0-1',
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(
                                  fontWeight: .bold,
                                  color: Colors.transparent,
                                ),
                          ),
                          Text(
                            'black win',
                            style: TextStyle(color: Colors.transparent),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ToggleButtons(
                  onPressed: (int? newValue) {
                    setDialogState(() {
                      // The button that is tapped is set to true, and the others to false.
                      for (int i = 0; i < selectedResultsBool1.length; i++) {
                        selectedResultsBool1[i] = i == newValue;
                      }
                      selectedResult = possibleResults1[newValue!];
                      selectedResultsBool2.fillRange(
                        0,
                        selectedResultsBool2.length,
                        false,
                      );
                      toggleMainAction(true);
                    });
                  },
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  selectedBorderColor: Theme.of(context).colorScheme.primary,
                  color: Theme.of(context).colorScheme.primary,
                  constraints: const BoxConstraints(
                    minHeight: 50.0,
                    minWidth: 80.0,
                  ),
                  isSelected: selectedResultsBool1,
                  children: [
                    Container(
                      padding: EdgeInsets.all(5),
                      child: Column(
                        children: [
                          Text(
                            '1-0',
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(fontWeight: .bold),
                          ),
                          Text('white win'),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(5),
                      child: Column(
                        children: [
                          Text(
                            '\u{00BD} - \u{00BD}',
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(fontWeight: .bold),
                          ),
                          Text('draw'),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(5),
                      child: Column(
                        children: [
                          Text(
                            '0-1',
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(fontWeight: .bold),
                          ),
                          Text('black win'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 10),

          Center(
            child: ExpansionTile(
              title: InputTitle(
                '          more result options:',
                textAlign: .center,
              ),
              initiallyExpanded: ['+ -', '- +'].contains(encounter.result),
              shape: BoxBorder.all(color: Colors.transparent),
              children: [
                Center(
                  child: Stack(
                    alignment: .center,
                    children: [
                      Row(
                        mainAxisAlignment: .center,
                        spacing: 1,
                        children: [
                          Container(
                            margin: EdgeInsets.only(top: 1),
                            padding: EdgeInsets.all(5),
                            constraints: const BoxConstraints(
                              minHeight: 50.0,
                              minWidth: 120.0,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(8.0),
                                bottomLeft: Radius.circular(8.0),
                              ),
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceBright,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '+ -',
                                  style: Theme.of(context).textTheme.bodyLarge!
                                      .copyWith(
                                        fontWeight: .bold,
                                        color: Colors.transparent,
                                      ),
                                ),
                                Text(
                                  'black missing',
                                  style: TextStyle(color: Colors.transparent),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 1),
                            padding: EdgeInsets.all(5),
                            constraints: const BoxConstraints(
                              minHeight: 50.0,
                              minWidth: 120.0,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(8.0),
                                bottomRight: Radius.circular(8.0),
                              ),
                              color: Theme.of(context).colorScheme.surfaceDim,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '- +',
                                  style: Theme.of(context).textTheme.bodyLarge!
                                      .copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.transparent,
                                      ),
                                ),
                                Text(
                                  'white missing',
                                  style: TextStyle(color: Colors.transparent),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      ToggleButtons(
                        onPressed: (int? newValue) {
                          setDialogState(() {
                            // The button that is tapped is set to true, and the others to false.
                            for (
                              int i = 0;
                              i < selectedResultsBool2.length;
                              i++
                            ) {
                              selectedResultsBool2[i] = i == newValue;
                            }
                            selectedResult = possibleResults2[newValue!];
                            selectedResultsBool1.fillRange(
                              0,
                              selectedResultsBool1.length,
                              false,
                            );
                            toggleMainAction(true);
                          });
                        },
                        borderRadius: const BorderRadius.all(
                          Radius.circular(8),
                        ),
                        selectedBorderColor: Theme.of(context)
                            .colorScheme
                            .primary,
                        color: Theme.of(context).colorScheme.primary,
                        constraints: const BoxConstraints(
                          minHeight: 50.0,
                          minWidth: 120.0,
                        ),
                        isSelected: selectedResultsBool2,
                        children: [
                          Container(
                            padding: EdgeInsets.all(5),
                            child: Column(
                              children: [
                                Text(
                                  '+ -',
                                  style: Theme.of(context).textTheme.bodyLarge!
                                      .copyWith(fontWeight: .bold),
                                ),
                                Text('black missing'),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(5),
                            child: Column(
                              children: [
                                Text(
                                  '- +',
                                  style: Theme.of(context).textTheme.bodyLarge!
                                      .copyWith(fontWeight: .bold),
                                ),
                                Text('white missing'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (roundIndex < tournament.rounds.length - 1)
            Warning(
              'Changing the results of past rounds is possible but should be handled with care.\nA different result would have probably lead to a different pairing of the subsequent round.',
            ),
        ],
      ),
      mainActionEnabled: false,
      mainAction: DialogAction(
        title: 'Save',
        onPressed: (_) {
          if (selectedResult == null || selectedResult!.isEmpty) {
            showErrorDialog(context, 'No result selected!');
            return;
          }
          Navigator.of(context).pop(1);
          encounter.result = selectedResult!;
          tournament.update();
          updateParent();
        },
      ),
      secondaryActions:
          tournament.rounds.length == roundIndex + 1 && encounter.result != ''
          ? [
              DialogAction(
                title: 'Delete',
                icon: deleteIcon,
                isDestructive: true,
                onPressed: (_) {
                  Navigator.of(context).pop(1);
                  encounter.result = '';
                  tournament.update();
                  updateParent();
                },
              ),
            ]
          : null,
    );
  }
}
