import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:js_flutter/components/description.dart';
import 'package:js_flutter/components/info_panel.dart';
import 'package:js_flutter/components/input_title.dart';
import 'package:js_flutter/components/warning.dart';
import 'package:js_flutter/icons.dart';
import 'package:js_flutter/utils/dialog_utils.dart';
import 'package:js_flutter/utils/export_handler.dart';
import 'package:js_flutter/utils/snackbar_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../data/first_round_pairing.dart';
import '../data/tournament.dart';
import '../data/tournament_storage.dart';

void showEditTournamentDialog(
  BuildContext context,
  Tournament? tournament,
  TournamentStorage? storage,
  Function(Tournament) onSave,
) {
  final TextEditingController titleController = TextEditingController(
    text: tournament?.title,
  );
  final TextEditingController roundsController = TextEditingController(
    text: tournament?.numberOfRounds.toString(),
  );
  final formKey = GlobalKey<FormState>();

  openDialog(
    context,
    width: defaultFormularDialogWidth,
    title: '${tournament == null ? 'New' : 'Edit'} Tournament',
    titleIcon: tournament == null ? Icons.new_label_outlined : editIcon,
    child: (ctx, setDialogState, toggleMainAction) => Form(
      key: formKey,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          const SizedBox(height: 5),
          TextFormField(
            controller: titleController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a tournament title';
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: 'Tournament title',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          const SizedBox(height: 25),
          TextFormField(
            controller: roundsController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a number of rounds';
              }
              if (int.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              if (tournament != null &&
                  (int.parse(value) < tournament!.rounds.length)) {
                return 'Must not be smaller than ${tournament!.rounds.length}';
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: 'Number of rounds',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          if (tournament != null && tournament!.rounds.isNotEmpty) ...[
            const SizedBox(height: 20.0),
            Warning(
              "The tournament has started and is currently on round ${tournament!.rounds.length}. Thus the number of rounds cannot be changed to a value smaller than ${tournament!.rounds.length}!",
            ),
          ],
          if (tournament == null) ...[
            const SizedBox(height: 20.0),
            Description(
              "Hint: Create a new Swiss tournament. Both, the name and the number of rounds can still be edited later.",
              isExpandable: true,
              expandChars: 19,
            ),
          ],
        ],
      ),
    ),
    mainAction: DialogAction(
      title: 'Save',
      onPressed: (_) async {
        if (formKey.currentState!.validate()) {
          Tournament? existing = await storage?.getTournamentByName(
            titleController.text,
          );
          if (existing != null) {
            bool confirm = await confirmDuplicateTournamentName(
              context,
              titleController.text,
            );
            if (!confirm) {
              return;
            }
          }
          Navigator.of(context).pop(1);
          final isAdding = tournament == null;
          tournament ??= Tournament();
          tournament!.title = titleController.text;
          tournament!.numberOfRounds = int.parse(roundsController.text);
          tournament!.update();
          onSave(tournament!);
          showSnackbar(
            context,
            'Tournament "${tournament!.title}" ${isAdding ? 'added' : 'edited'}',
          );
        }
      },
    ),
  );
}

Future<bool> confirmDuplicateTournamentName(
  BuildContext context,
  String name,
) async {
  int result = await openDialog(
    context,
    title: 'Confirm Name',
    child: (ctx, setDialogState, toggleMainAction) => Column(
      crossAxisAlignment: .start,
      children: [
        InfoPanel(Text('A tournament named "$name" already exists.')),
        SizedBox(height: 10),
        Text(
          'Technically it is no problem to have the same name twice. But it might be a good idea to add an index or a date to the name to be able to differentiate the tournaments.',
        ),
        SizedBox(height: 10),
        Text('Are you sure you want to keep the name?'),
      ],
    ),
    mainAction: DialogAction(
      title: 'Confirm',
      onPressed: (_) => Navigator.of(context).pop(1),
    ),
    closeButtonTitle: 'Back to editing',
  );
  return result == 1;
}

Future<bool> confirmDeleteTournament(
  BuildContext context,
  Tournament tournament, [
  Function(Tournament)? onDelete,
]) async {
  int result = await openDialog(
    context,
    title: 'Delete Tournament',
    titleIcon: deleteIcon,
    child: (ctx, setDialogState, toggleMainAction) =>
        Text('Are you sure you want to delete "${tournament.title}"?'),
    mainAction: DialogAction(
      title: 'Delete',
      onPressed: (_) {
        Navigator.of(context).pop(1);
        onDelete?.call(tournament);
        showSnackbar(context, 'Tournament "${tournament.title}" deleted');
      },
      isDestructive: true,
    ),
  );
  return result == 1;
}

void showExportTournamentDialog(BuildContext context, Tournament tournament) {
  final TextEditingController filenameController = TextEditingController(
    text: 'tournament-${tournament.id ?? 'new'}',
  );
  String exportType = 'Full Tournament';

  openDialog(
    context,
    title: 'Export Tournament',
    titleIcon: exportIcon,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        const Description(
          'Export to Downloads folder. The saved file can serve as a backup or can be shared and imported on other devices.',
        ),
        const SizedBox(height: 16),
        const InputTitle('Type:'),
        DropdownButton<String>(
          value: exportType,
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
              exportType = newValue!;
            });
          },
        ),
        Description(
          exportType == 'Full Tournament'
              ? 'The exported file will contain all tournament data, including the rounds and the results. This is a good choice for a backup or to share the tournament.'
              : 'The exported file will only contain the players list. This is a good choice if you want to start a new tournament with the same players.',
        ),
        const SizedBox(height: 16),
        const InputTitle('Filename:'),
        TextField(
          controller: filenameController,
          decoration: const InputDecoration(
            hintText: 'Enter filename',
            suffixText: '.json',
          ),
          autofocus: true,
        ),
      ],
    ),
    mainAction: DialogAction(
      title: 'Export',
      onPressed: (_) async {
        Navigator.of(context).pop(1);
        String filename = filenameController.text;
        if (filename.isEmpty) return;
        if (!filename.toLowerCase().endsWith('.json')) {
          filename += '.json';
        }

        Map<String, dynamic> data;
        if (exportType == 'Full Tournament') {
          data = tournament.toJson();
        } else {
          data = {
            'title': tournament.title,
            'createdAt': tournament.createdAt.toIso8601String(),
            'numberOfRounds': tournament.numberOfRounds,
            'players': tournament.players.map((p) => p.toJson()).toList(),
          };
        }

        final String jsonContent = jsonEncode(data);

        await ExportHandler.exportToDownloads(context, filename, jsonContent);
      },
    ),
  );
}

void showDuplicateTournamentDialog(
  BuildContext context,
  Tournament tournament,
  TournamentStorage storage,
  Function(Tournament) onDuplicate,
) {
  final TextEditingController titleController = TextEditingController(
    text: '${tournament.title} (Copy)',
  );
  String duplicateType = 'Full Tournament';

  openDialog(
    context,
    title: 'Duplicate Tournament',
    titleIcon: Icons.copy,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        const InputTitle('Type:'),
        DropdownButton<String>(
          value: duplicateType,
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
              duplicateType = newValue!;
            });
          },
        ),
        Description(
          duplicateType == 'Full Tournament'
              ? 'The duplicated tournament will contain all tournament data, including the rounds and the results.'
              : 'The duplicated tournament will only contain the players list. This is a good choice if you want to start a new tournament with the same players.',
        ),
        const SizedBox(height: 16),
        const InputTitle('New Title:'),
        TextField(
          controller: titleController,
          decoration: const InputDecoration(
            hintText: 'Enter new tournament name',
          ),
          autofocus: true,
        ),
      ],
    ),
    mainAction: DialogAction(
      title: 'Duplicate',
      onPressed: (_) async {
        if (titleController.text.isNotEmpty) {
          Map<String, dynamic> json;
          if (duplicateType == 'Full Tournament') {
            json = tournament.toJson();
            json['createdAt'] = DateTime.now().toIso8601String();
          } else {
            json = {
              'title': titleController.text,
              'createdAt': DateTime.now().toIso8601String(),
              'numberOfRounds': tournament.numberOfRounds,
              'players': tournament.players.map((p) => p.toJson()).toList(),
              'rounds': [],
              'settings': tournament.settings.toJson(),
            };
          }

          json.remove('id'); // Ensure it's treated as a new entry
          json['title'] = titleController.text;

          final newTournament = Tournament.fromJson(json);
          await storage.updateTournament(newTournament);

          if (context.mounted) {
            Navigator.of(context).pop(1);
            onDuplicate(newTournament);
            showSnackbar(context, 'Tournament "${newTournament.title}" added');
          }
        }
      },
    ),
  );
}

void showAdvancedSettingsDialog(BuildContext context, Tournament tournament) {
  FirstRoundPairing currentPairing = tournament.settings.firstRoundPairing;
  int currentBaku = tournament.settings.baku;
  int currentBye = tournament.settings.bye;

  openDialog(
    context,
    title: 'Advanced Settings',
    titleIcon: Icons.settings,
    child: (ctx, setDialogState, toggleMainAction) => Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        if (tournament.rounds.isNotEmpty) ...[
          Warning(
            "This settings cannot be changed after the tournament has started!",
          ),
          const SizedBox(height: 16.0),
        ],
        const InputTitle('First Round Pairing (Top Player):'),
        DropdownButton<FirstRoundPairing>(
          value: currentPairing,
          isExpanded: true,
          items: FirstRoundPairing.values.map((val) {
            return DropdownMenuItem(
              value: val,
              child: Text(
                val == FirstRoundPairing.white1
                    ? 'White'
                    : val == FirstRoundPairing.black1
                    ? 'Black'
                    : 'Random',
              ),
            );
          }).toList(),
          onChanged: tournament.rounds.isNotEmpty
              ? null
              : (newValue) {
                  setDialogState(() => currentPairing = newValue!);
                },
        ),
        Description(currentPairing.description, isExpandable: true),
        const SizedBox(height: 16.0),
        const InputTitle('Accelerated Swiss (Baku):'),
        DropdownButton<int>(
          value: currentBaku,
          isExpanded: true,
          items: [
            DropdownMenuItem(value: 0, child: Text('Off')),
            DropdownMenuItem(value: 1, child: Text('On')),
          ],
          onChanged: tournament.rounds.isNotEmpty
              ? null
              : (newValue) {
                  setDialogState(() => currentBaku = newValue!);
                },
        ),
        Description(
          'The Baku Acceleration Method (BAM) is a FIDE-approved pairing system for large Swiss-system chess tournaments designed to accelerate pairings between top-seeded players. It splits participants into two groups, adding virtual points to the top half to force matchups earlier, preventing high-ranked players from having low-scoring opponents in initial rounds.\nIn detail the systems works as follows: the first half of the rounds (rounded up) are accelerated. For the first half of the accelerated rounds (rounded up) the upper half of players receives a virtual point. For the second half of the accelerated rounds (rounded down) half a virtual point is granted to the upper half of players. The lower half of the players does not receive virtual points. After the accelerated rounds are played, the rest of the tournament will proceed normal.',
          isExpandable: true,
        ),
        const SizedBox(height: 16.0),
        const InputTitle('Allow requesting byes:'),
        DropdownButton<int>(
          value: currentBye,
          isExpanded: true,
          items: [
            DropdownMenuItem(value: 0, child: Text('0 (disabled)')),
            DropdownMenuItem(value: 1, child: Text('1')),
            DropdownMenuItem(value: 2, child: Text('2')),
            DropdownMenuItem(value: 3, child: Text('3')),
          ],
          onChanged: tournament.rounds.isNotEmpty
              ? null
              : (newValue) {
                  setDialogState(() => currentBye = newValue!);
                },
        ),
        Description(
          'If enabled, players can request the selected number of half-point byes. By doing so they skip a round of their choice and receive half a point (as if they played a draw). Using a bye must be announced BEFORE the start of a round (there will be a selection dialog). Taking byes might be useful for the players (personal/organizational reasons, avoid scheduling conflicts) or can be used as a tactical instrument.\nThe requested half-point bye is not to be confused with the automatic bye (full point) due to an odd number of players.',
          isExpandable: true,
        ),
      ],
    ),
    mainAction: DialogAction(
      title: 'Save',
      onPressed: tournament.rounds.isNotEmpty
          ? null
          : (_) {
              Navigator.of(context).pop(1);
              tournament.settings.firstRoundPairing = currentPairing;
              tournament.settings.baku = currentBaku;
              tournament.settings.bye = currentBye;
              tournament.update();
              showSnackbar(context, 'Tournament settings saved');
            },
    ),
  );
}
