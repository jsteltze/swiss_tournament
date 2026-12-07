import 'package:js_flutter/components/flip_animation.dart';
import 'package:material_ui/material_ui.dart';

class ResultTile extends StatelessWidget {
  final String result;

  const ResultTile({super.key, required this.result});

  @override
  Widget build(BuildContext context) => FlipAnimation(
    child: Container(
      key: ValueKey(result.isEmpty ? 'vs' : result),
      width: MediaQuery.of(context).textScaler.scale(50.0),
      height: MediaQuery.of(context).textScaler.scale(50.0),
      decoration: BoxDecoration(
        shape: .circle,
        color: result.isEmpty
            ? Theme.of(context).colorScheme.surfaceContainer
            : Theme.of(context).focusColor,
      ),

      child: Center(
        child: Text(
          result.isEmpty ? 'vs' : result.replaceAll('0.5', '\u{00BD}'),
          style: TextStyle(
            fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
            color: Theme.of(context).colorScheme.primary,
            fontWeight: .bold,
          ),
        ),
      ),
    ),
  );
}
