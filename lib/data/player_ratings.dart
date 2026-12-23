import 'dart:math' as math;
import 'dart:math';

import 'package:js_flutter/icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/data/encounter.dart';
import 'package:swiss_tournament/data/player.dart';
import 'package:swiss_tournament/data/round.dart';
import 'package:swiss_tournament/data/tiebreak.dart';
import 'package:swiss_tournament/data/tournament.dart';

import '../utils/fide_utils.dart';

class PlayerRatings {
  final Player player;
  final int playerId;
  int? rank;
  int? wins;
  int? losses;
  int? draws;
  int? performance;
  double? points;
  double? tiebreak1;
  double? tiebreak2;
  String sharedPlace = "";

  PlayerRatings({required this.player, required this.playerId});

  void calculateRatings(Tournament t) {
    points = getPoints(t.rounds, playerId);
    switch (t.settings.tb1) {
      case .buchholz09:
      case .buchholz24:
      case .buchholz26:
        tiebreak1 = _getBuchholz(t.rounds, t.settings.tb1);
        break;
      case .soberg09:
      case .soberg24:
      case .soberg26:
        tiebreak1 = _getSoBerg(t.rounds, t.settings.tb1);
        break;
      case .direct:
      case .no:
        tiebreak1 = 0.0;
        break;
      case .wins:
        tiebreak1 = _getWins(t.rounds).toDouble();
        break;
    }
    switch (t.settings.tb2) {
      case .buchholz09:
      case .buchholz24:
      case .buchholz26:
        tiebreak2 = _getBuchholz(t.rounds, t.settings.tb2);
        break;
      case .soberg09:
      case .soberg24:
      case .soberg26:
        tiebreak2 = _getSoBerg(t.rounds, t.settings.tb2);
        break;
      case .direct:
      case .no:
        tiebreak2 = 0.0;
        break;
      case .wins:
        tiebreak2 = _getWins(t.rounds).toDouble();
        break;
    }
    wins = _getWins(t.rounds);
    losses = _getLosses(t.rounds);
    draws = _getDraws(t.rounds);
    //performance = _getPerformance2(t.rounds, t.players);
    performance = calcPerformance(t.rounds, t.players, playerId);
  }

  static double getPointsVirtualPlayer(
    double baseFromRealPlayer,
    int numFutureRounds,
    bool isPlayerMissing,
  ) {
    // virtual player
    double points = baseFromRealPlayer; // start with same points as real player
    points += (isPlayerMissing ? 1.0 : 0.0); // grant one "win"
    for (int r = 0; r < numFutureRounds; r++) {
      points += 0.5; // treat all other games as "draw"
    }
    return points;
  }

  static double getPoints(
    List<Round> rounds,
    int playerId, [
    int roundIndex = 99,
    bool treatForfeitAsDraw = false,
    bool treatForfeitAsDrawIfNotLastRound = false,
  ]) {
    double points = 0.0;

    // regular player
    for (int r = 0; r < rounds.length && r < roundIndex; r++) {
      Encounter? game = rounds[r].findByPlayer(playerId);
      bool playerOccurred = game != null;
      if (game != null) {
        if (game.getResult(playerId) == '-') {
          // player did not show up
          playerOccurred =
              treatForfeitAsDrawIfNotLastRound && r < rounds.length - 1;
        }
        if (["1", "+"].contains(game.getResult(playerId))) {
          // win
          points += (game.isBye() && treatForfeitAsDraw ? 0.5 : 1.0);
        } else if (game.getResult(playerId) == "0.5") {
          // draw (black)
          points += 0.5;
        }
      }

      if (!playerOccurred && treatForfeitAsDraw) {
        points += 0.5;
      }
      if (!playerOccurred &&
          treatForfeitAsDrawIfNotLastRound &&
          r < rounds.length - 1) {
        // check for withdraw (if not last round)
        bool isWithdraw = true;
        for (int fR = r + 1; fR < rounds.length; fR++) {
          if (rounds[fR].findByPlayer(playerId) != null) {
            isWithdraw = false;
            break;
          }
        }
        if (isWithdraw) {
          points += ((rounds.length - r) * 0.5);
          return points;
        }
      }
    }
    return points;
  }

  double _getAdjustedPoints(
    Tiebreak tb,
    int opponentsId,
    bool isUnplayedRound,
    List<Round> rounds,
    int roundIndex,
    bool isPlayerMissing,
  ) {
    if (opponentsId < 0 || isUnplayedRound) {
      switch (tb) {
        case .buchholz09:
        case .soberg09:
          // FIDE 2009: unplayed rounds -> virtual player
          return getPointsVirtualPlayer(
            getPoints(rounds, playerId, roundIndex),
            rounds.length - roundIndex - 1,
            isPlayerMissing,
          );
        case .buchholz24:
        case .soberg24:
          // FIDE 2024: unplayed rounds -> own final score
          return getPoints(rounds, playerId);
        case .buchholz26:
        case .soberg26:
        default:
          if (opponentsId < 0) {
            // FIDE 2026: unplayed rounds (bye) -> own final score, but limited
            double pts = getPoints(rounds, playerId);
            return pts > rounds.length / 2.0 ? rounds.length / 2.0 : pts;
          } else {
            // FIDE 2026: forfeit win/loss -> minimum from own score / opponents score
            double ownScore = getPoints(rounds, playerId);
            double oppScore = getPoints(rounds, opponentsId);
            return math.min(ownScore, oppScore);
          }
      }
    } else {
      switch (tb) {
        case .buchholz09:
        case .soberg09:
          return getPoints(rounds, opponentsId, 99, true, false);
        default:
          return getPoints(rounds, opponentsId, 99, false, true);
      }
    }
  }

  double _getBuchholz(List<Round> rounds, Tiebreak tb) {
    double buchholz = 0.0;
    for (int r = 0; r < rounds.length; r++) {
      Encounter? game = rounds[r].findByPlayer(playerId);
      if (game != null) {
        int opponentId = game.playerIdW == playerId
            ? game.playerIdB
            : game.playerIdW;
        buchholz += _getAdjustedPoints(
          tb,
          opponentId,
          game.isBye(),
          rounds,
          r,
          game.getResult(playerId) == '-',
        );
      } else {
        buchholz += _getAdjustedPoints(tb, -1, true, rounds, r, true);
      }
    }
    return buchholz;
  }

  double _getSoBerg(List<Round> rounds, Tiebreak tb) {
    double soBerg = 0.0;
    for (int r = 0; r < rounds.length; r++) {
      Encounter? game = rounds[r].findByPlayer(playerId);
      if (game != null) {
        int opponentId = game.playerIdW == playerId
            ? game.playerIdB
            : game.playerIdW;
        if (["1", "+"].contains(game.getResult(playerId))) {
          soBerg += _getAdjustedPoints(
            tb,
            opponentId,
            game.isBye(),
            rounds,
            r,
            false,
          );
        } else if (game.result == "0.5-0.5") {
          soBerg +=
              _getAdjustedPoints(
                tb,
                opponentId,
                game.isBye(),
                rounds,
                r,
                false,
              ) /
              2.0;
        }
      }
    }
    return soBerg;
  }

  int _countResults(List<Round> rounds, String result) {
    return rounds
        .map((r) => r.findByPlayer(playerId))
        .map((e) => e?.getResult(playerId) == result ? 1 : 0)
        .reduce((value, element) => value + element);
  }

  int _getWins(List<Round> rounds) => _countResults(rounds, '1');
  int _getLosses(List<Round> rounds) => _countResults(rounds, '0');
  int _getDraws(List<Round> rounds) => _countResults(rounds, '0.5');

  String get winsLossesString {
    String winsLosses = '';
    if (wins != null && losses != null) {
      winsLosses = (wins! - losses!).toString();
      if (wins! > losses!) winsLosses = '+$winsLosses';
      if (wins! == losses!) winsLosses = '±0';
    }
    return winsLosses;
  }

  int _getPerformance(List<Round> rounds, List<Player> players) {
    List<Player> opponentsWithRatings = [];
    int ratedWins = 0;
    int ratedLosses = 0;
    int ratedGames = 0;
    for (int r = 0; r < rounds.length; r++) {
      final encounter = rounds[r].findByPlayer(playerId);
      if (encounter != null) {
        int opponentId = encounter.playerIdW == playerId
            ? encounter.playerIdB
            : encounter.playerIdW;
        if (opponentId < 0 || players[opponentId].rating == 0) {
          continue;
        }
        opponentsWithRatings.add(players[opponentId]);
        if (encounter.getResult(playerId) == '1') {
          ratedWins++;
        } else if (encounter.getResult(playerId) == '0') {
          ratedLosses++;
        }
        ratedGames++;
      }
    }
    int sumOfRatings = opponentsWithRatings.fold(0, (x, p) => x + p.rating);
    int perf = ((sumOfRatings + 400 * (ratedWins - ratedLosses)) / ratedGames)
        .round();
    if (ratedWins == 0) {
      perf -= 400;
    } else if (ratedLosses == 0) {
      perf += 400;
    }
    return perf;
  }

  int _getPerformance2(List<Round> rounds, List<Player> players) {
    List<int> opponentsWithRatings = [];
    var ratedScore = 0.0;
    for (int r = 0; r < rounds.length; r++) {
      final encounter = rounds[r].findByPlayer(playerId);
      if (encounter != null) {
        int opponentId = encounter.playerIdW == playerId
            ? encounter.playerIdB
            : encounter.playerIdW;
        if (opponentId < 0 || players[opponentId].rating == 0) {
          continue;
        }
        opponentsWithRatings.add(players[opponentId].rating);
        if (encounter.getResult(playerId) == '1') {
          ratedScore += 1.0;
        } else if (encounter.result == "0.5-0.5") {
          ratedScore += 0.5;
        }
      }
    }

    expectedScore(opponentRatings, ownRating) => opponentRatings.fold(
      0.0,
      (x, y) =>
          x +
          1.0 /
              (1.0 + pow(10.0, (y.toDouble() - ownRating.toDouble()) / 400.0)),
    );

    var lo = 0.0;
    var hi = 4000.0;
    var mid = 0.0;
    while (hi - lo > 0.001) {
      mid = (lo + hi) / 2.0;
      if (expectedScore(opponentsWithRatings, mid) < ratedScore) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return mid.round();
  }

  static void calculateRanks(
    List<PlayerRatings> ratings,
    Tournament tournament,
  ) {
    int comparePlayersAndSetSharedPlace(PlayerRatings a, PlayerRatings b) {
      var comparePoints = b.points!.compareTo(a.points!);
      if (comparePoints != 0) {
        return comparePoints;
      }
      var compareTb1 = b.tiebreak1!.compareTo(a.tiebreak1!);
      if (compareTb1 != 0) {
        return compareTb1;
      }
      var compareTb2 = b.tiebreak2!.compareTo(a.tiebreak2!);
      if (compareTb2 != 0) {
        return compareTb2;
      }

      a.sharedPlace =
          a.points!.toString() +
          a.tiebreak1!.toString() +
          a.tiebreak2!.toString();
      b.sharedPlace = a.sharedPlace;
      return 0;
    }

    // calculate the tiebreaks (other than 'direct')
    for (int r = 0; r < ratings.length; r++) {
      ratings[r].calculateRatings(tournament);
    }

    // sort by tiebreaks (other than 'direct')
    ratings.sort(comparePlayersAndSetSharedPlace);

    // post-calculate 'direct' tiebreak
    if (tournament.settings.tb1 == Tiebreak.direct ||
        tournament.settings.tb2 == Tiebreak.direct) {
      for (int r = 0; r < ratings.length; r++) {
        if (ratings[r].sharedPlace.isNotEmpty) {
          final sharedPlaceInfo = ratings[r].sharedPlace;
          final playerId = ratings[r].playerId;
          var opponents = ratings
              .where((e) => e.sharedPlace == sharedPlaceInfo)
              .where((e) => e.playerId != playerId)
              .map((e) => e.playerId)
              .toList();
          var direct = 0.0;
          for (int i = 0; i < opponents.length; i++) {
            for (var round in tournament.rounds) {
              for (var encounter in round.encounters) {
                if (encounter.playerIdW == playerId &&
                    encounter.playerIdB == opponents[i]) {
                  if (["1-0", "+ -"].contains(encounter.result)) {
                    direct += 1.0;
                  } else if (encounter.result == "0.5-0.5") {
                    direct += 0.5;
                  }
                }
                if (encounter.playerIdB == playerId &&
                    encounter.playerIdW == opponents[i]) {
                  if (["0-1", "- +"].contains(encounter.result)) {
                    direct += 1.0;
                  } else if (encounter.result == "0.5-0.5") {
                    direct += 0.5;
                  }
                }
              }
            }
          }
          if (tournament.settings.tb1 == Tiebreak.direct) {
            ratings[r].tiebreak1 = direct;
          }
          if (tournament.settings.tb2 == Tiebreak.direct) {
            ratings[r].tiebreak2 = direct;
          }
        } else {
          if (tournament.settings.tb1 == Tiebreak.direct) {
            ratings[r].tiebreak1 = 0.0;
          }
          if (tournament.settings.tb2 == Tiebreak.direct) {
            ratings[r].tiebreak2 = 0.0;
          }
        }
      }

      // sort again, this time 'direct' tiebreaks are set
      ratings.sort(comparePlayersAndSetSharedPlace);
    }

    // update rank according to the current order
    for (int r = 0; r < ratings.length; r++) {
      if (ratings[r].rank == null) {
        ratings[r].rank = r + 1;
      }
      if (ratings[r].sharedPlace.isNotEmpty) {
        final sharedPlaceInfo = ratings[r].sharedPlace;
        for (int i = r + 1; i < ratings.length; i++) {
          if (ratings[i].sharedPlace == sharedPlaceInfo) {
            ratings[i].rank = ratings[r].rank;
          } else {
            break;
          }
        }
      }
    }
  }

  Widget getPerformanceWidget(BuildContext ctx) {
    return Row(
      mainAxisSize: .min,
      children: [
        if (player.rating > 0 && performance! > 0)
          getArrow(player.rating - performance! < 0 ? .good : .bad, ctx),
        Text(performance == 0 ? '-' : performance.toString()),
      ],
    );
  }
}
