import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension WidgetTesterX on WidgetTester {
  Future<void> clickButton(String label, [int milliseconds = 500]) async {
    final button = find.text(label);
    await tap(button);
    await pump();
    await pump(Duration(milliseconds: milliseconds));
  }

  Future<void> clickFAB(String tooltip, [int milliseconds = 500]) async {
    final fab = find.byTooltip(tooltip);
    await tap(fab);
    await pump();
    await pump(Duration(milliseconds: milliseconds));
  }

  Future<void> back() async {
    await pageBack();
    await pump();
    await pump(const Duration(milliseconds: 500));
  }

  Future<void> checkSnackbar(String label) async {
    expect(find.text(label), findsAtLeastNWidgets(1));
    // Clear active SnackBars via ScaffoldMessenger
    ScaffoldMessenger.of(element(find.text(label))).clearSnackBars();
    await pumpAndSettle();
  }
}
