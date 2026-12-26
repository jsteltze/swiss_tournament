import 'package:duration/duration.dart';
import 'package:js_flutter/components/info_table_row.dart';
import 'package:js_flutter/utils/datetimex.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/data/tournament.dart';

class RoundsStats extends StatelessWidget {
  final Tournament tournament;
  final int roundIndex;

  const RoundsStats({
    super.key,
    required this.tournament,
    required this.roundIndex,
  });

  @override
  Widget build(BuildContext context) {
    final round = tournament.rounds[roundIndex];
    final encounters = round.encounters;
    final pairings = encounters.length;
    final open = encounters.where((e) => e.result == "").length;
    final duration = round.finishedAt?.difference(round.startedAt);
    final winCountWhite = encounters.where((e) => e.result == '1-0').length;
    final winCountBlack = encounters.where((e) => e.result == '0-1').length;
    final drawCount = encounters.where((e) => e.result == '0.5-0.5').length;
    final byeCount = encounters.where((e) => e.isBye()).length;
    final byeCountPairing = encounters
        .where((e) => e.result == '+ -' && e.playerIdB == -1)
        .length;
    final byeCountRequested = encounters
        .where((e) => e.result == '0.5-0.5' && e.playerIdB == -2)
        .length;

    return Container(
      padding: .symmetric(horizontal: 5, vertical: 10),
      child: Column(
        children: [
          Text(
            'Round ${roundIndex + 1} Stats',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Table(
            columnWidths: const <int, TableColumnWidth>{
              0: IntrinsicColumnWidth(),
              1: FlexColumnWidth(),
            },
            children: [
              if (round.acceleratedRoundVirtualPoints > 0.0)
                InfoRow(
                  "Baku Info: ",
                  "This is an accelerated round.\nPlayers #1-#${(2 * tournament.players.length) ~/ 4} have received ${round.acceleratedRoundVirtualPoints} virtual points.",
                ).build(context),
              InfoRow(
                "Started: ",
                round.startedAt.toHumanString(),
              ).build(context),
              if (round.finishedAt != null)
                InfoRow(
                  "Finished: ",
                  '',
                  contentWidget: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "${round.finishedAt!.toHumanString()} (",
                        ),
                        WidgetSpan(
                          child: Icon(
                            Icons.access_time,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary
                                .withAlpha(160),
                          ),
                        ),
                        TextSpan(
                          text:
                              " ${duration?.pretty(upperTersity: DurationTersity.day, tersity: duration.inDays > 0 ? DurationTersity.hour : DurationTersity.minute)})",
                        ),
                      ],
                    ),
                  ),
                ).build(context),
              if (open < pairings) ...[
                InfoRow(
                  "Wins: ",
                  '$winCountWhite white (${(winCountWhite * 100 / (pairings - open)).round()}%), $winCountBlack black (${(winCountBlack * 100 / (pairings - open)).round()}%)',
                ).build(context),
                InfoRow(
                  "Draws: ",
                  '$drawCount (${(drawCount * 100 / (pairings - open)).round()}%)',
                ).build(context),
                if (byeCountPairing > 0 || byeCountRequested > 0)
                  InfoRow(
                    "Byes: ",
                    '$byeCountPairing (pairing bye)${byeCountRequested > 0 ? ', $byeCountRequested (requested)' : ''}',
                  ).build(context),
                if (byeCount > byeCountPairing + byeCountRequested)
                  InfoRow(
                    "Forfeits: ",
                    '${byeCount - byeCountPairing - byeCountRequested} missing opponents',
                  ).build(context),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
