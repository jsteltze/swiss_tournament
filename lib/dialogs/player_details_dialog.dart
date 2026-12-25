import 'dart:math' as math;

import 'package:js_flutter/components/badge.dart';
import 'package:js_flutter/components/info_panel.dart';
import 'package:js_flutter/components/info_table_row.dart';
import 'package:js_flutter/components/swipable_dialog.dart';
import 'package:js_flutter/icons.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:swiss_tournament/data/encounter.dart';
import 'package:swiss_tournament/data/fide_titles.dart';
import 'package:swiss_tournament/data/player_ratings.dart';
import 'package:swiss_tournament/data/tournament.dart';

List<Widget> getPlayerContents(
  int index,
  Tournament tournament,
  BuildContext context,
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
  int roundIndex = 1;
  int rankDiff = r.rank! - index - 1;
  Color rankDiffColor = Colors.grey;
  if (rankDiff > 0) {
    rankDiffColor = Colors.red.withAlpha(150);
  } else if (rankDiff < 0) {
    rankDiffColor = Colors.green.withAlpha(150);
  }

  return [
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
                child: FittedBox(
                  alignment: .centerStart,
                  fit: .scaleDown,
                  child: Text(
                    '(Win/Draw/Lose)',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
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
                  style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: .bold,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '(${r.wins}/${r.draws}/${r.losses})',
                  style: Theme.of(context).textTheme.headlineLarge!
                      .copyWith(color: Theme.of(context).colorScheme.primary),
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
              Row(
                children: [
                  Text(
                    '#${r.rank} ${r.sharedPlace.isNotEmpty ? '(shared)' : ''}',
                  ),
                  SizedBox(width: 8),
                  if (rankDiff == 0)
                    Text('±', style: TextStyle(color: rankDiffColor))
                  else
                    getArrow(rankDiff > 0 ? .bad : .good, context),
                  Text(
                    rankDiff.abs().toString(),
                    style: TextStyle(color: rankDiffColor),
                  ),
                ],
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
          'Tiebreak${tournament.settings.tb2 == .no ? '' : ' 1'}: ',
          '${tournament.settings.tb1.formatScore(r.tiebreak1!)} (${tournament.settings.tb1.shortName})',
        ).build(context),
        if (tournament.settings.tb2 != .no)
          InfoRow(
            'Tiebreak 2: ',
            '${tournament.settings.tb2.formatScore(r.tiebreak2!)} (${tournament.settings.tb2.shortName})',
          ).build(context),
        InfoRow('Start Rank: ', '#${index + 1}').build(context),
        InfoRow(
          'Rating: ',
          r.player.rating > 0 ? r.player.rating.toString() : 'N/A',
        ).build(context),
        InfoRow(
          'Performance: ',
          '',
          contentWidget: r.getPerformanceWidget(context),
        ).build(context),
        if (title != null)
          InfoRow('FIDE-Title: ', title.longName).build(context),
        if (r.player.joinedAt > 0)
          InfoRow('Joined at: ', 'Round ${r.player.joinedAt}').build(context),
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
          0: IntrinsicColumnWidth(),
          1: FlexColumnWidth(),
          2: IntrinsicColumnWidth(),
        },
        children: tournament.rounds.map((r) {
          final encounter = r.encounters.firstWhere(
            (e) => e.playerIdB == index || e.playerIdW == index,
            orElse: () => Encounter(playerIdW: -1, playerIdB: -1),
          );
          String opponentName = '-';
          int opponentRating = 0;
          double? opponentScore;
          double? expected;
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
            if (opponentId >= 0) {
              opponentRating = tournament.players[opponentId].rating;
            }
            opponentScore = PlayerRatings.getPoints(
              tournament.rounds,
              opponentId,
            );
            expected =
                1.0 /
                (1.0 +
                    math.pow(
                      10.0,
                      (opponentRating - tournament.players[index].rating) /
                          400.0,
                    ));
          }
          return TableRow(
            children: [
              Container(
                decoration: tableDeco,
                padding: EdgeInsets.symmetric(horizontal: 5),
                child: Text(
                  (roundIndex++).toString(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Container(
                decoration: tableDeco,
                padding: EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            opponentName,
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                        ),
                        Text(
                          ' (${opponentRating == 0 ? 'N/A' : opponentRating.toString()})',
                        ),
                      ],
                    ),
                    Text(
                      '${opponentScore == null ? '' : 'Score=$opponentScore  '}${expected == null ? '' : 'Exp=${expected.toStringAsFixed(4)}'}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant
                            .withAlpha(150),
                      ),
                    ),
                  ],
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
  ];
}

Widget getHeader(int index, Tournament tournament, BuildContext context) =>
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.person,
          size: 24,
          color:
              Theme.of(context).dialogTheme.iconColor ??
              Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(height: 16.0),
        Text(
          tournament.players[index].name,
          textAlign: TextAlign.center,
          style:
              (Theme.of(context).dialogTheme.titleTextStyle ??
                      Theme.of(context).textTheme.headlineSmall)!
                  .copyWith(color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(height: 12),
      ],
    );

void showPlayerDetailsDialog(
  BuildContext context,
  int index,
  Tournament tournament,
) {
  showDialog(
    context: context,
    builder: (context) => SwipeableDialog(
      headerBuilder: (ctx, index) => getHeader(index, tournament, ctx),
      itemBuilder: (ctx, index) => Column(
        crossAxisAlignment: .start,
        children: getPlayerContents(index, tournament, context),
      ),
      pageCount: tournament.players.length,
      initialPage: index,
    ),
  );
}
