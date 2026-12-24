import 'package:js_flutter/components/badge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/data/player_ratings.dart';
import 'package:swiss_tournament/data/tiebreak.dart';

import 'first_round_pairing.dart';
import 'player.dart';
import 'round.dart';

enum TournamentType {
  swiss('Swiss'),
  roundRobin('Round Robin');

  const TournamentType(this.longName);

  final String longName;
}

class TournamentSettings {
  static const DEFAULT_TB1 = Tiebreak.buchholz26;
  static const DEFAULT_TB2 = Tiebreak.soberg26;
  static const DEFAULT_FRP = FirstRoundPairing.random;
  static const DEFAULT_BAKU = 0;
  static const DEFAULT_BYE_COUNT = 0;

  Tiebreak tb1;
  Tiebreak tb2;
  FirstRoundPairing firstRoundPairing;
  int baku;
  int bye;

  TournamentSettings({
    this.tb1 = DEFAULT_TB1,
    this.tb2 = DEFAULT_TB2,
    this.firstRoundPairing = DEFAULT_FRP,
    this.baku = DEFAULT_BAKU,
    this.bye = DEFAULT_BYE_COUNT,
  });

  Map<String, dynamic> toJson() => {
    'tb1': tb1.name,
    'tb2': tb2.name,
    if (firstRoundPairing != DEFAULT_FRP) 'frp': firstRoundPairing.name,
    if (baku != DEFAULT_BAKU) 'baku': baku,
    if (bye != DEFAULT_BYE_COUNT) 'bye': bye,
  };

  factory TournamentSettings.fromJson(Map<String, dynamic> json) {
    return TournamentSettings(
      tb1: json['tb1'] != null
          ? Tiebreak.values.firstWhere((t) => t.name == json['tb1'])
          : DEFAULT_TB1,
      tb2: json['tb2'] != null
          ? Tiebreak.values.firstWhere((t) => t.name == json['tb2'])
          : DEFAULT_TB2,
      firstRoundPairing: json['frp'] != null
          ? FirstRoundPairing.values.firstWhere((e) => e.name == json['frp'])
          : DEFAULT_FRP,
      baku: json['baku'] ?? DEFAULT_BAKU,
      bye: json['bye'] ?? DEFAULT_BYE_COUNT,
    );
  }
}

class Tournament {
  int? id;
  String title;
  int numberOfRounds;
  final List<Player> players;
  final List<Round> rounds;
  DateTime createdAt;
  TournamentSettings settings;
  Function update;
  TournamentType type;

  Tournament({
    this.id,
    String? title,
    int? numberOfRounds,
    List<Player>? players,
    List<Round>? rounds,
    DateTime? createdAt,
    TournamentSettings? settings,
    TournamentType? type,
    Function? update,
  }) : title = title ?? '',
       numberOfRounds = numberOfRounds ?? 0,
       players = players ?? [],
       rounds = rounds ?? [],
       createdAt = createdAt ?? DateTime.now(),
       settings = settings ?? TournamentSettings(),
       type = type ?? .swiss,
       update = update ?? (() {});

  void addPlayer(Player player) {
    players.add(player);
    if (rounds.isEmpty) sortPlayers();
  }

  void sortPlayers() {
    players.sort((a, b) => b.rating.compareTo(a.rating));
  }

  bool isFinished() {
    return rounds.length == numberOfRounds && rounds.last.finishedAt != null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'numberOfRounds': numberOfRounds,
    'players': players.map((p) => p.toJson()).toList(),
    'rounds': rounds.map((r) => r.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'type': type.name,
    'settings': settings.toJson(),
  };

  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id'],
      title: json['title'],
      numberOfRounds: json['numberOfRounds'],
      players: (json['players'] as List<dynamic>?)
          ?.map((e) => Player.fromJson(e))
          .toList(),
      rounds: (json['rounds'] as List<dynamic>?)
          ?.map((e) => Round.fromJson(e))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      type: json['type'] != null
          ? TournamentType.values.firstWhere((t) => t.name == json['type'])
          : .swiss,
      settings: json['settings'] != null
          ? TournamentSettings.fromJson(json['settings'])
          : TournamentSettings(),
    );
  }

  Widget getStateBadge(bool colored) {
    var state = 'not started';
    Icon? icon = Icon(null, applyTextScaling: true, size: 20);
    Color? background;
    if (rounds.isNotEmpty) {
      if (isFinished()) {
        state = 'finished (${rounds.length}/$numberOfRounds)';
        icon = Icon(
          Icons.check,
          applyTextScaling: true,
          color: Colors.green,
          size: 20,
        );
      } else {
        state = 'in Progress (${rounds.length}/$numberOfRounds)';
        background = colored ? Colors.greenAccent.withAlpha(50) : null;
        icon = Icon(
          Icons.change_circle,
          applyTextScaling: true,
          color: Colors.green.withAlpha(150),
          size: 20,
        );
      }
    }
    return MyBadge(state, icon: icon, background: background);
  }

  List<PlayerRatings> calculateRatings() {
    List<PlayerRatings> ratings = players
        .map((p) => PlayerRatings(player: p, playerId: players.indexOf(p)))
        .toList();
    PlayerRatings.calculateRanks(ratings, this);
    return ratings;
  }

  String getWinner() {
    if (!isFinished()) {
      return "";
    }
    final ratings = calculateRatings();
    return ratings.first.player.name;
  }
}
