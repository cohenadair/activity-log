import 'package:adair_flutter_lib/widgets/pro_chip_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/my_page.dart';
import 'package:mockito/mockito.dart';

import '../../../../adair-flutter-lib/test/test_utils/testable.dart';
import '../stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  setUp(() async {
    managers = await StubbedManagers.create();

    when(
      managers.subscriptionManager.stream,
    ).thenAnswer((_) => const Stream.empty());
  });

  testWidgets("No leading widget when showLeadingProButton is false", (
    tester,
  ) async {
    await pumpContext(
      tester,
      (_) => MyPage(
        appBarStyle: MyPageAppBarStyle(
          title: "Test",
          showLeadingProButton: false,
        ),
        child: const SizedBox(),
      ),
    );

    expect(find.byType(ProChipButton), findsNothing);
  });

  testWidgets(
    "Leading ProChipButton shown when showLeadingProButton is true and user is free",
    (tester) async {
      when(managers.subscriptionManager.isPro).thenReturn(false);

      await pumpContext(
        tester,
        (_) => MyPage(
          appBarStyle: MyPageAppBarStyle(
            title: "Test",
            showLeadingProButton: true,
          ),
          child: const SizedBox(),
        ),
      );

      expect(find.byType(ProChipButton), findsOneWidget);
    },
  );

  testWidgets("Leading uses provided widget and ignores showLeadingProButton", (
    tester,
  ) async {
    await pumpContext(
      tester,
      (_) => MyPage(
        appBarStyle: MyPageAppBarStyle(
          title: "Test",
          showLeadingProButton: true,
          leading: const Icon(Icons.close),
        ),
        child: const SizedBox(),
      ),
    );

    expect(find.byType(ProChipButton), findsNothing);
  });

  testWidgets("Status bar style is set without an app bar", (tester) async {
    await pumpContext(tester, (_) => const MyPage(child: SizedBox()));
    var style = tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.descendant(
            of: find.byType(MyPage),
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          ),
        )
        .value;
    expect(style.statusBarIconBrightness, Brightness.dark);
    expect(style.systemNavigationBarIconBrightness, isNull);
  });
}
