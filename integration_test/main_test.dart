// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:js_flutter/utils/logger.dart';
import 'package:js_flutter/utils/package_info_global.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'general_tests.dart';
import 'players_tests.dart';
import 'tournament_tests.dart';

/// Helper function to configure the test database resource file path.
Future<void> configureTestDatabasePath(String path) async {
  if (path.isNotEmpty) {
    await databaseFactoryFfi.setDatabasesPath(path);
    databaseFactory = databaseFactoryFfi;
  }
}

void main() async {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Hilfsfunktion zum Zurücksetzen der Datenbank
  Future<void> resetDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'tournament_database.db');

    // Löscht die Datenbankdatei inkl. Journal-/WAL-Dateien, falls vorhanden
    await deleteDatabase(path);
  }

  setUp(() async {
    /*sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    databaseFactory.setDatabasesPath('resources');*/

    await FileLogger.init();
    Globals.packageInfo = PackageInfo(
      appName: 'Chess Swiss Tournament',
      packageName: 'de.jsteltze.chesstournamentapp',
      version: '1.0.0',
      buildNumber: '1',
    );
  });

  await resetDatabase();

  SharedPreferences.setMockInitialValues({});
  //generalTests();
  SharedPreferences.setMockInitialValues({'first_time': false});
  tournamentTests();
  //playerTests();
}
