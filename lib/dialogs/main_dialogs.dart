import 'dart:convert';

import 'package:js_flutter/components/info_panel.dart';
import 'package:js_flutter/components/info_table_row.dart';
import 'package:js_flutter/components/input_field.dart';
import 'package:js_flutter/components/input_title.dart';
import 'package:js_flutter/components/link.dart';
import 'package:js_flutter/components/styled_text.dart';
import 'package:js_flutter/components/warning.dart';
import 'package:js_flutter/icons.dart';
import 'package:js_flutter/utils/datetimex.dart';
import 'package:js_flutter/utils/dialog_utils.dart';
import 'package:js_flutter/utils/export_handler.dart';
import 'package:js_flutter/utils/logger.dart';
import 'package:js_flutter/utils/package_info_global.dart';
import 'package:js_flutter/utils/snackbar_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/data/tournament.dart';
import 'package:swiss_tournament/generated/app_build_timestamp.g.dart';

import '../data/tournament_storage.dart';

void showImportConfirmationDialog(
  BuildContext context,
  String filename,
  List<Tournament> tournaments,
  List<Tournament> existing,
  TournamentStorage storage,
  void Function(List<Tournament>) onImportComplete,
) {
  String importType = 'Full Tournament';
  List<bool> selected = List.generate(tournaments.length, (index) => false);

  openDialog(
    context,
    title: 'Confirm Import',
    titleIcon: importIcon,
    mainActionEnabled: false,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisAlignment: .center,
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: <Widget>[
        InfoPanel(
          Text(
            '$filename: contains ${tournaments.length} tournament(s) that can be imported.',
          ),
        ),
        const SizedBox(height: 10),
        const InputTitle('Import type:'),
        DropdownButton<String>(
          value: importType,
          isExpanded: true,
          items: <String>['Full Tournament', 'Players only']
              .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              })
              .toList(),
          onChanged: (String? newValue) {
            setDialogState(() {
              importType = newValue!;
            });
          },
        ),
        const SizedBox(height: 16),
        const InputTitle('Select tournament(s) to import:'),
        Column(
          children: tournaments.map((t) {
            final index = tournaments.indexOf(t);
            return CheckboxListTile(
              title: Text(t.title),
              subtitle: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    '${t.players.length} players${importType == 'Full Tournament' ? ', ${t.numberOfRounds} rounds' : ''}',
                  ),
                  if (existing.any((e) => e.title == t.title))
                    Warning('Same name already exists.', small: true),
                ],
              ),
              value: selected[index],
              onChanged: (val) {
                setDialogState(() {
                  selected[index] = val!;
                  toggleMainAction(
                    selected.contains(true),
                    'Import Selected (${selected.where((s) => s).length} / ${tournaments.length})',
                  );
                });
              },
            );
          }).toList(),
        ),
      ],
    ),
    mainAction: DialogAction(
      title: 'Import Selected (0 / ${tournaments.length})',
      onPressed: selected.where((s) => s).isEmpty
          ? null
          : (_) async {
              Navigator.of(context).pop(1);
              int count = 0;
              FileLogger.log('Importing $importType from $filename');
              List<Tournament> imported = [];
              for (int i = 0; i < tournaments.length; i++) {
                if (selected[i]) {
                  final t = tournaments[i];
                  t.id = null; // Save as new
                  if (importType == 'Players only') {
                    t.rounds.clear();
                  }
                  FileLogger.log('Saving imported tournament: ${t.title}');
                  await storage.updateTournament(t);
                  count++;
                  imported.add(t);
                }
              }
              onImportComplete(imported);
              if (context.mounted) {
                showSnackbar(context, 'Imported $count tournament(s)');
              }
            },
    ),
  );
}

void showExportDialog(BuildContext context, List<Tournament> tournaments) {
  final TextEditingController filenameController = TextEditingController(
    text: 'tournaments',
  );
  List<bool> selected = List.generate(tournaments.length, (index) => true);

  openDialog(
    context,
    title: 'Export Tournaments',
    titleIcon: exportIcon,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisAlignment: .center,
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: <Widget>[
        InfoPanel(
          Text(
            'Export tournaments to Downloads folder. The saved file can serve as a backup or can be shared and imported on other devices.',
          ),
        ),
        const SizedBox(height: 10),
        InputField('Filename', filenameController, suffixText: '.json'),
        const SizedBox(height: 20),
        const InputTitle('Select tournament(s) to export:'),
        Column(
          children: tournaments.map((t) {
            final index = tournaments.indexOf(t);
            return CheckboxListTile(
              title: Text(t.title),
              subtitle: Text(
                '${t.players.length} players, ${t.numberOfRounds} rounds',
              ),
              value: selected[index],
              onChanged: (val) {
                setDialogState(() {
                  selected[index] = val!;
                  toggleMainAction(selected.contains(true));
                });
              },
            );
          }).toList(),
        ),
        InputTitle(
          'Selected: ${selected.where((s) => s).length} / ${tournaments.length}',
        ),
      ],
    ),
    mainAction: DialogAction(
      title: 'Export Selected',
      onPressed: selected.where((s) => s).isEmpty
          ? null
          : (_) async {
              Navigator.of(context).pop(1);
              String filename = '${filenameController.text}.json';
              final selectedList = tournaments
                  .where((t) => selected[tournaments.indexOf(t)])
                  .toList();
              FileLogger.log(
                'Exporting ${selectedList.length} tournaments to $filename',
              );
              final String json = jsonEncode(
                selectedList.map((t) => t.toJson()).toList(),
              );

              await ExportHandler.exportToDownloads(context, filename, json);
            },
    ),
  );
}

void showAppInfoDialog(BuildContext context, TournamentStorage storage) {
  if (!context.mounted) return;
  openDialog(
    context,
    title: 'App Info',
    titleIcon: Icons.info_outline,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisAlignment: .center,
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: <Widget>[
        InfoPanel(
          Text(
            'Welcome to ${Globals.packageInfo.appName}!\nThis is an Opensource, Free-to-use Android-App for organizing and managing chess tournaments in Swiss mode.\nAll data is stored locally on your device. No Internet connection required.',
          ),
        ),
        ExpansionTile(
          title: const Text('About'),
          children: [
            StyledText(
              'As an organizer of chess tournaments I am familiar with FIDE-approved commercial programs. However besides being costly, they run on Windows/PC only.\nMy goal was to create an easy to use and free App, since all the Apps I found so far were either commercial or did not convince me. Also I wanted the App to require as little dependencies and permissions as possible. So everything is stored locally on your device. You are the owner of your tournament data!\nThis App will probably not support each and every advanced setting for Swiss tournaments. But I hope it will be suitable for the majority of tournaments.\n\n**FIDE regulations:** This App is not guaranteed to implement the lastest FIDE regulations/rules. Neither does it support each and every possible tournament setup. Thus it cannot be considered FIDE-approved software for official chess tournaments.\n\n**How to share tournament data:** to share tournament data between devices, use the export function. This will create a json file in the Android Downloads folder. Now this file can be sent using the default communication apps (e.g. WhatsApp, Telegram, etc.). The receiver can import the file using the import function.\n\nThe same way **backups** can be created. Since data is only stored locally you should organize backups yourself.',
              style: TextStyle(color: Theme.of(context).colorScheme.secondary),
            ),
          ],
        ),
        ExpansionTile(
          title: const Text('Version'),
          expandedAlignment: .topLeft,
          expandedCrossAxisAlignment: .start,
          children: [
            Text(
              Globals.packageInfo.appName,
              style: TextStyle(color: Theme.of(context).colorScheme.secondary),
            ),
            Table(
              columnWidths: const <int, TableColumnWidth>{
                0: IntrinsicColumnWidth(),
                1: FlexColumnWidth(),
              },
              children: [
                InfoRow(
                  'Version: ',
                  '${Globals.packageInfo.version}, ${DateTime.fromMillisecondsSinceEpoch(lastAppBuildTimestamp).toMMMMYYYY()}',
                ).build(context),
                InfoRow(
                  'Package: ',
                  Globals.packageInfo.packageName,
                ).build(context),
                InfoRow('DB Path: ', storage.storagePath).build(context),
                InfoRow(
                  'Installed: ',
                  Globals.packageInfo.installTime?.toHumanString() ?? '-',
                ).build(context),
                InfoRow(
                  'Updated: ',
                  Globals.packageInfo.updateTime?.toHumanString() ?? '-',
                ).build(context),
                InfoRow(
                  'Sources: ',
                  '',
                  contentWidget: const Link(
                    'Github',
                    'https://github.com/jsteltze/swiss_tournament.git',
                  ),
                ).build(context),
                InfoRow(
                  'Author: ',
                  '',
                  contentWidget: const Link(
                    'Johannes Steltzer',
                    'https://github.com/jsteltze',
                  ),
                ).build(context),
              ],
            ),
          ],
        ),
        ExpansionTile(
          title: const Text('Libraries'),
          children: [
            Text(
              'This is my first programming with Flutter/Dart. Initially I did not intend to restrict the platform to Android. But I\'m using the pairing engine "JaVaFo", which is a Java library. I was only able to get this Java program running on Android.',
              style: TextStyle(color: Theme.of(context).colorScheme.secondary),
            ),
            Table(
              columnWidths: const <int, TableColumnWidth>{
                0: IntrinsicColumnWidth(),
                1: FlexColumnWidth(),
              },
              children: [
                InfoRow('Language: ', 'Flutter 3 / Dart SDK 3').build(context),
                InfoRow('Database: ', 'sqflite').build(context),
                InfoRow(
                  'Packages: ',
                  'package_info_plus, expandable_search_bar_plus, url_launcher, file_picker, file_saver, fl_chart',
                ).build(context),
                InfoRow('Design: ', 'Material v3').build(context),
                InfoRow('Icons: ', 'Cupertino Icons').build(context),
                InfoRow(
                  'Pairing: ',
                  '',
                  contentWidget: const Link(
                    'JaVaFo (main.jar v2.2)',
                    'https://www.rrweb.org/javafo/JaVaFo.htm',
                  ),
                ).build(context),
              ],
            ),
          ],
        ),
        ExpansionTile(
          title: const Text('License Info'),
          children: [
            StyledText(
              'I want this App to remain open-source (copyleft). Thus this program and all of its sourcecode is licensed under **GPL v3**\nFeel free to use, modify and redistribute it under the terms of this license.',
              style: TextStyle(color: Theme.of(context).colorScheme.secondary),
            ),
            Table(
              columnWidths: const <int, TableColumnWidth>{
                0: IntrinsicColumnWidth(),
                1: FlexColumnWidth(),
              },
              children: [
                InfoRow(
                  'License text: ',
                  '',
                  contentWidget: const Link(
                    'gnu.org/licenses/gpl-3.0',
                    'https://www.gnu.org/licenses/gpl-3.0.html',
                  ),
                ).build(context),
                InfoRow(
                  'App Icon: ',
                  '',
                  contentWidget: const Link(
                    'AI generated (based on Freepik)',
                    'https://www.freepik.com/icon/rook_562880#fromView=search&page=1&position=36&uuid=c1e0d777-66db-4757-98d6-8a870ff59f43',
                  ),
                ).build(context),
              ],
            ),
          ],
        ),
      ],
    ),
    closeButtonTitle: 'Close',
  );
}
