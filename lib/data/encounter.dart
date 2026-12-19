class Encounter {
  final int playerIdW;
  final int playerIdB;
  String result;

  Encounter({
    required this.playerIdW,
    required this.playerIdB,
    this.result = '',
  });

  Map<String, dynamic> toJson() => {
    'w': playerIdW,
    'b': playerIdB,
    'result': result,
  };

  factory Encounter.fromJson(Map<String, dynamic> json) {
    return Encounter(
      playerIdW: json['w'],
      playerIdB: json['b'],
      result: json['result'],
    );
  }

  bool isBye() => ["+ -", "- +"].contains(result);

  String? getResult(int playerId) {
    if (playerIdW == playerId) {
      switch (result) {
        case '1-0':
          return '1';
        case '0-1':
          return '0';
        case '0.5-0.5':
          return '0.5';
        case '+ -':
          return '+';
        case '- +':
          return '-';
      }
    }
    if (playerIdB == playerId) {
      switch (result) {
        case '1-0':
          return '0';
        case '0-1':
          return '1';
        case '0.5-0.5':
          return '0.5';
        case '+ -':
          return '-';
        case '- +':
          return '+';
      }
    }
    return null;
  }
}
