import 'package:duration/duration.dart';
import 'package:js_flutter/components/info_table_row.dart';
import 'package:js_flutter/components/no_data_tile.dart';
import 'package:js_flutter/components/popup_menu.dart';
import 'package:js_flutter/icons.dart';
import 'package:js_flutter/utils/datetimex.dart';
import 'package:js_flutter/utils/dialog_utils.dart';
import 'package:js_flutter/utils/export_handler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_tournament/data/tournament.dart';
import 'package:swiss_tournament/utils/html_utils.dart';

import 'single_encounter_view.dart';

class EncountersView extends StatefulWidget {
  final Tournament tournament;
  final int roundIndex;
  final VoidCallback? notifyRoundFinished;
  final VoidCallback? deleteRound;

  const EncountersView({
    super.key,
    required this.tournament,
    required this.roundIndex,
    this.notifyRoundFinished,
    this.deleteRound,
  });

  @override
  State<EncountersView> createState() => _EncountersViewState();
}

class _EncountersViewState extends State<EncountersView>
    with TickerProviderStateMixin {
  bool _filterOpen = false;
  late AnimationController _controller;
  late AnimationController _controllerNone;
  late Animation<double> _animation;
  late Animation<double> _animationNone;

  @override
  void initState() {
    super.initState();
    _controllerNone = AnimationController(
      duration: const Duration(),
      vsync: this,
    )..forward();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.fastLinearToSlowEaseIn,
    );
    _animationNone = CurvedAnimation(
      parent: _controllerNone,
      curve: Curves.fastLinearToSlowEaseIn,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleContainer() {
    if (_animation.status != AnimationStatus.completed) {
      _controller.forward();
    } else {
      _controller.animateBack(
        0,
        duration: Duration(milliseconds: 500),
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  Future<void> _exportRound() async {
    final round = widget.tournament.rounds[widget.roundIndex];
    final String htmlContent = toHtmlRound(
      widget.tournament,
      round,
      context.mounted ? context : null,
    );
    final String filename =
        '${widget.tournament.title.replaceAll(' ', '_')}_round_${widget.roundIndex + 1}.html';

    await ExportHandler.exportToDownloads(context, filename, htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    var round = widget.tournament.rounds[widget.roundIndex];
    var encounters = round.encounters;
    var pairings = encounters.length;
    var open = encounters.where((e) => e.result == "").length;
    var duration = round.finishedAt?.difference(round.startedAt);

    return Column(
      children: [
        CheckboxListTile(
          controlAffinity: .leading,
          value: _filterOpen,
          title: Row(
            mainAxisSize: .max,
            spacing: 20,
            children: [
              Text('filter open ($open)'),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      "Finished: ${pairings - open}/$pairings",
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    LinearProgressIndicator(
                      value: 1.0 - open / pairings,
                      minHeight: 5,
                    ),
                  ],
                ),
              ),
            ],
          ),
          onChanged: (checked) => {
            setState(() {
              _filterOpen = checked!;
              _toggleContainer();
            }),
          },
        ),
        ...encounters
            //.where((e) => _filterOpen ? e.result == "" : true)
            .asMap()
            .entries
            .map(
              (entry) => SingleEncounterView(
                key: ValueKey(
                  '${entry.value.playerIdW}-${entry.value.playerIdB}',
                ),
                roundIndex: widget.roundIndex,
                encounterIndex: entry.key,
                encounter: entry.value,
                tournament: widget.tournament,
                updateParent: _update,
              ),
            )
            .map(
              (card) => SizeTransition(
                sizeFactor: card.encounter.result.isEmpty
                    ? _animationNone
                    : _animation,
                axis: Axis.vertical,
                child: card,
              ),
            ),
        if (_filterOpen && encounters.every((e) => e.result.isNotEmpty))
          NoDataTile(text: 'All games are finished', icon: Icons.check),
        const SizedBox(height: 10),
        Table(
          columnWidths: const <int, TableColumnWidth>{
            0: IntrinsicColumnWidth(),
            1: FlexColumnWidth(),
          },
          children: [
            if (round.acceleratedRoundVirtualPoints > 0.0)
              InfoRow(
                "Baku Info: ",
                "This is an accelerated round.\nPlayers #1-#${(2 * widget.tournament.players.length) ~/ 4} have received ${round.acceleratedRoundVirtualPoints} virtual points.",
              ).build(context),
            InfoRow(
              "Started at: ",
              round.startedAt.toHumanString(),
            ).build(context),
            if (round.finishedAt != null)
              InfoRow(
                "Finished at: ",
                '',
                contentWidget: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: "${round.finishedAt!.toHumanString()} ("),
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
          ],
        ),

        Row(
          mainAxisAlignment: .end,
          children: [
            createPopupMenu([
              DialogAction(
                title: 'Export Round ${widget.roundIndex + 1} (HTML)',
                icon: exportIcon,
                onPressed: (_) => _exportRound(),
              ),
              if (widget.roundIndex == widget.tournament.rounds.length - 1)
                DialogAction(
                  title: 'Delete Round ${widget.roundIndex + 1}',
                  icon: deleteIcon,
                  isDestructive: true,
                  onPressed: (_) => widget.deleteRound?.call(),
                ),
            ]),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  void _update() {
    setState(() {});
    if (widget.tournament.rounds[widget.roundIndex].encounters.every(
      (e) => e.result.isNotEmpty,
    )) {
      widget.notifyRoundFinished?.call();
    }
  }
}
