import 'package:adair_flutter_lib/widgets/adair_flutter_lib_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/main.dart';
import 'package:mockito/mockito.dart';

import '../../../adair-flutter-lib/test/test_utils/testable.dart';
import 'stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers.create();
    when(managers.lib.appConfig.colorAppTheme).thenReturn(Colors.green);
    when(managers.lib.appConfig.themeMode).thenReturn(() => ThemeMode.dark);
  });

  Future<ThemeData> darkTheme(WidgetTester tester) async {
    final app = ActivityLogState().build(await buildContext(tester));
    return (app as AdairFlutterLibApp).darkTheme!;
  }

  testWidgets("Text cursor and selection use the app color in dark mode", (
    tester,
  ) async {
    await pumpContext(
      tester,
      (_) => const Material(child: TextField(autofocus: true)),
      theme: await darkTheme(tester),
    );
    await tester.pumpAndSettle();

    final text = tester.widget<EditableText>(find.byType(EditableText));
    expect(text.cursorColor, isSameColorAs(Colors.green));
    expect(
      text.selectionColor?.withValues(alpha: 1),
      isSameColorAs(Colors.green),
    );
  });

  testWidgets("Selected radio uses the app color in dark mode", (tester) async {
    final fillColor = (await darkTheme(tester)).radioTheme.fillColor;
    expect(
      fillColor?.resolve({WidgetState.selected}),
      isSameColorAs(Colors.green),
    );
  });

  testWidgets("Unselected radio uses the default color in dark mode", (
    tester,
  ) async {
    expect((await darkTheme(tester)).radioTheme.fillColor?.resolve({}), isNull);
  });
}
