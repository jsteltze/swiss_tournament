import 'package:js_flutter/components/badge.dart';
import 'package:material_ui/material_ui.dart';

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
    final knownTitles = ['GM', 'IM', 'FM', 'CM', 'WGM', 'WIM', 'WFM', 'WCM'];
    String playerName = player.name;
    String? playerTitle;
    for (final title in knownTitles) {
      if (playerName.startsWith('$title ')) {
        playerName = playerName.substring(title.length + 1);
        playerTitle = title;
        break;
      }
    }

    return ListTile(
      onTap: onTap,
      title: Wrap(
        spacing: 5,
        children: [
          if (playerTitle != null) MyBadge(variant: .secondary, playerTitle),
          Text(
            playerName,
            style: style,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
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
                    'withdrawn ${player.leftAt == 0 ? '' : '(round ${player.leftAt})'}',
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
