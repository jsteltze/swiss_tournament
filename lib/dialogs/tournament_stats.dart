import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:js_flutter/components/badge.dart';
import 'package:js_flutter/components/chat_bubble.dart';
import 'package:js_flutter/components/widget_with_text.dart';
import 'package:js_flutter/utils/dialog_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/data/encounter.dart';
import 'package:swiss_tournament/data/player.dart';
import 'package:swiss_tournament/data/player_ratings.dart';
import 'package:swiss_tournament/data/tournament.dart';

final animationDuration = 500;
final animationDelay = 200;

Widget getHighlightBubble(
  bool left,
  Widget content,
  String title,
  String subtitle,
  String imagePath,
  BuildContext ctx,
) => ChatBubble(
  isMe: left,
  child: Column(
    spacing: 5,
    children: [
      Row(
        spacing: 10,
        textDirection: left ? .ltr : .rtl,
        children: [
          Image.asset(imagePath, width: 60, height: 60),
          Expanded(
            child: Column(
              spacing: 2,
              crossAxisAlignment: left ? .start : .end,
              children: [
                Text(
                  title,
                  textAlign: left ? .start : .end,
                  style: Theme.of(ctx).textTheme.titleMedium!
                      .copyWith(color: Theme.of(ctx).colorScheme.primary),
                ),
                Divider(height: 0.5),
                Text(subtitle, textAlign: left ? .start : .end),
              ],
            ),
          ),
        ],
      ),
      content,
    ],
  ),
);

Widget getLegendItem(String label, Color color, BuildContext ctx) => Row(
  spacing: 5,
  mainAxisSize: .min,
  children: [
    Container(
      width: MediaQuery.of(ctx).textScaler.scale(12),
      height: MediaQuery.of(ctx).textScaler.scale(12),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: .circular(3),
        border: .all(color: Theme.of(ctx).colorScheme.outline),
        color: color,
      ),
    ),
    Text(label),
  ],
);

Widget topTitles(double value, TitleMeta meta) {
  const style = TextStyle(fontSize: 10);
  return SideTitleWidget(
    meta: meta,
    child: Text(value.toInt().toString(), style: style),
  );
}

void showStatsDialog(
  BuildContext context,
  Tournament tournament,
  List<PlayerRatings> ratings,
) {
  bool triggerAnimation = false;
  int pieChartTouchIndex = -1;

  openDialog(
    context,
    title: 'Tournament Stats',
    titleIcon: Icons.show_chart,
    closeButtonTitle: null,
    wrapInScrollView: true,
    child: (ctx, setDialogState, toggleMainAction) {
      if (!triggerAnimation) {
        Future.delayed(Duration(milliseconds: animationDelay), () {
          setDialogState(() {
            triggerAnimation = true;
          });
        });
      }
      final whiteColor = Theme.of(ctx).colorScheme.surfaceBright;
      final blackColor = Theme.of(ctx).colorScheme.surfaceDim;
      final drawColor = Color.lerp(whiteColor, blackColor, 0.5);
      final missingOppColor = Theme.of(ctx).colorScheme.errorContainer;
      final byePairingColor = Theme.of(ctx).colorScheme.primaryContainer;
      final byeRequestedColor = Theme.of(ctx).colorScheme.secondary;

      final maxGames = tournament.rounds
          .map((r) => r.encounters.length)
          .reduce(max);
      var totalWinsWhite = 0.0;
      var totalWinsBlack = 0.0;
      var totalDraws = 0.0;
      final pairingByes = tournament.rounds
          .map((r) => r.encounters.where((e) => e.playerIdB == -1).length)
          .reduce((a, b) => a + b);
      final requestedByes = tournament.rounds
          .map((r) => r.encounters.where((e) => e.playerIdB == -2).length)
          .reduce((a, b) => a + b);
      final missingOpponents =
          tournament.rounds
              .map((r) => r.encounters.where((e) => e.isBye()).length)
              .reduce((a, b) => a + b) -
          pairingByes;

      final List<Player> playerInvincibles = ratings
          .where((r) => r.losses == 0)
          .map((r) => r.player)
          .toList();
      final playerIdWinner = ratings[0].playerId;
      final List<Encounter> encountersBeatFirst = tournament.rounds
          .expand((r) => r.encounters)
          .where((e) => e.getResult(playerIdWinner) == '0')
          .toList();
      final List<Player> upsetPlayers = [];
      final List<int> upsetRounds = [];
      final List<Player> upsetOpponents = [];
      for (int playerId = 0; playerId < tournament.players.length; playerId++) {
        if (tournament.players[playerId].rating > 0) {
          for (int r = 0; r < tournament.rounds.length; r++) {
            final encounter = tournament.rounds[r].findByPlayer(playerId);
            if (encounter != null && encounter.result.isNotEmpty) {
              int opponentId = encounter.playerIdW == playerId
                  ? encounter.playerIdB
                  : encounter.playerIdW;
              if (opponentId < 0 ||
                  tournament.players[opponentId].rating == 0) {
                continue;
              }
              int ratingDiff =
                  tournament.players[opponentId].rating -
                  tournament.players[playerId].rating;
              if (encounter.getResult(playerId) == "1" && ratingDiff > 200) {
                upsetPlayers.add(tournament.players[playerId]);
                upsetOpponents.add(tournament.players[opponentId]);
                upsetRounds.add(r + 1);
              }
            }
          }
        }
      }

      final numberHighlights =
          (playerInvincibles.isEmpty ? 0 : 1) +
          (encountersBeatFirst.isEmpty ? 0 : 1) +
          (upsetPlayers.isEmpty ? 0 : 1);
      var highlightIndex = 0;

      List<BarChartGroupData> spots = tournament.rounds.asMap().entries.map((
        entry,
      ) {
        final winsWhite = entry.value.encounters
            .where((e) => e.result == '1-0')
            .length
            .toDouble();
        totalWinsWhite += winsWhite;
        final winsBlack = entry.value.encounters
            .where((e) => e.result == '0-1')
            .length
            .toDouble();
        totalWinsBlack += winsBlack;
        final draws = entry.value.encounters
            .where((e) => e.result == '0.5-0.5' && e.playerIdB != -2)
            .length
            .toDouble();
        totalDraws += draws;

        return BarChartGroupData(
          x: entry.key + 1,
          barRods: [
            BarChartRodData(
              toY: winsBlack + winsWhite + draws,
              rodStackItems: [
                BarChartRodStackItem(0, winsWhite, whiteColor),
                BarChartRodStackItem(winsWhite, winsWhite + draws, drawColor),
                BarChartRodStackItem(
                  winsWhite + draws,
                  winsWhite + draws + winsBlack,
                  blackColor,
                ),
              ],
              borderRadius: BorderRadius.all(Radius.circular(10)),
              borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
              width: 20,
            ),
          ],
        );
      }).toList();
      List<BarChartGroupData> spotsZero = tournament.rounds
          .asMap()
          .entries
          .map(
            (entry) => BarChartGroupData(
              x: entry.key + 1,
              barRods: [
                BarChartRodData(
                  toY: 0,
                  rodStackItems: [
                    BarChartRodStackItem(
                      0,
                      0,
                      Theme.of(ctx).colorScheme.surfaceBright,
                    ),
                    BarChartRodStackItem(
                      0,
                      0,
                      Theme.of(ctx).colorScheme.surfaceBright,
                    ),
                    BarChartRodStackItem(
                      0,
                      0,
                      Theme.of(ctx).colorScheme.surfaceDim,
                    ),
                  ],
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  width: 20,
                ),
              ],
            ),
          )
          .toList();

      final pieChartData = List.generate(6, (i) {
        final isTouched = pieChartTouchIndex == i;
        final radius = isTouched ? 60.0 : 50.0;
        return switch (i) {
          0 => PieChartSectionData(
            value: totalWinsWhite,
            title: 'White wins:\n${totalWinsWhite.toInt()}',
            color: whiteColor,
            radius: radius,
            borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
          ),
          1 => PieChartSectionData(
            value: totalDraws,
            title: 'Draws:\n${totalDraws.toInt()}',
            color: drawColor,
            radius: radius,
            borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
          ),
          2 => PieChartSectionData(
            value: totalWinsBlack,
            title: 'Black wins:\n${totalWinsBlack.toInt()}',
            color: blackColor,
            radius: radius,
            borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
          ),
          3 => PieChartSectionData(
            value: pairingByes.toDouble(),
            showTitle: false,
            color: byePairingColor,
            radius: radius,
            borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
          ),
          4 => PieChartSectionData(
            value: requestedByes.toDouble(),
            showTitle: false,
            color: byeRequestedColor,
            radius: radius,
            borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
          ),
          5 => PieChartSectionData(
            value: missingOpponents.toDouble(),
            showTitle: false,
            color: missingOppColor,
            radius: radius,
            borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
          ),
          _ => throw StateError('Invalid'),
        };
      });

      final pieChartDataZeros = List.generate(
        6,
        (i) => PieChartSectionData(
          value: 1,
          color: whiteColor,
          showTitle: false,
          radius: 50,
          borderSide: BorderSide(color: Theme.of(ctx).colorScheme.outline),
        ),
      );

      final yAxisLabelWidth = 20.0;
      final dialogWidth = MediaQuery.sizeOf(ctx).width;

      return Column(
        spacing: 5,
        children: [
          Text('Rounds Results:', style: Theme.of(ctx).textTheme.titleMedium),
          SizedBox(
            height: 30.0 * tournament.rounds.length,
            width: dialogWidth - yAxisLabelWidth - 80,
            child: BarChart(
              BarChartData(
                rotationQuarterTurns: 1,
                alignment: BarChartAlignment.center,
                barTouchData: BarTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideVertically: true,
                    getTooltipColor: (touchedSpot) =>
                        Theme.of(ctx).colorScheme.surfaceTint.withAlpha(200),
                    tooltipHorizontalAlignment: .center,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      int winsWhite = rod.rodStackItems[0].toY.toInt();
                      int draws = rod.rodStackItems[1].toY.toInt() - winsWhite;
                      int winsBlack =
                          rod.rodStackItems[2].toY.toInt() - winsWhite - draws;
                      return BarTooltipItem(
                        textAlign: .left,
                        'Round ${group.x}',
                        Theme.of(ctx).textTheme.titleLarge!.copyWith(
                          color: Theme.of(ctx).colorScheme.onInverseSurface,
                        ),
                        children: [
                          TextSpan(
                            text:
                                '\n$winsWhite white wins (${(winsWhite * 100 / rod.toY).round()}%)',
                            style: Theme.of(ctx).textTheme.titleMedium!
                                .copyWith(
                                  color: Theme.of(ctx)
                                      .colorScheme
                                      .onInverseSurface,
                                ),
                          ),
                          TextSpan(
                            text:
                                '\n$draws draws (${(draws * 100 / rod.toY).round()}%)',
                            style: Theme.of(ctx).textTheme.titleMedium!
                                .copyWith(
                                  color: Theme.of(ctx)
                                      .colorScheme
                                      .onInverseSurface,
                                ),
                          ),
                          TextSpan(
                            text:
                                '\n$winsBlack black wins (${(winsBlack * 100 / rod.toY).round()}%)',
                            style: Theme.of(ctx).textTheme.titleMedium!
                                .copyWith(
                                  color: Theme.of(ctx)
                                      .colorScheme
                                      .onInverseSurface,
                                ),
                          ),
                          if (winsWhite + winsBlack + draws < maxGames)
                            TextSpan(
                              text:
                                  '\n${maxGames - winsWhite - draws - winsBlack} unplayed games',
                              style: Theme.of(ctx).textTheme.titleMedium!
                                  .copyWith(
                                    color: Theme.of(ctx)
                                        .colorScheme
                                        .onInverseSurface,
                                  ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          value.toInt().toString(),
                          style: Theme.of(ctx).textTheme.titleMedium!.copyWith(
                            color: Theme.of(ctx).colorScheme.tertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      interval: maxGames.toDouble(),
                      showTitles: true,
                      getTitlesWidget: topTitles,
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: maxGames / 2.0,
                      color: Theme.of(ctx).colorScheme.secondary,
                      dashArray: const [4, 4],
                      strokeWidth: 0.5,
                    ),
                  ],
                ),
                gridData: FlGridData(show: true, verticalInterval: 1.0),
                minY: 0,
                maxY: maxGames.toDouble(),
                borderData: FlBorderData(show: false),
                barGroups: triggerAnimation ? spots : spotsZero,
              ),
              curve: Curves.easeIn,
              duration: Duration(milliseconds: animationDuration),
            ),
          ),
          SizedBox(height: 30),
          Text('Total Results:', style: Theme.of(ctx).textTheme.titleMedium),
          Wrap(
            children: [
              SizedBox(
                height: 200,
                width: 200,
                child: PieChart(
                  PieChartData(
                    borderData: FlBorderData(show: false),
                    pieTouchData: PieTouchData(
                      enabled: true,
                      longPressDuration: Duration(milliseconds: 0),
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setDialogState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            pieChartTouchIndex = -1;
                            return;
                          }
                          pieChartTouchIndex = pieTouchResponse
                              .touchedSection!
                              .touchedSectionIndex;
                        });
                      },
                    ),
                    sectionsSpace: 0,
                    centerSpaceRadius: 40,
                    sections: triggerAnimation
                        ? pieChartData
                        : pieChartDataZeros,
                  ),
                  curve: Curves.easeIn,
                  duration: Duration(milliseconds: animationDuration),
                ),
              ),
              Column(
                mainAxisSize: .min,
                crossAxisAlignment: .start,
                children: [
                  if (missingOpponents > 0)
                    getLegendItem(
                      'Missing Opponents: $missingOpponents',
                      missingOppColor,
                      ctx,
                    ),
                  if (pairingByes > 0)
                    getLegendItem(
                      'Pairing byes: $pairingByes',
                      byePairingColor,
                      ctx,
                    ),
                  if (requestedByes > 0)
                    getLegendItem(
                      'Requested byes: $requestedByes',
                      byeRequestedColor,
                      ctx,
                    ),
                ],
              ),
            ],
          ),
          if (numberHighlights > 0) ...[
            SizedBox(height: 30),
            Text('Highlights:', style: Theme.of(ctx).textTheme.titleMedium),
            if (playerInvincibles.isNotEmpty)
              getHighlightBubble(
                highlightIndex++ % 2 == 0,
                Wrap(
                  spacing: 5,
                  runSpacing: 2,
                  children: playerInvincibles
                      .map((p) => PlayerBadge(p))
                      .toList(),
                ),
                'The Invincible${playerInvincibles.length > 1 ? 's' : ''}',
                '${playerInvincibles.length > 1 ? 'These players' : 'This player'} did not lose a single game:',
                'assets/hero.png',
                ctx,
              ),
            if (encountersBeatFirst.isNotEmpty)
              getHighlightBubble(
                highlightIndex++ % 2 == 0,
                Wrap(
                  children: encountersBeatFirst
                      .map(
                        (e) => e.playerIdW == playerIdWinner
                            ? e.playerIdB
                            : e.playerIdW,
                      )
                      .map((id) => tournament.players[id])
                      .map((p) => PlayerBadge(p))
                      .toList(),
                ),
                'The Champion Beater${playerInvincibles.length > 1 ? 's' : ''}',
                '${playerInvincibles.length > 1 ? 'These players' : 'This player'} managed to beat the tournament winner:',
                'assets/victory.png',
                ctx,
              ),
            if (upsetPlayers.isNotEmpty)
              getHighlightBubble(
                highlightIndex++ % 2 == 0,
                Column(
                  children: upsetPlayers
                      .asMap()
                      .entries
                      .map(
                        (entry) => WidgetWithText(
                          widget: PlayerBadge(entry.value),
                          'beat his/her by ${upsetOpponents[entry.key].rating - upsetPlayers[entry.key].rating} higher rated opponent ${upsetOpponents[entry.key].name} in round ${upsetRounds[entry.key]}.',
                        ),
                      )
                      .toList(),
                ),
                'David vs. Goliath',
                '${playerInvincibles.length > 1 ? 'These players' : 'This player'} played a remarkable game:',
                'assets/david.png',
                ctx,
              ),
          ],
        ],
      );
    },
  );
}

class PlayerBadge extends StatelessWidget {
  final Player player;

  const PlayerBadge(this.player, {super.key});

  @override
  Widget build(BuildContext context) => MyBadge(
    icon: Icon(
      Icons.person,
      size: 16,
      color: Theme.of(context).colorScheme.secondary,
      applyTextScaling: true,
    ),
    player.name,
  );
}
