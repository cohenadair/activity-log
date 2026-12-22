import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/model/session.dart';
import 'package:mobile/pages/fullscreen_activity_page.dart';
import 'package:mobile/widgets/activity_list_tile.dart';
import 'package:mockito/mockito.dart';

import '../../../../adair-flutter-lib/test/test_utils/testable.dart';
import '../../../../adair-flutter-lib/test/test_utils/widget.dart';
import '../stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers.create();

    when(
      managers.preferencesManager.largestDurationUnitStream,
    ).thenAnswer((_) => const Stream.empty());
    when(
      managers.preferencesManager.largestDurationUnit,
    ).thenReturn(DurationUnit.hours);

    when(
      managers.dataManager.activitiesUpdatedStream,
    ).thenAnswer((_) => const Stream.empty());
    when(
      managers.dataManager.activity(any),
    ).thenAnswer((_) => Future.value(ActivityBuilder("Test").build));
    when(
      managers.dataManager.inProgressSession(any),
    ).thenAnswer((_) => Future.value(null));

    when(
      managers.lib.subscriptionManager.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(managers.lib.subscriptionManager.isFree).thenReturn(true);
    when(managers.lib.subscriptionManager.isPro).thenReturn(false);
  });

  testWidgets("Expand button opens full screen activity", (tester) async {
    await tester.pumpWidget(
      Testable(
        (_) => Material(
          child: ActivityListTile(
            model: ActivityListTileModel(ActivityBuilder("Test").build),
            onTap: (_) {},
            onTapStartSession: () {},
            onTapEndSession: () {},
          ),
        ),
      ),
    );

    await tapAndSettle(tester, find.byIcon(Icons.fullscreen));
    expect(find.byType(FullscreenActivityPage), findsOneWidget);
  });

  testWidgets("updatesWidget callback fires when activity is running", (
    tester,
  ) async {
    await pumpContext(
      tester,
      (_) => ActivityListTile(
        model: ActivityListTileModel(ActivityBuilder("Test").build)
          ..currentSession = SessionBuilder("id").build,
        onTap: (_) {},
        onTapStartSession: () {},
        onTapEndSession: () {},
      ),
    );

    await tester.pump(const Duration(milliseconds: 1100));
  });
}
