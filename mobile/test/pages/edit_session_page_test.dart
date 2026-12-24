import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/model/session.dart';
import 'package:mobile/pages/edit_session_page.dart';
import 'package:mockito/mockito.dart';
import 'package:timezone/timezone.dart';

import '../../../../adair-flutter-lib/test/test_utils/finder.dart';
import '../../../../adair-flutter-lib/test/test_utils/testable.dart';
import '../../../../adair-flutter-lib/test/test_utils/widget.dart';
import '../stubbed_managers.dart';

void main() {
  late StubbedManagers managers;
  late Activity activity;

  TZDateTime january(int day, int hour, [int minute = 0, int second = 0]) {
    return TZDateTime(
      TimeManager.get.currentLocation.value,
      2020,
      1,
      day,
      hour,
      minute,
      second,
    );
  }

  setUp(() {
    managers = StubbedManagers.create();
    managers.lib.stubCurrentTime(january(15, 12));

    when(
      managers.dataManager.getOverlappingSession(any),
    ).thenAnswer((_) => Future.value(null));

    activity = ActivityBuilder("Run").build;
  });

  Session buildSession(TZDateTime start, TZDateTime? end) {
    return (SessionBuilder(activity.id)
          ..startTimestamp = start.millisecondsSinceEpoch
          ..endTimestamp = end?.millisecondsSinceEpoch)
        .build;
  }

  Future<void> pumpPage(WidgetTester tester, [Session? session]) async {
    await pumpContext(
      tester,
      (_) => EditSessionPage(activity: activity, editingSession: session),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pickDay(WidgetTester tester, String label, String day) async {
    await tapAndSettle(tester, find.text(label));
    await tapAndSettle(tester, find.text(day));
    await tapAndSettle(tester, find.text("OK"));
  }

  Session verifyUpdated() {
    return verify(
          managers.dataManager.updateSession(captureAny),
        ).captured.single
        as Session;
  }

  testWidgets("New session defaults to the current date and time", (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text("New Run Session"), findsOneWidget);
    expect(find.text("Jan 15, 2020"), findsNWidgets(2));
    expect(find.text("12:00 PM"), findsNWidgets(2));
    expect(find.text("DELETE"), findsNothing);
  });

  testWidgets("Editing shows the session's dates and times", (tester) async {
    await pumpPage(tester, buildSession(january(10, 9), january(11, 10, 30)));

    expect(find.text("Edit Run Session"), findsOneWidget);
    expect(find.text("Jan 10, 2020"), findsOneWidget);
    expect(find.text("9:00 AM"), findsOneWidget);
    expect(find.text("Jan 11, 2020"), findsOneWidget);
    expect(find.text("10:30 AM"), findsOneWidget);
  });

  testWidgets("Saving a new session adds it", (tester) async {
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Start time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "12",
      oldMinute: "00",
      newHour: "9",
      newMinute: "15",
    );
    await tapAndSettle(tester, find.text("SAVE"));

    final session =
        verify(managers.dataManager.addSession(captureAny)).captured.single
            as Session;
    expect(session.activityId, activity.id);
    expect(session.startDateTime, january(15, 9, 15));
    expect(session.endDateTime, january(15, 12));
    expect(session.isBanked, isFalse);
    verifyNever(managers.dataManager.updateSession(any));
    expect(find.byType(EditSessionPage), findsNothing);
  });

  testWidgets("Saving without changes keeps the exact timestamps", (
    tester,
  ) async {
    final session = buildSession(january(10, 9, 0, 12), january(10, 9, 5, 47));
    await pumpPage(tester, session);

    await tapAndSettle(tester, find.text("SAVE"));

    final updated = verifyUpdated();
    expect(updated.startTimestamp, session.startTimestamp);
    expect(updated.endTimestamp, session.endTimestamp);
  });

  testWidgets("Changing the times saves them", (tester) async {
    await pumpPage(tester, buildSession(january(10, 9), january(10, 10)));

    await tapAndSettle(tester, find.text("Start time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "9",
      oldMinute: "00",
      newHour: "8",
      newMinute: "20",
    );
    await tapAndSettle(tester, find.text("End time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "10",
      oldMinute: "00",
      newHour: "3",
      newMinute: "45",
      am: false,
    );
    expect(find.text("8:20 AM"), findsOneWidget);
    expect(find.text("3:45 PM"), findsOneWidget);
    await tapAndSettle(tester, find.text("SAVE"));

    final updated = verifyUpdated();
    expect(updated.startDateTime, january(10, 8, 20));
    expect(updated.endDateTime, january(10, 15, 45));
  });

  testWidgets("Changing only a time keeps the timestamp's seconds", (
    tester,
  ) async {
    await pumpPage(
      tester,
      buildSession(january(10, 9, 0, 12), january(10, 10, 0, 47)),
    );

    await tapAndSettle(tester, find.text("End time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "10",
      oldMinute: "00",
      newHour: "11",
      newMinute: "30",
    );
    await tapAndSettle(tester, find.text("SAVE"));

    final updated = verifyUpdated();
    expect(updated.startDateTime, january(10, 9, 0, 12));
    expect(updated.endDateTime, january(10, 11, 30, 47));
  });

  testWidgets("Changing the dates keeps the times", (tester) async {
    await pumpPage(tester, buildSession(january(10, 9), january(10, 10)));

    await pickDay(tester, "End date", "12");
    await pickDay(tester, "Start date", "11");
    expect(find.text("Jan 11, 2020"), findsOneWidget);
    expect(find.text("Jan 12, 2020"), findsOneWidget);
    await tapAndSettle(tester, find.text("SAVE"));

    final updated = verifyUpdated();
    expect(updated.startDateTime, january(11, 9));
    expect(updated.endDateTime, january(12, 10));
  });

  testWidgets("Cancelling the pickers changes nothing", (tester) async {
    final session = buildSession(january(10, 9), january(10, 10));
    await pumpPage(tester, session);

    for (final label in ["Start date", "Start time", "End date", "End time"]) {
      await tapAndSettle(tester, find.text(label));
      await tapAndSettle(tester, find.text("CANCEL"));
    }
    await tapAndSettle(tester, find.text("SAVE"));

    final updated = verifyUpdated();
    expect(updated.startTimestamp, session.startTimestamp);
    expect(updated.endTimestamp, session.endTimestamp);
  });

  testWidgets("Dates can't be set to the future", (tester) async {
    final now = DateTime.now();
    managers.lib.stubCurrentTime(now);
    await pumpPage(tester);

    for (final label in ["Start date", "End date"]) {
      await tapAndSettle(tester, find.text(label));
      expect(
        DateUtils.dateOnly(
          tester
              .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
              .lastDate,
        ),
        DateUtils.dateOnly(now),
      );
      await tapAndSettle(tester, find.text("CANCEL"));
    }
  });

  testWidgets("Start date after end date is invalid", (tester) async {
    await pumpPage(tester, buildSession(january(10, 9), january(10, 10)));

    await pickDay(tester, "Start date", "12");
    await tapAndSettle(tester, find.text("SAVE"));

    expect(find.text("Start date cannot come after end date"), findsOneWidget);
    verifyNever(managers.dataManager.updateSession(any));
  });

  testWidgets("Start time after end time is invalid", (tester) async {
    await pumpPage(tester, buildSession(january(10, 9), january(10, 10)));

    await tapAndSettle(tester, find.text("Start time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "9",
      oldMinute: "00",
      newHour: "11",
      newMinute: "00",
    );
    await tapAndSettle(tester, find.text("SAVE"));

    expect(find.text("Start time cannot come after end time"), findsOneWidget);
    verifyNever(managers.dataManager.updateSession(any));
  });

  testWidgets("Start time equal to end time is invalid", (tester) async {
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("SAVE"));

    expect(find.text("End time cannot equal start time"), findsOneWidget);
    verifyNever(managers.dataManager.addSession(any));
  });

  testWidgets("Start time in the future is invalid", (tester) async {
    await pumpPage(tester, buildSession(january(15, 9), null));

    await tapAndSettle(tester, find.text("Start time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "9",
      oldMinute: "00",
      newHour: "1",
      newMinute: "00",
      am: false,
    );
    await tapAndSettle(tester, find.text("SAVE"));

    expect(find.text("Start time cannot be in the future"), findsOneWidget);
    verifyNever(managers.dataManager.updateSession(any));
  });

  testWidgets("End time in the future is invalid", (tester) async {
    await pumpPage(tester, buildSession(january(15, 9), january(15, 10)));

    await tapAndSettle(tester, find.text("End time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "10",
      oldMinute: "00",
      newHour: "1",
      newMinute: "00",
      am: false,
    );
    await tapAndSettle(tester, find.text("SAVE"));

    expect(find.text("End time cannot be in the future"), findsOneWidget);
    verifyNever(managers.dataManager.updateSession(any));
  });

  testWidgets("End pickers are disabled for an in progress session", (
    tester,
  ) async {
    await pumpPage(tester, buildSession(january(15, 9), null));

    expect(
      find.text(
        "End date and time cannot be modified for in progress sessions",
      ),
      findsOneWidget,
    );

    for (final label in ["End date", "End time"]) {
      await tapAndSettle(tester, find.text(label));
      expect(find.text("OK"), findsNothing);
    }
  });

  testWidgets("Saving an in progress session keeps it in progress", (
    tester,
  ) async {
    await pumpPage(tester, buildSession(january(15, 9), null));

    await tapAndSettle(tester, find.text("Start time"));
    await pickTimeAndSettle(
      tester,
      oldHour: "9",
      oldMinute: "00",
      newHour: "8",
      newMinute: "00",
    );
    await tapAndSettle(tester, find.text("SAVE"));

    final updated = verifyUpdated();
    expect(updated.startDateTime, january(15, 8));
    expect(updated.inProgress, isTrue);
  });

  testWidgets("Overlapping session shows its times", (tester) async {
    when(managers.dataManager.getOverlappingSession(any)).thenAnswer(
      (_) => Future.value(buildSession(january(9, 7), january(9, 8))),
    );
    await pumpPage(tester, buildSession(january(10, 9), january(10, 10)));

    await tapAndSettle(tester, find.text("SAVE"));

    expect(find.substring("Jan 9, 7:00 AM - 8:00 AM"), findsOneWidget);
    verifyNever(managers.dataManager.updateSession(any));
    expect(find.byType(EditSessionPage), findsOneWidget);
  });

  testWidgets("Overlapping in progress session is labelled", (tester) async {
    when(
      managers.dataManager.getOverlappingSession(any),
    ).thenAnswer((_) => Future.value(buildSession(january(9, 7), null)));
    await pumpPage(tester, buildSession(january(10, 9), january(10, 10)));

    await tapAndSettle(tester, find.text("SAVE"));

    expect(find.substring("Jan 9, 7:00 AM (In progress)"), findsOneWidget);
    verifyNever(managers.dataManager.updateSession(any));
  });

  testWidgets("Banked checkbox is saved", (tester) async {
    await pumpPage(tester, buildSession(january(10, 9), january(10, 10)));

    await tapAndSettle(tester, find.byType(Checkbox));
    await tapAndSettle(tester, find.text("SAVE"));

    expect(verifyUpdated().isBanked, isTrue);
  });

  testWidgets("Deleting removes the session", (tester) async {
    final session = buildSession(january(10, 9), january(10, 10));
    await pumpPage(tester, session);

    await tapAndSettle(tester, find.text("DELETE"));
    await tapAndSettle(tester, find.text("DELETE").last);

    verify(managers.dataManager.deleteSession(session)).called(1);
  });
}
