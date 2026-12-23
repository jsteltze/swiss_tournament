import 'package:swiss_tournament/data/encounter.dart';
import 'package:swiss_tournament/data/player.dart';
import 'package:swiss_tournament/data/player_ratings.dart';
import 'package:swiss_tournament/data/round.dart';
import 'package:swiss_tournament/data/tiebreak.dart';
import 'package:swiss_tournament/data/tournament.dart';
import 'package:swiss_tournament/utils/fide_utils.dart';
import 'package:test/test.dart';

void main() {
  group('PlayerRatings Tests 1 (Buchholz09)', () {
    // https://www.schachfreunde-ricklingen.de/speed/Speed%202019%20-%202020/Turnier%202/
    final p0 = Player(name: 'TWL', rating: 1836);
    final p1 = Player(name: 'TS', rating: 1786);
    final p2 = Player(name: 'BS', rating: 1775);
    final p3 = Player(name: 'DB', rating: 1559);
    final p4 = Player(name: 'TH', rating: 1513);
    final p5 = Player(name: 'RP', rating: 1498);
    final p6 = Player(name: 'PD', rating: 1479);
    final p7 = Player(name: 'JV', rating: 1322);
    final p8 = Player(name: 'CJ', rating: 1217);
    final players = [p0, p1, p2, p3, p4, p5, p6, p7, p8];

    final rounds = [
      Round(
        encounters: [
          Encounter(playerIdW: 0, playerIdB: 4, result: '1-0'),
          Encounter(playerIdW: 5, playerIdB: 1, result: '0-1'),
          Encounter(playerIdW: 2, playerIdB: 6, result: '1-0'),
          Encounter(playerIdW: 7, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 8, playerIdB: -1, result: '+ -'),
        ],
      ),
      Round(
        encounters: [
          Encounter(playerIdW: 3, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 1, playerIdB: 8, result: '1-0'),
          Encounter(playerIdW: 4, playerIdB: 2, result: '0-1'),
          Encounter(playerIdW: 6, playerIdB: 5, result: '1-0'),
          Encounter(playerIdW: 7, playerIdB: -1, result: '+ -'),
        ],
      ),
      Round(
        encounters: [
          Encounter(playerIdW: 2, playerIdB: 1, result: '0-1'),
          Encounter(playerIdW: 0, playerIdB: 6, result: '1-0'),
          Encounter(playerIdW: 8, playerIdB: 7, result: '0-1'),
          Encounter(playerIdW: 5, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 4, playerIdB: -1, result: '+ -'),
        ],
      ),
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 3, playerIdB: 2, result: '0-1'),
          Encounter(playerIdW: 7, playerIdB: 4, result: '0-1'),
          Encounter(playerIdW: 6, playerIdB: 8, result: '0.5-0.5'),
          Encounter(playerIdW: 5, playerIdB: -1, result: '+ -'),
        ],
      ),
      Round(
        encounters: [
          Encounter(playerIdW: 0, playerIdB: 2, result: '1-0'),
          Encounter(playerIdW: 1, playerIdB: 7, result: '1-0'),
          Encounter(playerIdW: 4, playerIdB: 3, result: '0.5-0.5'),
          Encounter(playerIdW: 8, playerIdB: 5, result: '1-0'),
          Encounter(playerIdW: 6, playerIdB: -1, result: '+ -'),
        ],
      ),
    ];

    test('calculateRatings', () {
      final expected = [
        [5.0, 5, 0, 0, 13.5, 13.5],
        [4.0, 4, 0, 1, 12.0, 7.0],
        [3.0, 3, 0, 2, 15.5, 6.5],
        [2.5, 2, 1, 2, 12.0, 3.0],
        [2.5, 1, 1, 2, 13.0, 3.75],
        [1.0, 0, 0, 4, 11.0, 0.5],
        [2.5, 1, 1, 2, 12.0, 3.0],
        [2.0, 1, 0, 3, 12.0, 3.5],
        [2.5, 1, 1, 2, 10.0, 3.5],
      ];

      Tournament t = Tournament(
        players: players,
        rounds: rounds,
        title: 'Test',
        numberOfRounds: 5,
      );
      t.settings.tb1 = Tiebreak.buchholz09;
      t.settings.tb2 = Tiebreak.soberg09;

      for (int p = 0; p < players.length; p++) {
        final ratings = PlayerRatings(player: players[p], playerId: p);
        ratings.calculateRatings(t);
        expect(ratings.points, expected[p][0]);
        expect(ratings.wins, expected[p][1]);
        expect(ratings.losses, expected[p][3]);
        expect(ratings.draws, expected[p][2]);
        expect(ratings.tiebreak1, expected[p][4]);
        expect(ratings.tiebreak2, expected[p][5]);
      }
    });
  });

  group('PlayerRatings Tests 2 (Buchholz09)', () {
    // https://sk-fortuna-leipzig.de/agm/2020/endstand.htm
    final p0 = Player(name: 'VE', rating: 2468);
    final p1 = Player(name: 'SB', rating: 2361);
    final p2 = Player(name: 'FL', rating: 2339);
    final p3 = Player(name: 'GS', rating: 2336);
    final p4 = Player(name: 'FF', rating: 2300);
    final p5 = Player(name: 'CW', rating: 2285);
    final p6 = Player(name: 'RJ', rating: 2247);
    final p7 = Player(name: 'SW', rating: 2240);
    final p8 = Player(name: 'GH', rating: 2196);
    final p9 = Player(name: 'FP', rating: 2160);
    final p10 = Player(name: 'FS', rating: 2156);
    final p11 = Player(name: 'TS', rating: 2114);
    final p12 = Player(name: 'AP', rating: 2110);
    final p13 = Player(name: 'EF', rating: 2106);
    final p14 = Player(name: 'DD', rating: 2100);
    final p15 = Player(name: 'GH', rating: 2099);
    final p16 = Player(name: 'AZ', rating: 2067);
    final p17 = Player(name: 'HZ', rating: 2045);
    final p18 = Player(name: 'MA', rating: 2042);
    final p19 = Player(name: 'MH', rating: 2027);
    final p20 = Player(name: 'NP', rating: 2023);
    final p21 = Player(name: 'MH', rating: 2010);
    final p22 = Player(name: 'TF', rating: 2009);
    final p23 = Player(name: 'JH', rating: 1979);
    final p24 = Player(name: 'JS', rating: 1970);
    final p25 = Player(name: 'KL', rating: 1968);
    final p26 = Player(name: 'KH', rating: 1960);
    final p27 = Player(name: 'SG', rating: 1956);
    final p28 = Player(name: 'LF', rating: 1929);
    final p29 = Player(name: 'HR', rating: 1922);
    final p30 = Player(name: 'SH', rating: 1900);
    final p31 = Player(name: 'DP', rating: 1899);
    final p32 = Player(name: 'RN', rating: 1854);
    final p33 = Player(name: 'DK', rating: 1831);
    final p34 = Player(name: 'TG', rating: 1821);
    final p35 = Player(name: 'AR', rating: 1812);
    final p36 = Player(name: 'TB', rating: 1809);
    final p37 = Player(name: 'JS', rating: 1808);
    final p38 = Player(name: 'WH', rating: 1794);
    final p39 = Player(name: 'TK', rating: 1789);
    final p40 = Player(name: 'GE', rating: 1784);
    final p41 = Player(name: 'RD', rating: 1757);
    final p42 = Player(name: 'PN', rating: 1745);
    final p43 = Player(name: 'LZ', rating: 1739);
    final p44 = Player(name: 'JV', rating: 1733);
    final p45 = Player(name: 'JP', rating: 1706);
    final p46 = Player(name: 'WH', rating: 1704);
    final p47 = Player(name: 'HD', rating: 1663);
    final p48 = Player(name: 'JR', rating: 1617);
    final p49 = Player(name: 'NE', rating: 1599);
    final p50 = Player(name: 'BT', rating: 1598);
    final p51 = Player(name: 'RD', rating: 1569);
    final p52 = Player(name: 'FB', rating: 1545);
    final p53 = Player(name: 'WA', rating: 1530);
    final p54 = Player(name: 'CB', rating: 1501);
    final p55 = Player(name: 'HL', rating: 1431);
    final p56 = Player(name: 'LR', rating: 1354);
    final p57 = Player(name: 'MW', rating: 1330);
    final p58 = Player(name: 'JT', rating: 1318);
    final p59 = Player(name: 'TK', rating: 1274);
    final p60 = Player(name: 'EE', rating: 1116);
    final p61 = Player(name: 'SL', rating: 1105);
    final p62 = Player(name: 'SM', rating: 965);
    final p63 = Player(name: 'BS');
    final p64 = Player(name: 'BM');
    final p65 = Player(name: 'KT');
    final p66 = Player(name: 'TP');
    final p67 = Player(name: 'SG');
    final p68 = Player(name: 'RG');
    final p69 = Player(name: 'FF');
    final players = [
      p0,
      p1,
      p2,
      p3,
      p4,
      p5,
      p6,
      p7,
      p8,
      p9,
      p10,
      p11,
      p12,
      p13,
      p14,
      p15,
      p16,
      p17,
      p18,
      p19,
      p20,
      p21,
      p22,
      p23,
      p24,
      p25,
      p26,
      p27,
      p28,
      p29,
      p30,
      p31,
      p32,
      p33,
      p34,
      p35,
      p36,
      p37,
      p38,
      p39,
      p40,
      p41,
      p42,
      p43,
      p44,
      p45,
      p46,
      p47,
      p48,
      p49,
      p50,
      p51,
      p52,
      p53,
      p54,
      p55,
      p56,
      p57,
      p58,
      p59,
      p60,
      p61,
      p62,
      p63,
      p64,
      p65,
      p66,
      p67,
      p68,
      p69,
    ];

    final rounds = [
      // Runde 1
      Round(
        encounters: [
          Encounter(playerIdW: 0, playerIdB: 35, result: '1-0'),
          Encounter(playerIdW: 36, playerIdB: 1, result: '0-1'),
          Encounter(playerIdW: 2, playerIdB: 37, result: '1-0'),
          Encounter(playerIdW: 38, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 4, playerIdB: 39, result: '1-0'),
          Encounter(playerIdW: 40, playerIdB: 5, result: '0-1'),
          Encounter(playerIdW: 6, playerIdB: 41, result: '1-0'),
          Encounter(playerIdW: 42, playerIdB: 7, result: '0-1'),
          Encounter(playerIdW: 8, playerIdB: 43, result: '1-0'),
          Encounter(playerIdW: 44, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 45, result: '1-0'),
          Encounter(playerIdW: 46, playerIdB: 11, result: '0-1'),
          Encounter(playerIdW: 12, playerIdB: 47, result: '1-0'),
          Encounter(playerIdW: 48, playerIdB: 13, result: '0-1'),
          Encounter(playerIdW: 14, playerIdB: 49, result: '1-0'),
          Encounter(playerIdW: 50, playerIdB: 15, result: '0-1'),
          Encounter(playerIdW: 16, playerIdB: 51, result: '1-0'),
          Encounter(playerIdW: 52, playerIdB: 17, result: '0-1'),
          Encounter(playerIdW: 18, playerIdB: 53, result: '1-0'),
          Encounter(playerIdW: 54, playerIdB: 19, result: '0-1'),
          Encounter(playerIdW: 20, playerIdB: 55, result: '1-0'),
          Encounter(playerIdW: 56, playerIdB: 21, result: '0-1'),
          Encounter(playerIdW: 22, playerIdB: 57, result: '1-0'),
          Encounter(playerIdW: 58, playerIdB: 23, result: '0-1'),
          Encounter(playerIdW: 24, playerIdB: 59, result: '1-0'),
          Encounter(playerIdW: 60, playerIdB: 25, result: '0-1'),
          Encounter(playerIdW: 26, playerIdB: 61, result: '1-0'),
          Encounter(playerIdW: 62, playerIdB: 27, result: '0-1'),
          Encounter(playerIdW: 28, playerIdB: 63, result: '1-0'),
          Encounter(playerIdW: 64, playerIdB: 29, result: '0.5-0.5'),
          Encounter(playerIdW: 30, playerIdB: 65, result: '1-0'),
          Encounter(playerIdW: 66, playerIdB: 31, result: '0-1'),
          Encounter(playerIdW: 32, playerIdB: 67, result: '1-0'),
          Encounter(playerIdW: 68, playerIdB: 33, result: '0.5-0.5'),
          Encounter(playerIdW: 34, playerIdB: 69, result: '1-0'),
        ],
      ),

      // Runde 2
      Round(
        encounters: [
          Encounter(playerIdW: 17, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 1, playerIdB: 18, result: '1-0'),
          Encounter(playerIdW: 19, playerIdB: 2, result: '0-1'),
          Encounter(playerIdW: 3, playerIdB: 20, result: '1-0'),
          Encounter(playerIdW: 21, playerIdB: 4, result: '1-0'),
          Encounter(playerIdW: 5, playerIdB: 22, result: '1-0'),
          Encounter(playerIdW: 23, playerIdB: 6, result: '0-1'),
          Encounter(playerIdW: 7, playerIdB: 24, result: '1-0'),
          Encounter(playerIdW: 25, playerIdB: 8, result: '0-1'),
          Encounter(playerIdW: 26, playerIdB: 10, result: '0-1'),
          Encounter(playerIdW: 11, playerIdB: 28, result: '1-0'),
          Encounter(playerIdW: 27, playerIdB: 12, result: '0-1'),
          Encounter(playerIdW: 13, playerIdB: 30, result: '1-0'),
          Encounter(playerIdW: 31, playerIdB: 14, result: '0-1'),
          Encounter(playerIdW: 15, playerIdB: 32, result: '1-0'),
          Encounter(playerIdW: 34, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 9, playerIdB: 64, result: '1-0'),
          Encounter(playerIdW: 29, playerIdB: 68, result: '0-1'),
          Encounter(playerIdW: 33, playerIdB: 44, result: '0.5-0.5'),
          Encounter(playerIdW: 35, playerIdB: 52, result: '1-0'),
          Encounter(playerIdW: 53, playerIdB: 36, result: '0-1'),
          Encounter(playerIdW: 37, playerIdB: 54, result: '0.5-0.5'),
          Encounter(playerIdW: 55, playerIdB: 38, result: '0-1'),
          Encounter(playerIdW: 39, playerIdB: 56, result: '1-0'),
          Encounter(playerIdW: 57, playerIdB: 40, result: '0-1'),
          Encounter(playerIdW: 41, playerIdB: 58, result: '1-0'),
          Encounter(playerIdW: 59, playerIdB: 42, result: '0-1'),
          Encounter(playerIdW: 43, playerIdB: 60, result: '1-0'),
          Encounter(playerIdW: 45, playerIdB: 61, result: '1-0'),
          Encounter(playerIdW: 63, playerIdB: 46, result: '0-1'),
          Encounter(playerIdW: 47, playerIdB: 62, result: '0.5-0.5'),
          Encounter(playerIdW: 65, playerIdB: 48, result: '0-1'),
          Encounter(playerIdW: 49, playerIdB: 66, result: '1-0'),
          Encounter(playerIdW: 67, playerIdB: 50, result: '0-1'),
          Encounter(playerIdW: 51, playerIdB: 69, result: '0.5-0.5'),
        ],
      ),

      // Runde 3
      Round(
        encounters: [
          Encounter(playerIdW: 0, playerIdB: 11, result: '1-0'),
          Encounter(playerIdW: 8, playerIdB: 1, result: '0.5-0.5'),
          Encounter(playerIdW: 2, playerIdB: 13, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 3, result: '0.5-0.5'),
          Encounter(playerIdW: 12, playerIdB: 5, result: '0-1'),
          Encounter(playerIdW: 6, playerIdB: 15, result: '0.5-0.5'),
          Encounter(playerIdW: 14, playerIdB: 7, result: '1-0'),
          Encounter(playerIdW: 16, playerIdB: 21, result: '1-0'),
          Encounter(playerIdW: 68, playerIdB: 9, result: '0-1'),
          Encounter(playerIdW: 4, playerIdB: 34, result: '0.5-0.5'),
          Encounter(playerIdW: 36, playerIdB: 17, result: '0-1'),
          Encounter(playerIdW: 18, playerIdB: 33, result: '1-0'),
          Encounter(playerIdW: 38, playerIdB: 19, result: '0-1'),
          Encounter(playerIdW: 20, playerIdB: 35, result: '1-0'),
          Encounter(playerIdW: 22, playerIdB: 39, result: '0-1'),
          Encounter(playerIdW: 40, playerIdB: 23, result: '0-1'),
          Encounter(playerIdW: 24, playerIdB: 41, result: '0-1'),
          Encounter(playerIdW: 42, playerIdB: 25, result: '0-1'),
          Encounter(playerIdW: 44, playerIdB: 26, result: '0-1'),
          Encounter(playerIdW: 46, playerIdB: 27, result: '1-0'),
          Encounter(playerIdW: 28, playerIdB: 43, result: '1-0'),
          Encounter(playerIdW: 30, playerIdB: 45, result: '1-0'),
          Encounter(playerIdW: 48, playerIdB: 31, result: '0-1'),
          Encounter(playerIdW: 32, playerIdB: 49, result: '1-0'),
          Encounter(playerIdW: 50, playerIdB: 29, result: '0-1'),
          Encounter(playerIdW: 62, playerIdB: 37, result: '0-1'),
          Encounter(playerIdW: 54, playerIdB: 47, result: '0.5-0.5'),
          Encounter(playerIdW: 64, playerIdB: 51, result: '1-0'),
          Encounter(playerIdW: 69, playerIdB: 53, result: '0-1'),
          Encounter(playerIdW: 52, playerIdB: 63, result: '0.5-0.5'),
          Encounter(playerIdW: 60, playerIdB: 55, result: '0-1'),
          Encounter(playerIdW: 56, playerIdB: 65, result: '1-0'),
          Encounter(playerIdW: 61, playerIdB: 57, result: '1-0'),
          Encounter(playerIdW: 58, playerIdB: 67, result: '1-0'),
          Encounter(playerIdW: 66, playerIdB: 59, result: '0-1'),
        ],
      ),

      // Runde 4
      Round(
        encounters: [
          Encounter(playerIdW: 5, playerIdB: 0, result: '0.5-0.5'),
          Encounter(playerIdW: 1, playerIdB: 14, result: '1-0'),
          Encounter(playerIdW: 9, playerIdB: 2, result: '0-1'),
          Encounter(playerIdW: 3, playerIdB: 16, result: '1-0'),
          Encounter(playerIdW: 13, playerIdB: 6, result: '0.5-0.5'),
          Encounter(playerIdW: 15, playerIdB: 8, result: '0.5-0.5'),
          Encounter(playerIdW: 7, playerIdB: 10, result: '1-0'),
          Encounter(playerIdW: 11, playerIdB: 26, result: '1-0'),
          Encounter(playerIdW: 31, playerIdB: 12, result: '0-1'),
          Encounter(playerIdW: 17, playerIdB: 28, result: '1-0'),
          Encounter(playerIdW: 39, playerIdB: 18, result: '1-0'),
          Encounter(playerIdW: 19, playerIdB: 30, result: '1-0'),
          Encounter(playerIdW: 41, playerIdB: 20, result: '0-1'),
          Encounter(playerIdW: 21, playerIdB: 32, result: '0.5-0.5'),
          Encounter(playerIdW: 23, playerIdB: 34, result: '1-0'),
          Encounter(playerIdW: 25, playerIdB: 46, result: '1-0'),
          Encounter(playerIdW: 29, playerIdB: 4, result: '0-1'),
          Encounter(playerIdW: 37, playerIdB: 64, result: '0-1'),
          Encounter(playerIdW: 22, playerIdB: 68, result: '1-0'),
          Encounter(playerIdW: 47, playerIdB: 24, result: '0-1'),
          Encounter(playerIdW: 27, playerIdB: 48, result: '1-0'),
          Encounter(playerIdW: 33, playerIdB: 50, result: '1-0'),
          Encounter(playerIdW: 35, playerIdB: 54, result: '1-0'),
          Encounter(playerIdW: 49, playerIdB: 36, result: '1-0'),
          Encounter(playerIdW: 53, playerIdB: 38, result: '0.5-0.5'),
          Encounter(playerIdW: 55, playerIdB: 40, result: '0-1'),
          Encounter(playerIdW: 61, playerIdB: 42, result: '1-0'),
          Encounter(playerIdW: 43, playerIdB: 56, result: '1-0'),
          Encounter(playerIdW: 59, playerIdB: 44, result: '0.5-0.5'),
          Encounter(playerIdW: 45, playerIdB: 58, result: '0-1'),
          Encounter(playerIdW: 51, playerIdB: 62, result: '0.5-0.5'),
          Encounter(playerIdW: 69, playerIdB: 52, result: '0.5-0.5'),
          Encounter(playerIdW: 63, playerIdB: 57, result: '0.5-0.5'),
          Encounter(playerIdW: 67, playerIdB: 60, result: '0-1'),
          Encounter(playerIdW: 65, playerIdB: 66, result: '0-1'),
        ],
      ),

      // Runde 5
      Round(
        encounters: [
          Encounter(playerIdW: 0, playerIdB: 3, result: '1-0'),
          Encounter(playerIdW: 2, playerIdB: 1, result: '0-1'),
          Encounter(playerIdW: 6, playerIdB: 5, result: '0.5-0.5'),
          Encounter(playerIdW: 15, playerIdB: 7, result: '0-1'),
          Encounter(playerIdW: 8, playerIdB: 17, result: '0.5-0.5'),
          Encounter(playerIdW: 19, playerIdB: 11, result: '1-0'),
          Encounter(playerIdW: 12, playerIdB: 23, result: '1-0'),
          Encounter(playerIdW: 20, playerIdB: 13, result: '0-1'),
          Encounter(playerIdW: 14, playerIdB: 25, result: '1-0'),
          Encounter(playerIdW: 10, playerIdB: 39, result: '1-0'),
          Encounter(playerIdW: 4, playerIdB: 16, result: '1-0'),
          Encounter(playerIdW: 32, playerIdB: 9, result: '0-1'),
          Encounter(playerIdW: 64, playerIdB: 21, result: '0.5-0.5'),
          Encounter(playerIdW: 18, playerIdB: 35, result: '1-0'),
          Encounter(playerIdW: 34, playerIdB: 22, result: '0-1'),
          Encounter(playerIdW: 24, playerIdB: 43, result: '1-0'),
          Encounter(playerIdW: 26, playerIdB: 41, result: '1-0'),
          Encounter(playerIdW: 40, playerIdB: 27, result: '0-1'),
          Encounter(playerIdW: 28, playerIdB: 49, result: '1-0'),
          Encounter(playerIdW: 30, playerIdB: 61, result: '1-0'),
          Encounter(playerIdW: 46, playerIdB: 31, result: '1-0'),
          Encounter(playerIdW: 58, playerIdB: 33, result: '0-1'),
          Encounter(playerIdW: 44, playerIdB: 29, result: '0-1'),
          Encounter(playerIdW: 68, playerIdB: 37, result: '1-0'),
          Encounter(playerIdW: 38, playerIdB: 59, result: '0-1'),
          Encounter(playerIdW: 42, playerIdB: 53, result: '0-1'),
          Encounter(playerIdW: 36, playerIdB: 54, result: '1-0'),
          Encounter(playerIdW: 56, playerIdB: 45, result: '0-1'),
          Encounter(playerIdW: 60, playerIdB: 47, result: '0-1'),
          Encounter(playerIdW: 48, playerIdB: 63, result: '1-0'),
          Encounter(playerIdW: 50, playerIdB: 69, result: '1-0'),
          Encounter(playerIdW: 66, playerIdB: 51, result: '0-1'),
          Encounter(playerIdW: 52, playerIdB: 55, result: '0-1'),
          Encounter(playerIdW: 57, playerIdB: 62, result: '1-0'),
          Encounter(playerIdW: 67, playerIdB: 65, result: '1-0'),
        ],
      ),

      // Runde 6
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 0, result: '0.5-0.5'),
          Encounter(playerIdW: 5, playerIdB: 14, result: '0.5-0.5'),
          Encounter(playerIdW: 7, playerIdB: 19, result: '0.5-0.5'),
          Encounter(playerIdW: 13, playerIdB: 12, result: '0-1'),
          Encounter(playerIdW: 10, playerIdB: 2, result: '0-1'),
          Encounter(playerIdW: 3, playerIdB: 8, result: '1-0'),
          Encounter(playerIdW: 9, playerIdB: 4, result: '0.5-0.5'),
          Encounter(playerIdW: 17, playerIdB: 6, result: '0.5-0.5'),
          Encounter(playerIdW: 11, playerIdB: 30, result: '1-0'),
          Encounter(playerIdW: 25, playerIdB: 15, result: '0.5-0.5'),
          Encounter(playerIdW: 26, playerIdB: 18, result: '0.5-0.5'),
          Encounter(playerIdW: 27, playerIdB: 20, result: '1-0'),
          Encounter(playerIdW: 21, playerIdB: 28, result: '1-0'),
          Encounter(playerIdW: 33, playerIdB: 22, result: '0-1'),
          Encounter(playerIdW: 23, playerIdB: 46, result: '1-0'),
          Encounter(playerIdW: 39, playerIdB: 24, result: '0-1'),
          Encounter(playerIdW: 16, playerIdB: 64, result: '1-0'),
          Encounter(playerIdW: 29, playerIdB: 32, result: '1-0'),
          Encounter(playerIdW: 53, playerIdB: 68, result: '0-1'),
          Encounter(playerIdW: 59, playerIdB: 31, result: '0-1'),
          Encounter(playerIdW: 47, playerIdB: 34, result: '0-1'),
          Encounter(playerIdW: 35, playerIdB: 48, result: '1-0'),
          Encounter(playerIdW: 51, playerIdB: 36, result: '0.5-0.5'),
          Encounter(playerIdW: 49, playerIdB: 40, result: '0.5-0.5'),
          Encounter(playerIdW: 41, playerIdB: 50, result: '1-0'),
          Encounter(playerIdW: 43, playerIdB: 58, result: '1-0'),
          Encounter(playerIdW: 45, playerIdB: 55, result: '1-0'),
          Encounter(playerIdW: 61, playerIdB: 38, result: '0-1'),
          Encounter(playerIdW: 37, playerIdB: 44, result: '0.5-0.5'),
          Encounter(playerIdW: 57, playerIdB: 52, result: '0-1'),
          Encounter(playerIdW: 63, playerIdB: 42, result: '0-1'),
          Encounter(playerIdW: 54, playerIdB: 66, result: '1-0'),
          Encounter(playerIdW: 69, playerIdB: 56, result: '1-0'),
          Encounter(playerIdW: 62, playerIdB: 67, result: '0-1'),
          Encounter(playerIdW: 65, playerIdB: 60, result: '1-0'),
        ],
      ),

      // Runde 7
      Round(
        encounters: [
          Encounter(playerIdW: 12, playerIdB: 1, result: '0-1'),
          Encounter(playerIdW: 0, playerIdB: 7, result: '1-0'),
          Encounter(playerIdW: 2, playerIdB: 5, result: '0-1'),
          Encounter(playerIdW: 14, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 19, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 4, playerIdB: 23, result: '1-0'),
          Encounter(playerIdW: 6, playerIdB: 21, result: '1-0'),
          Encounter(playerIdW: 22, playerIdB: 11, result: '1-0'),
          Encounter(playerIdW: 24, playerIdB: 13, result: '0-1'),
          Encounter(playerIdW: 27, playerIdB: 17, result: '0-1'),
          Encounter(playerIdW: 8, playerIdB: 26, result: '- +'),
          Encounter(playerIdW: 18, playerIdB: 10, result: '+ -'),
          Encounter(playerIdW: 15, playerIdB: 29, result: '1-0'),
          Encounter(playerIdW: 68, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 20, playerIdB: 25, result: '0-1'),
          Encounter(playerIdW: 28, playerIdB: 39, result: '1-0'),
          Encounter(playerIdW: 30, playerIdB: 41, result: '1-0'),
          Encounter(playerIdW: 31, playerIdB: 43, result: '0-1'),
          Encounter(playerIdW: 46, playerIdB: 33, result: '0-1'),
          Encounter(playerIdW: 34, playerIdB: 45, result: '1-0'),
          Encounter(playerIdW: 64, playerIdB: 35, result: '1-0'),
          Encounter(playerIdW: 32, playerIdB: 51, result: '0.5-0.5'),
          Encounter(playerIdW: 36, playerIdB: 59, result: '1-0'),
          Encounter(playerIdW: 38, playerIdB: 49, result: '1-0'),
          Encounter(playerIdW: 40, playerIdB: 53, result: '1-0'),
          Encounter(playerIdW: 52, playerIdB: 37, result: '- +'),
          Encounter(playerIdW: 42, playerIdB: 54, result: '0.5-0.5'),
          Encounter(playerIdW: 55, playerIdB: 44, result: '0-1'),
          Encounter(playerIdW: 58, playerIdB: 47, result: '0-1'),
          Encounter(playerIdW: 48, playerIdB: 69, result: '1-0'),
          Encounter(playerIdW: 50, playerIdB: 61, result: '0-1'),
          Encounter(playerIdW: 67, playerIdB: 57, result: '0-1'),
          Encounter(playerIdW: 56, playerIdB: 63, result: '0-1'),
          Encounter(playerIdW: 60, playerIdB: 66, result: '1-0'),
          Encounter(playerIdW: 62, playerIdB: 65, result: '0-1'),
        ],
      ),
    ];

    test('calculateRatings', () {
      final expected = [
        // p0 - p9
        [6.0, 5, 2, 0, 33.5, 27.75, 2479],
        [6.0, 5, 2, 0, 31.5, 26.50, 2461],
        [4.5, 4, 1, 2, 32.5, 18.50, 2231],
        [5.5, 5, 1, 1, 29.0, 21.00, 2344],
        [5.0, 4, 2, 1, 27.0, 18.75, 2122],
        [5.5, 4, 3, 0, 33.5, 25.75, 2381],
        [5.0, 3, 4, 0, 31.0, 21.00, 2198],
        [4.5, 4, 1, 2, 30.5, 17.50, 2182],
        [3.5, 2, 3, 1, 34.0, 16.25, 2072],
        [4.5, 3, 3, 1, 28.5, 17.50, 2050],

        // p10 - p19
        [3.5, 3, 1, 2, 29.0, 12.75, 2058],
        [4.0, 4, 0, 3, 31.0, 15.00, 2049],
        [5.0, 5, 0, 2, 30.5, 19.00, 2193],
        [5.0, 4, 2, 1, 28.5, 18.75, 2187],
        [4.5, 4, 1, 2, 31.5, 17.25, 2200],
        [4.5, 3, 3, 1, 26.5, 15.25, 2105],
        [4.0, 3, 2, 2, 29.5, 15.00, 2007],
        [5.0, 4, 2, 1, 29.0, 18.50, 2179],
        [4.5, 3, 1, 2, 26.0, 15.00, 1919],
        [5.0, 4, 2, 1, 27.5, 18.50, 2164],

        // p20 - p29
        [3.0, 3, 0, 4, 27.0, 8.00, 1859],
        [4.0, 3, 2, 2, 26.0, 13.50, 2015],
        [5.0, 5, 0, 2, 27.0, 18.50, 1986],
        [4.0, 4, 0, 3, 27.5, 12.50, 1947],
        [4.0, 4, 0, 3, 25.0, 12.50, 1845],
        [4.5, 4, 1, 2, 23.5, 12.75, 1956],
        [4.5, 3, 1, 2, 24.5, 14.50, 1871],
        [4.0, 4, 0, 3, 23.5, 10.50, 1799],
        [4.0, 4, 0, 3, 24.5, 11.50, 1882],
        [3.5, 3, 1, 3, 25.5, 10.00, 1988],

        // p30 - p39
        [4.0, 4, 0, 3, 25.0, 11.00, 1802],
        [3.0, 3, 0, 4, 23.0, 6.50, 1632],
        [3.0, 2, 2, 3, 24.0, 8.00, 1768],
        [4.0, 3, 2, 2, 23.0, 10.50, 1791],
        [4.0, 3, 2, 2, 26.0, 12.50, 1954],
        [3.0, 3, 0, 4, 25.0, 8.00, 1866],
        [3.5, 3, 1, 3, 24.0, 9.00, 1697],
        [3.0, 1, 2, 3, 21.0, 5.75, 1544],
        [3.5, 3, 1, 3, 23.0, 8.75, 1614],
        [3.0, 3, 0, 4, 27.0, 10.00, 1915],

        // p40 - p49
        [3.5, 3, 1, 3, 23.0, 8.25, 1730],
        [3.0, 3, 0, 4, 24.0, 8.00, 1809],
        [2.5, 2, 1, 4, 21.5, 5.75, 1410],
        [4.0, 4, 0, 3, 20.0, 8.00, 1733],
        [3.0, 1, 4, 2, 23.0, 8.75, 1719],
        [3.0, 3, 0, 4, 20.0, 6.00, 1533],
        [3.0, 3, 0, 4, 25.5, 9.00, 1832],
        [3.0, 2, 2, 3, 20.5, 5.75, 1493],
        [3.0, 3, 0, 4, 21.0, 6.00, 1143],
        [2.5, 2, 1, 4, 23.0, 6.25, 1685],

        // p50 - p59
        [2.0, 2, 0, 5, 22.0, 4.00, 942],
        [3.0, 1, 4, 2, 18.5, 5.75, 1586],
        [2.0, 1, 2, 3, 19.5, 4.50, 1445],
        [2.5, 2, 1, 4, 23.0, 6.25, 1685],
        [2.5, 1, 3, 3, 20.5, 5.00, 1617],
        [2.0, 2, 0, 5, 20.5, 4.50, 1513],
        [1.0, 1, 0, 6, 20.0, 2.00, 1011],
        [2.5, 2, 1, 4, 19.0, 4.00, 1241],
        [2.0, 2, 0, 5, 23.0, 5.00, 1506],
        [2.5, 2, 1, 4, 20.5, 6.00, 1632],

        // p60 - p69
        [2.0, 2, 0, 5, 18.5, 3.00, 900],
        [3.0, 3, 0, 4, 21.5, 7.00, 1669],
        [1.0, 0, 2, 5, 19.0, 3.00, 1425],
        [2.0, 1, 2, 4, 18.5, 3.50, 1445],
        [4.0, 3, 2, 2, 24.5, 12.25, 1956],
        [2.0, 2, 0, 5, 14.0, 3.00, 1318],
        [1.0, 1, 0, 6, 17.5, 2.00, 693],
        [2.0, 2, 0, 5, 14.5, 3.00, 1090],
        [4.0, 3, 2, 2, 26.0, 12.50, 1953],
        [2.0, 1, 2, 4, 18.0, 3.75, 1418],
      ];

      Tournament t = Tournament(
        players: players,
        rounds: rounds,
        title: 'AGM',
        numberOfRounds: 7,
      );
      t.settings.tb1 = Tiebreak.buchholz09;
      t.settings.tb2 = Tiebreak.soberg09;

      for (int p = 0; p < players.length; p++) {
        final ratings = PlayerRatings(player: players[p], playerId: p);
        ratings.calculateRatings(t);
        expect(ratings.points, expected[p][0]);
        expect(ratings.wins, expected[p][1]);
        expect(ratings.losses, expected[p][3]);
        expect(ratings.draws, expected[p][2]);
        expect(ratings.tiebreak1, expected[p][4]);
        expect(ratings.tiebreak2, expected[p][5]);
        expect(calcPerformance(rounds, players, p), expected[p][6]);
      }
    });
  });

  group('PlayerRatings Tests 3 (Buchholz24)', () {
    // https://sk-fortuna-leipzig.de/vm/2025/
    final p0 = Player(name: 'JR', rating: 1951);
    final p1 = Player(name: 'KL', rating: 1978);
    final p2 = Player(name: 'SV', rating: 1795);
    final p3 = Player(name: 'JV', rating: 1827);
    final p4 = Player(name: 'KD', rating: 1574);
    final p5 = Player(name: 'JG', rating: 1587);
    final p6 = Player(name: 'JH', rating: 1929);
    final p7 = Player(name: 'JR');
    final p8 = Player(name: 'RS', rating: 1120);
    final p9 = Player(name: 'JJ', rating: 1446);
    final p10 = Player(name: 'RD', rating: 1564);
    final p11 = Player(name: 'SH', rating: 1809);
    final p12 = Player(name: 'TK', rating: 1357);
    final p13 = Player(name: 'HD', rating: 1514);
    final p14 = Player(name: 'MW', rating: 1435);
    final p15 = Player(name: 'FN', rating: 1051);
    final p16 = Player(name: 'JS', rating: 1668);
    final p17 = Player(name: 'HW', rating: 1361);
    final p18 = Player(name: 'OD', rating: 1496);
    final p19 = Player(name: 'AS');
    final p20 = Player(name: 'HT', rating: 1339);

    final players = [
      p0,
      p1,
      p2,
      p3,
      p4,
      p5,
      p6,
      p7,
      p8,
      p9,
      p10,
      p11,
      p12,
      p13,
      p14,
      p15,
      p16,
      p17,
      p18,
      p19,
      p20,
    ];

    final rounds = [
      // 1. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 13, result: '1-0'),
          Encounter(playerIdW: 18, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 6, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 14, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 11, playerIdB: 17, result: '1-0'),
          Encounter(playerIdW: 12, playerIdB: 2, result: '0-1'),
          Encounter(playerIdW: 16, playerIdB: 20, result: '0.5-0.5'),
          Encounter(playerIdW: 8, playerIdB: 5, result: '0.5-0.5'),
          Encounter(playerIdW: 4, playerIdB: 15, result: '1-0'),
          Encounter(playerIdW: 19, playerIdB: 10, result: '1-0'),
        ],
      ),
      // 2. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 2, playerIdB: 1, result: '0.5-0.5'),
          Encounter(playerIdW: 0, playerIdB: 11, result: '1-0'),
          Encounter(playerIdW: 3, playerIdB: 4, result: '0.5-0.5'),
          Encounter(playerIdW: 5, playerIdB: 19, result: '1-0'),
          Encounter(playerIdW: 20, playerIdB: 6, result: '0-1'),
          Encounter(playerIdW: 9, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 8, result: '0.5-0.5'),
          Encounter(playerIdW: 13, playerIdB: 12, result: '0.5-0.5'),
          Encounter(playerIdW: 17, playerIdB: 18, result: '0.5-0.5'),
          Encounter(playerIdW: 7, playerIdB: 14, result: '1-0'),
          Encounter(playerIdW: 15, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 3. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 0, result: '1-0'),
          Encounter(playerIdW: 6, playerIdB: 3, result: '0.5-0.5'),
          Encounter(playerIdW: 4, playerIdB: 2, result: '0.5-0.5'),
          Encounter(playerIdW: 11, playerIdB: 5, result: '0.5-0.5'),
          Encounter(playerIdW: 15, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 19, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 8, playerIdB: 7, result: '0.5-0.5'),
          Encounter(playerIdW: 12, playerIdB: 10, result: '0.5-0.5'),
          Encounter(playerIdW: 17, playerIdB: 13, result: '0.5-0.5'),
          Encounter(playerIdW: 18, playerIdB: 20, result: '1-0'),
          Encounter(playerIdW: 14, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 4. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 3, playerIdB: 1, result: '0.5-0.5'),
          Encounter(playerIdW: 0, playerIdB: 4, result: '1-0'),
          Encounter(playerIdW: 5, playerIdB: 6, result: '0.5-0.5'),
          Encounter(playerIdW: 2, playerIdB: 18, result: '1-0'),
          Encounter(playerIdW: 16, playerIdB: 19, result: '0.5-0.5'),
          Encounter(playerIdW: 9, playerIdB: 8, result: '0.5-0.5'),
          Encounter(playerIdW: 7, playerIdB: 15, result: '1-0'),
          Encounter(playerIdW: 13, playerIdB: 11, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 17, result: '0.5-0.5'),
          Encounter(playerIdW: 14, playerIdB: 12, result: '0-1'),
          Encounter(playerIdW: 20, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 5. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 2, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 1, playerIdB: 5, result: '1-0'),
          Encounter(playerIdW: 6, playerIdB: 7, result: '0-1'),
          Encounter(playerIdW: 12, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 11, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 4, playerIdB: 16, result: '1-0'),
          Encounter(playerIdW: 8, playerIdB: 17, result: '0.5-0.5'),
          Encounter(playerIdW: 18, playerIdB: 10, result: '0.5-0.5'),
          Encounter(playerIdW: 20, playerIdB: 13, result: '- +'),
          Encounter(playerIdW: 15, playerIdB: 14, result: '0.5-0.5'),
        ],
      ),
      // 6. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 7, playerIdB: 1, result: '0-1'),
          Encounter(playerIdW: 0, playerIdB: 3, result: '1-0'),
          Encounter(playerIdW: 5, playerIdB: 2, result: '0.5-0.5'),
          Encounter(playerIdW: 9, playerIdB: 4, result: '0.5-0.5'),
          Encounter(playerIdW: 13, playerIdB: 6, result: '0-1'),
          Encounter(playerIdW: 8, playerIdB: 11, result: '1-0'),
          Encounter(playerIdW: 16, playerIdB: 18, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 15, result: '1-0'),
          Encounter(playerIdW: 17, playerIdB: 14, result: '0-1'),
          Encounter(playerIdW: 12, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 7. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 4, result: '0.5-0.5'),
          Encounter(playerIdW: 6, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 3, playerIdB: 8, result: '1-0'),
          Encounter(playerIdW: 2, playerIdB: 7, result: '+ -'),
          Encounter(playerIdW: 5, playerIdB: 12, result: '1-0'),
          Encounter(playerIdW: 9, playerIdB: 10, result: '0.5-0.5'),
          Encounter(playerIdW: 11, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 14, playerIdB: 13, result: '0.5-0.5'),
          Encounter(playerIdW: 15, playerIdB: 18, result: '1-0'),
          Encounter(playerIdW: 17, playerIdB: -1, result: '+ -'),
        ],
      ),
    ];

    test('calculateRatings', () {
      final expected = [
        [6.0, 6, 0, 1, 27.5, 22.00, 2081],
        [5.5, 4, 3, 0, 29.5, 23.00, 1901],
        [4.5, 2, 3, 1, 29.5, 16.75, 1714],
        [4.5, 3, 3, 1, 28.5, 16.00, 1722],
        [4.0, 2, 4, 1, 30.0, 15.00, 1723],
        [4.0, 2, 4, 1, 26.5, 13.75, 1664],
        [3.5, 2, 3, 2, 27.0, 11.50, 1667],
        [3.5, 3, 1, 1, 25.5, 11.25, 1608],
        [3.5, 1, 5, 1, 25.0, 11.75, 1599],
        [3.5, 0, 7, 0, 24.0, 12.00, 1610],
        [3.5, 1, 5, 1, 22.0, 10.75, 1362],
        [3.0, 1, 4, 2, 26.0, 9.75, 1471],
        [3.0, 1, 2, 3, 25.5, 9.25, 1495],
        [3.0, 0, 4, 2, 24.0, 9.00, 1443],
        [3.0, 1, 2, 3, 23.0, 9.00, 1350],
        [3.0, 1, 2, 3, 22.5, 8.50, 1475],
        [3.0, 0, 6, 1, 22.0, 9.00, 1395],
        [3.0, 0, 4, 2, 21.5, 9.25, 1364],
        [2.5, 1, 3, 3, 25.5, 7.25, 1430],
        [2.0, 1, 2, 1, 20.0, 6.75, 1566],
        [1.5, 0, 1, 2, 15.0, 3.00, 1329],
      ];

      Tournament t = Tournament(
        players: players,
        rounds: rounds,
        title: 'VM 2025',
        numberOfRounds: 7,
      );
      t.settings.tb1 = Tiebreak.buchholz24;
      t.settings.tb2 = Tiebreak.soberg24;

      for (int p = 0; p < players.length; p++) {
        final ratings = PlayerRatings(player: players[p], playerId: p);
        ratings.calculateRatings(t);
        expect(ratings.points, expected[p][0]);
        expect(ratings.wins, expected[p][1]);
        expect(ratings.losses, expected[p][3]);
        expect(ratings.draws, expected[p][2]);
        expect(ratings.tiebreak1, expected[p][4]);
        expect(ratings.tiebreak2, expected[p][5]);
        expect(calcPerformance(rounds, players, p), expected[p][6]);
      }
    });
  });

  group('PlayerRatings Tests 4 (Buchholz26)', () {
    // https://sk-fortuna-leipzig.de/vm/2025/
    final p0 = Player(name: 'JR', rating: 1951);
    final p1 = Player(name: 'KL', rating: 1978);
    final p2 = Player(name: 'SV', rating: 1795);
    final p3 = Player(name: 'JV', rating: 1827);
    final p4 = Player(name: 'KD', rating: 1574);
    final p5 = Player(name: 'JG', rating: 1587);
    final p6 = Player(name: 'JH', rating: 1929);
    final p7 = Player(name: 'JR');
    final p8 = Player(name: 'RS', rating: 1120);
    final p9 = Player(name: 'JJ', rating: 1446);
    final p10 = Player(name: 'RD', rating: 1564);
    final p11 = Player(name: 'SH', rating: 1809);
    final p12 = Player(name: 'TK', rating: 1357);
    final p13 = Player(name: 'HD', rating: 1514);
    final p14 = Player(name: 'MW', rating: 1435);
    final p15 = Player(name: 'FN', rating: 1051);
    final p16 = Player(name: 'JS', rating: 1668);
    final p17 = Player(name: 'HW', rating: 1361);
    final p18 = Player(name: 'OD', rating: 1496);
    final p19 = Player(name: 'AS');
    final p20 = Player(name: 'HT', rating: 1339);

    final players = [
      p0,
      p1,
      p2,
      p3,
      p4,
      p5,
      p6,
      p7,
      p8,
      p9,
      p10,
      p11,
      p12,
      p13,
      p14,
      p15,
      p16,
      p17,
      p18,
      p19,
      p20,
    ];

    final rounds = [
      // 1. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 13, result: '1-0'),
          Encounter(playerIdW: 18, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 6, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 14, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 11, playerIdB: 17, result: '1-0'),
          Encounter(playerIdW: 12, playerIdB: 2, result: '0-1'),
          Encounter(playerIdW: 16, playerIdB: 20, result: '0.5-0.5'),
          Encounter(playerIdW: 8, playerIdB: 5, result: '0.5-0.5'),
          Encounter(playerIdW: 4, playerIdB: 15, result: '1-0'),
          Encounter(playerIdW: 19, playerIdB: 10, result: '1-0'),
        ],
      ),
      // 2. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 2, playerIdB: 1, result: '0.5-0.5'),
          Encounter(playerIdW: 0, playerIdB: 11, result: '1-0'),
          Encounter(playerIdW: 3, playerIdB: 4, result: '0.5-0.5'),
          Encounter(playerIdW: 5, playerIdB: 19, result: '1-0'),
          Encounter(playerIdW: 20, playerIdB: 6, result: '0-1'),
          Encounter(playerIdW: 9, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 8, result: '0.5-0.5'),
          Encounter(playerIdW: 13, playerIdB: 12, result: '0.5-0.5'),
          Encounter(playerIdW: 17, playerIdB: 18, result: '0.5-0.5'),
          Encounter(playerIdW: 7, playerIdB: 14, result: '1-0'),
          Encounter(playerIdW: 15, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 3. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 0, result: '1-0'),
          Encounter(playerIdW: 6, playerIdB: 3, result: '0.5-0.5'),
          Encounter(playerIdW: 4, playerIdB: 2, result: '0.5-0.5'),
          Encounter(playerIdW: 11, playerIdB: 5, result: '0.5-0.5'),
          Encounter(playerIdW: 15, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 19, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 8, playerIdB: 7, result: '0.5-0.5'),
          Encounter(playerIdW: 12, playerIdB: 10, result: '0.5-0.5'),
          Encounter(playerIdW: 17, playerIdB: 13, result: '0.5-0.5'),
          Encounter(playerIdW: 18, playerIdB: 20, result: '1-0'),
          Encounter(playerIdW: 14, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 4. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 3, playerIdB: 1, result: '0.5-0.5'),
          Encounter(playerIdW: 0, playerIdB: 4, result: '1-0'),
          Encounter(playerIdW: 5, playerIdB: 6, result: '0.5-0.5'),
          Encounter(playerIdW: 2, playerIdB: 18, result: '1-0'),
          Encounter(playerIdW: 16, playerIdB: 19, result: '0.5-0.5'),
          Encounter(playerIdW: 9, playerIdB: 8, result: '0.5-0.5'),
          Encounter(playerIdW: 7, playerIdB: 15, result: '1-0'),
          Encounter(playerIdW: 13, playerIdB: 11, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 17, result: '0.5-0.5'),
          Encounter(playerIdW: 14, playerIdB: 12, result: '0-1'),
          Encounter(playerIdW: 20, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 5. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 2, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 1, playerIdB: 5, result: '1-0'),
          Encounter(playerIdW: 6, playerIdB: 7, result: '0-1'),
          Encounter(playerIdW: 12, playerIdB: 3, result: '0-1'),
          Encounter(playerIdW: 11, playerIdB: 9, result: '0.5-0.5'),
          Encounter(playerIdW: 4, playerIdB: 16, result: '1-0'),
          Encounter(playerIdW: 8, playerIdB: 17, result: '0.5-0.5'),
          Encounter(playerIdW: 18, playerIdB: 10, result: '0.5-0.5'),
          Encounter(playerIdW: 20, playerIdB: 13, result: '- +'),
          Encounter(playerIdW: 15, playerIdB: 14, result: '0.5-0.5'),
        ],
      ),
      // 6. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 7, playerIdB: 1, result: '0-1'),
          Encounter(playerIdW: 0, playerIdB: 3, result: '1-0'),
          Encounter(playerIdW: 5, playerIdB: 2, result: '0.5-0.5'),
          Encounter(playerIdW: 9, playerIdB: 4, result: '0.5-0.5'),
          Encounter(playerIdW: 13, playerIdB: 6, result: '0-1'),
          Encounter(playerIdW: 8, playerIdB: 11, result: '1-0'),
          Encounter(playerIdW: 16, playerIdB: 18, result: '0.5-0.5'),
          Encounter(playerIdW: 10, playerIdB: 15, result: '1-0'),
          Encounter(playerIdW: 17, playerIdB: 14, result: '0-1'),
          Encounter(playerIdW: 12, playerIdB: -1, result: '+ -'),
        ],
      ),
      // 7. Runde
      Round(
        encounters: [
          Encounter(playerIdW: 1, playerIdB: 4, result: '0.5-0.5'),
          Encounter(playerIdW: 6, playerIdB: 0, result: '0-1'),
          Encounter(playerIdW: 3, playerIdB: 8, result: '1-0'),
          Encounter(playerIdW: 2, playerIdB: 7, result: '+ -'),
          Encounter(playerIdW: 5, playerIdB: 12, result: '1-0'),
          Encounter(playerIdW: 9, playerIdB: 10, result: '0.5-0.5'),
          Encounter(playerIdW: 11, playerIdB: 16, result: '0.5-0.5'),
          Encounter(playerIdW: 14, playerIdB: 13, result: '0.5-0.5'),
          Encounter(playerIdW: 15, playerIdB: 18, result: '1-0'),
          Encounter(playerIdW: 17, playerIdB: -1, result: '+ -'),
        ],
      ),
    ];

    test('calculateRatings', () {
      final expected = [
        [6.0, 6, 0, 1, 27.5, 22.00, 2081],
        [5.5, 4, 3, 0, 29.5, 23.00, 1901],
        [4.5, 2, 3, 1, 28.5, 15.75, 1714],
        [4.5, 3, 3, 1, 28.5, 16.00, 1722],
        [4.0, 2, 4, 1, 30.0, 15.00, 1723],
        [4.0, 2, 4, 1, 26.5, 13.75, 1664],
        [3.5, 2, 3, 2, 27.0, 11.50, 1667],
        [3.5, 3, 1, 1, 25.5, 11.25, 1608],
        [3.5, 1, 5, 1, 25.0, 11.75, 1599],
        [3.5, 0, 7, 0, 24.0, 12.00, 1610],
        [3.5, 1, 5, 1, 22.0, 10.75, 1362],
        [3.0, 1, 4, 2, 26.0, 9.75, 1471],
        [3.0, 1, 2, 3, 25.5, 9.25, 1495],
        [3.0, 0, 4, 2, 22.5, 7.50, 1443],
        [3.0, 1, 2, 3, 23.0, 9.00, 1350],
        [3.0, 1, 2, 3, 22.5, 8.50, 1475],
        [3.0, 0, 6, 1, 22.0, 9.00, 1395],
        [3.0, 0, 4, 2, 21.5, 9.25, 1364],
        [2.5, 1, 3, 3, 25.5, 7.25, 1430],
        [2.0, 1, 2, 1, 20.0, 6.75, 1566],
        [1.5, 0, 1, 2, 15.0, 3.00, 1329],
      ];

      Tournament t = Tournament(
        players: players,
        rounds: rounds,
        title: 'VM 2025',
        numberOfRounds: 7,
      );
      t.settings.tb1 = Tiebreak.buchholz26;
      t.settings.tb2 = Tiebreak.soberg26;

      for (int p = 0; p < players.length; p++) {
        final ratings = PlayerRatings(player: players[p], playerId: p);
        ratings.calculateRatings(t);
        expect(ratings.points, expected[p][0]);
        expect(ratings.wins, expected[p][1]);
        expect(ratings.losses, expected[p][3]);
        expect(ratings.draws, expected[p][2]);
        expect(ratings.tiebreak1, expected[p][4]);
        expect(ratings.tiebreak2, expected[p][5]);
        expect(calcPerformance(rounds, players, p), expected[p][6]);
      }
    });
  });
}
