import 'package:js_flutter/components/badge.dart';
import 'package:material_ui/material_ui.dart' hide Title;

import '../data/fide_titles.dart';
import '../data/player.dart';

class PlayerTile extends StatelessWidget {
  final Player player;
  final double? points;
  final int index;
  final bool detailed;
  final bool alignLeft;
  final PopupMenuButton? popup;
  final VoidCallback? onTap;

  const PlayerTile({
    super.key,
    required this.player,
    required this.index,
    this.detailed = false,
    this.alignLeft = true,
    this.points,
    this.popup,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var style = detailed && player.leftAt != null
        ? TextStyle(decoration: .lineThrough)
        : null;
    if (index < 0) {
      style = TextStyle(
        color: Theme.of(context).colorScheme.secondary,
        fontStyle: FontStyle.italic,
      );
    }

    return ListTile(
      onTap: onTap,
      title: getTitledPlayerName(context, player.name, style: style),
      subtitle: index < 0
          ? Text(index == -1 ? '(automatic)' : '(requested)')
          : Wrap(
              spacing: 5,
              crossAxisAlignment: .center,
              children: [
                Text(
                  '#${index + 1}',
                  style: TextStyle(
                    fontFamily: 'RobotoMono',
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                MyBadge(player.getRatingText(detailed), variant: .tertiary),
                if (detailed && player.leftAt != null)
                  MyBadge(
                    'withdrawn ${player.leftAt == 0 ? '' : 'after round ${player.leftAt}'}',
                  ),
                if (detailed && player.joinedAt > 0 && player.leftAt == null)
                  MyBadge('joined after round ${player.joinedAt}'),
              ],
            ),
      leading: alignLeft && index >= 0 ? PlayerIcon(points: points) : null,
      trailing:
          popup ?? (alignLeft || index < 0 ? null : PlayerIcon(points: points)),
    );
  }

  static Text getTitledPlayerName(
    BuildContext ctx,
    String name, {
    TextStyle? style,
    TextAlign? align,
  }) {
    Title? playerTitle = Title.getByName(name);
    if (playerTitle != null) {
      name = name.substring(playerTitle.shortName.length + 1);
    }

    return Text.rich(
      style: style,
      TextSpan(
        style: style,
        children: [
          if (playerTitle != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: .only(right: 5.0),
                child: MediaQuery(
                  // This MediaQuery prevents the badge from being
                  // over-scaled when flutter scales sizes for
                  // bigger device font sizes.
                  data: MediaQuery.of(ctx)
                      .copyWith(textScaler: TextScaler.noScaling),
                  child: MyBadge(
                    variant: .secondary,
                    playerTitle.shortName,
                    equalHeight: false,
                  ),
                ),
              ),
            ),
          TextSpan(text: name, style: style),
        ],
      ),
      textAlign: align,
      maxLines: 3,
      overflow: .ellipsis,
    );
  }
}

class PlayerIcon extends StatelessWidget {
  final double? points;

  const PlayerIcon({super.key, this.points});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        Icon(Icons.person, color: Theme.of(context).colorScheme.secondary),
        if (points != null)
          Text(
            points!.toStringAsFixed(1),
            style: Theme.of(context).textTheme.labelSmall!
                .copyWith(color: Theme.of(context).colorScheme.primary),
          ),
      ],
    );
  }
}
