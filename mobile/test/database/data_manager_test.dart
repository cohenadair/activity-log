import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/model/gen/adair_flutter_lib.pb.dart';
import 'package:adair_flutter_lib/utils/date_range.dart';
import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/database/data_manager.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/model/report.dart';
import 'package:mobile/model/session.dart';
import 'package:mockito/mockito.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../adair-flutter-lib/test/test_utils/async.dart';
import '../../../../adair-flutter-lib/test/test_utils/testable.dart';
import '../mocks/mocks.mocks.dart';
import '../stubbed_managers.dart';

void main() {
  late StubbedManagers managers;
  late MockDatabase database;

  setUp(() async {
    managers = StubbedManagers.create();

    final batch = MockBatch();
    when(
      batch.commit(noResult: anyNamed("noResult")),
    ).thenAnswer((_) => Future.value([]));
    when(batch.rawUpdate(any, any)).thenAnswer((_) {});

    database = MockDatabase();
    when(database.batch()).thenReturn(batch);
    when(database.rawQuery(any, any)).thenAnswer((_) => Future.value([]));

    when(
      managers.preferencesManager.largestDurationUnit,
    ).thenReturn(DurationUnit.days);
    when(
      managers.preferencesManager.homeDateRange,
    ).thenReturn(DateRange(period: DateRange_Period.allDates));

    DataManager.reset();
    await DataManager.get.init(database);
  });

  void stubActivities(List<Map<String, dynamic>> result) {
    when(
      database.rawQuery("SELECT * FROM activity"),
    ).thenAnswer((_) => Future.value(result));
  }

  void stubOverlappingSessions(
    String activityId,
    DateRange dateRange,
    List<Map<String, dynamic>> result,
  ) {
    final startMs = dateRange.startMs;
    final endMs = dateRange.endMs;
    when(
      database.rawQuery(
        """
          SELECT * FROM session
            WHERE activity_id = ?
            AND start_timestamp < ?
            AND (end_timestamp IS NULL OR end_timestamp > ?)
            AND is_banked = 0
            ORDER BY start_timestamp
          """,
        [activityId, endMs, startMs],
      ),
    ).thenAnswer((_) => Future.value(result));
  }

  Map<String, dynamic> buildSession(
    String activityId,
    DateTime start,
    DateTime end,
  ) {
    return (SessionBuilder(activityId)
          ..startTimestamp = start.millisecondsSinceEpoch
          ..endTimestamp = end.millisecondsSinceEpoch)
        .build
        .toMap();
  }

  Future<void> assertSummarizedActivities({
    required DateTime startDate,
    required DateTime endDate,
    required List<DateRange> sessionRangeList,
    required int expectedLength,
    required Duration expectedDuration,
  }) async {
    final dateRange = DateRange(
      startTimestamp: Int64(
        TimeManager.get.dateTimeToTz(startDate).millisecondsSinceEpoch,
      ),
      endTimestamp: Int64(
        TimeManager.get.dateTimeToTz(endDate).millisecondsSinceEpoch,
      ),
    );

    final activity = ActivityBuilder("").build;

    stubActivities([activity.toMap()]);
    stubOverlappingSessions(
      activity.id,
      dateRange,
      sessionRangeList.map((DateRange dateRange) {
        return buildSession(
          activity.id,
          dateRange.startDate,
          dateRange.endDate,
        );
      }).toList(),
    );

    final result = await DataManager.get.getSummarizedActivities(dateRange);

    expect(result.activities.length, equals(expectedLength));
    if (expectedLength > 0) {
      expect(result.activities[0].totalDuration, equals(expectedDuration));
    }
  }

  test("No activities", () async {
    stubActivities([]);
    final dateRange = DateRange(
      startTimestamp: Int64(TimeManager.get.currentTimestamp),
      endTimestamp: Int64(TimeManager.get.currentTimestamp),
    );
    final result = await DataManager.get.getSummarizedActivities(dateRange);
    expect(result.activities, isEmpty);
    expect(result.longestSession, isNull);
    expect(result.mostFrequentActivity, isNull);
  });

  test("Activities provided as parameter", () async {
    final dateRange = DateRange(
      startTimestamp: Int64(
        TimeManager.get.dateTimeFromValues(2018, 1, 1).millisecondsSinceEpoch,
      ),
      endTimestamp: Int64(
        TimeManager.get.dateTimeFromValues(2018, 2, 1).millisecondsSinceEpoch,
      ),
    );

    final activity = ActivityBuilder("").build;

    stubActivities([activity.toMap()]);
    stubOverlappingSessions(activity.id, dateRange, [
      buildSession(
        activity.id,
        TimeManager.get.dateTimeFromValues(2018, 1, 15, 5),
        TimeManager.get.dateTimeFromValues(2018, 1, 15, 7),
      ),
    ]);

    var result = await DataManager.get.getSummarizedActivities(dateRange, [
      activity,
    ]);

    expect(result.activities, isNotNull);
    expect(result.activities.length, equals(1));
    expect(
      result.activities[0].totalDuration,
      equals(const Duration(hours: 2)),
    );

    // Non-null input, 0 length.
    stubActivities([activity.toMap()]);
    result = await DataManager.get.getSummarizedActivities(dateRange, []);

    expect(result.activities, isNotNull);
    expect(result.activities.length, equals(1));
    expect(
      result.activities[0].totalDuration,
      equals(const Duration(hours: 2)),
    );
  });

  test("getSummarizedActivity matches getSummarizedActivities entry", () async {
    final dateRange = DateRange(
      startTimestamp: Int64(
        TimeManager.get.dateTimeFromValues(2018, 1, 1).millisecondsSinceEpoch,
      ),
      endTimestamp: Int64(
        TimeManager.get.dateTimeFromValues(2018, 2, 1).millisecondsSinceEpoch,
      ),
    );

    final activity = ActivityBuilder("").build;

    stubActivities([activity.toMap()]);
    stubOverlappingSessions(activity.id, dateRange, [
      buildSession(
        activity.id,
        TimeManager.get.dateTimeFromValues(2018, 1, 15, 5),
        TimeManager.get.dateTimeFromValues(2018, 1, 15, 7),
      ),
    ]);

    final listResult = await DataManager.get.getSummarizedActivities(
      dateRange,
      [activity],
    );
    final singleResult = await DataManager.get.getSummarizedActivity(
      activity,
      dateRange,
    );

    expect(singleResult.value, equals(listResult.activities[0].value));
    expect(
      singleResult.totalDuration,
      equals(listResult.activities[0].totalDuration),
    );
    expect(
      singleResult.sessionCount,
      equals(listResult.activities[0].sessionCount),
    );
  });

  test(
    "getSummarizedActivity with null dateRange returns all sessions",
    () async {
      final activity = ActivityBuilder("").build;

      stubActivities([activity.toMap()]);
      when(
        database.rawQuery(
          """
          SELECT * FROM session
            WHERE activity_id = ?
            AND is_banked = 0
            ORDER BY start_timestamp
          """,
          [activity.id],
        ),
      ).thenAnswer(
        (_) => Future.value([
          buildSession(
            activity.id,
            TimeManager.get.dateTimeFromValues(2018, 1, 15, 5),
            TimeManager.get.dateTimeFromValues(2018, 1, 15, 7),
          ),
        ]),
      );

      final result = await DataManager.get.getSummarizedActivity(
        activity,
        null,
      );

      expect(result.value, equals(activity));
      expect(result.sessionCount, equals(1));
      expect(result.totalDuration, equals(const Duration(hours: 2)));
    },
  );

  test("Session start outside range, session end inside range", () async {
    await assertSummarizedActivities(
      startDate: TimeManager.get.dateTimeFromValues(2018, 1, 15, 4, 30),
      endDate: TimeManager.get.dateTimeFromValues(2018, 1, 16, 4, 30),
      sessionRangeList: [
        DateRange(
          startTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 15, 2, 30)
                .millisecondsSinceEpoch,
          ),
          endTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 15, 7, 30)
                .millisecondsSinceEpoch,
          ),
        ),
      ],
      expectedLength: 1,
      expectedDuration: const Duration(hours: 3),
    );
  });

  test("Session start inside range, session end outside range", () async {
    await assertSummarizedActivities(
      startDate: TimeManager.get.dateTimeFromValues(2018, 1, 15, 4, 30),
      endDate: TimeManager.get.dateTimeFromValues(2018, 1, 16, 4, 30),
      sessionRangeList: [
        DateRange(
          startTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 16, 2, 30)
                .millisecondsSinceEpoch,
          ),
          endTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 16, 7, 30)
                .millisecondsSinceEpoch,
          ),
        ),
      ],
      expectedLength: 1,
      expectedDuration: const Duration(hours: 2),
    );
  });

  test("Session start outside range, session end outside range", () async {
    await assertSummarizedActivities(
      startDate: TimeManager.get.dateTimeFromValues(2018, 1, 15, 4, 30),
      endDate: TimeManager.get.dateTimeFromValues(2018, 1, 16, 4, 30),
      sessionRangeList: [
        DateRange(
          startTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 15, 2, 30)
                .millisecondsSinceEpoch,
          ),
          endTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 16, 7, 30)
                .millisecondsSinceEpoch,
          ),
        ),
      ],
      expectedLength: 1,
      expectedDuration: const Duration(days: 1),
    );
  });

  test("Session start inside range, session end inside range", () async {
    await assertSummarizedActivities(
      startDate: TimeManager.get.dateTimeFromValues(2018, 1, 15, 4, 30),
      endDate: TimeManager.get.dateTimeFromValues(2018, 1, 16, 4, 30),
      sessionRangeList: [
        DateRange(
          startTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 15, 8, 30)
                .millisecondsSinceEpoch,
          ),
          endTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 15, 20, 30)
                .millisecondsSinceEpoch,
          ),
        ),
      ],
      expectedLength: 1,
      expectedDuration: const Duration(hours: 12),
    );
  });

  test("Session start outside range, session end == range start", () async {
    await assertSummarizedActivities(
      startDate: TimeManager.get.dateTimeFromValues(2018, 1, 15, 4, 30),
      endDate: TimeManager.get.dateTimeFromValues(2018, 1, 16, 4, 30),
      sessionRangeList: [
        DateRange(
          startTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 14, 8, 30)
                .millisecondsSinceEpoch,
          ),
          endTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 15, 4, 30)
                .millisecondsSinceEpoch,
          ),
        ),
      ],
      expectedLength: 1,
      expectedDuration: const Duration(),
    );
  });

  test("Session start == range end, session end outside range", () async {
    await assertSummarizedActivities(
      startDate: TimeManager.get.dateTimeFromValues(2018, 1, 15, 4, 30),
      endDate: TimeManager.get.dateTimeFromValues(2018, 1, 16, 4, 30),
      sessionRangeList: [
        DateRange(
          startTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 16, 4, 30)
                .millisecondsSinceEpoch,
          ),
          endTimestamp: Int64(
            TimeManager.get
                .dateTimeFromValues(2018, 1, 18, 4, 30)
                .millisecondsSinceEpoch,
          ),
        ),
      ],
      expectedLength: 1,
      expectedDuration: const Duration(),
    );
  });

  test("Combination of all with multiple activities", () async {
    final dateRange = DateRange(
      startTimestamp: Int64(
        TimeManager.get.dateTimeFromValues(2018, 1, 1).millisecondsSinceEpoch,
      ),
      endTimestamp: Int64(
        TimeManager.get.dateTimeFromValues(2018, 2, 1).millisecondsSinceEpoch,
      ),
    );

    final activities = [
      ActivityBuilder("Activity 1").build,
      ActivityBuilder("Activity 3").build,
      ActivityBuilder("Activity 0").build,
      ActivityBuilder("Activity 2").build,
      ActivityBuilder("Activity 4").build,
    ];

    stubActivities(
      activities.map((Activity activity) => activity.toMap()).toList(),
    );

    stubOverlappingSessions(activities[0].id, dateRange, [
      buildSession(
        activities[0].id,
        TimeManager.get.dateTimeFromValues(2017, 12, 31, 22),
        TimeManager.get.dateTimeFromValues(2018, 1, 1, 4),
      ), // Expected 4 hours
      buildSession(
        activities[0].id,
        TimeManager.get.dateTimeFromValues(2018, 1, 14, 12),
        TimeManager.get.dateTimeFromValues(2018, 1, 14, 15),
      ), // Expected 3 hours
      buildSession(
        activities[0].id,
        TimeManager.get.dateTimeFromValues(2018, 1, 31, 15),
        TimeManager.get.dateTimeFromValues(2018, 2, 1, 15),
      ), // Expected 9 hours
    ]);

    stubOverlappingSessions(activities[1].id, dateRange, [
      buildSession(
        activities[1].id,
        TimeManager.get.dateTimeFromValues(2018, 1, 9, 9),
        TimeManager.get.dateTimeFromValues(2018, 1, 9, 17),
      ), // Expected 8 hours
    ]);

    stubOverlappingSessions(activities[2].id, dateRange, [
      buildSession(
        activities[2].id,
        TimeManager.get.dateTimeFromValues(2018, 1, 1),
        TimeManager.get.dateTimeFromValues(2018, 1, 1, 15),
      ), // Expected 15 hours
      buildSession(
        activities[2].id,
        TimeManager.get.dateTimeFromValues(2018, 1, 20, 12),
        TimeManager.get.dateTimeFromValues(2018, 1, 20, 24),
      ), // Expected 12 hours
      buildSession(
        activities[2].id,
        TimeManager.get.dateTimeFromValues(2018, 1, 31, 15),
        TimeManager.get.dateTimeFromValues(2018, 2, 1),
      ), // Expected 9 hours
    ]);

    stubOverlappingSessions(activities[3].id, dateRange, [
      buildSession(
        activities[3].id,
        TimeManager.get.dateTimeFromValues(2018, 1, 1),
        TimeManager.get.dateTimeFromValues(2018, 2, 1),
      ), // Expected 31 days
    ]);

    stubOverlappingSessions(activities[4].id, dateRange, []);

    final result = await DataManager.get.getSummarizedActivities(dateRange);

    expect(result.activities, isNotNull);
    expect(result.activities.length, equals(5));

    // Should be sorted alphabetically and have the correct duration.

    expect(result.activities[0].value.name, equals(activities[2].name));
    expect(
      result.activities[0].totalDuration,
      equals(const Duration(hours: 36)),
    );

    expect(result.activities[1].value.name, equals(activities[0].name));
    expect(
      result.activities[1].totalDuration,
      equals(const Duration(hours: 16)),
    );

    expect(result.activities[2].value.name, equals(activities[3].name));
    expect(
      result.activities[2].totalDuration,
      equals(const Duration(days: 31)),
    );

    expect(result.activities[3].value.name, equals(activities[1].name));
    expect(
      result.activities[3].totalDuration,
      equals(const Duration(hours: 8)),
    );

    expect(result.activities[4].value.name, equals(activities[4].name));
    expect(result.activities[4].totalDuration, equals(const Duration()));

    // Last two activities do not have any overlapping sessions.
  });

  test("getInProgressSession returns null", () async {
    when(
      database.rawQuery(any, any),
    ).thenAnswer((_) => Future.value(List.empty()));
    expect(await DataManager.get.inProgressSession("id"), isNull);
  });

  test("getInProgressSession returns result", () async {
    when(database.rawQuery(any, any)).thenAnswer(
      (_) => Future.value([
        (SessionBuilder("")..startTimestamp = 500).build.toMap(),
      ]),
    );
    expect(await DataManager.get.inProgressSession("id"), isNotNull);
  });

  test("Update notifies listeners", () async {
    when(
      database.update(
        any,
        any,
        where: anyNamed("where"),
        whereArgs: anyNamed("whereArgs"),
      ),
    ).thenAnswer((_) => Future.value(1));

    final sub = DataManager.get.activitiesUpdatedStream.listen(
      expectAsync1((_) {}),
    );

    await DataManager.get.updateActivity(ActivityBuilder("").build);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    await sub.cancel();
  });

  test("Failed update doesn't notify listeners", () async {
    when(
      database.update(
        any,
        any,
        where: anyNamed("where"),
        whereArgs: anyNamed("whereArgs"),
      ),
    ).thenAnswer((_) => Future.value(0));

    final sub = DataManager.get.activitiesUpdatedStream.listen(
      expectAsync1((_) {}, count: 0),
    );

    await DataManager.get.updateActivity(ActivityBuilder("").build);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    await sub.cancel();
  });

  test("currentLiveActivityId with no results", () async {
    when(database.rawQuery(any, any)).thenAnswer((_) => Future.value([]));

    String? liveActivityId;
    final logs = await capturePrintStatements(() async {
      liveActivityId = await DataManager.get.currentLiveActivityId("test-id");
    });

    expect(logs.length, 1);
    expect(
      logs.first,
      "D/AL-DataManager: No live activity IDs found for activity test-id",
    );
    expect(liveActivityId, isNull);
  });

  test("currentLiveActivityId returns null if column value is null", () async {
    when(database.rawQuery(any, any)).thenAnswer(
      (_) => Future.value([
        {"current_live_activity_id": null},
      ]),
    );

    expect(await DataManager.get.currentLiveActivityId("test-id"), isNull);
  });

  test(
    "currentLiveActivityId returns first ID if multiple are returned",
    () async {
      when(database.rawQuery(any, any)).thenAnswer(
        (_) => Future.value([
          {"current_live_activity_id": "id-1"},
          {"current_live_activity_id": "id-0"},
        ]),
      );

      String? liveActivityId;
      final logs = await capturePrintStatements(() async {
        liveActivityId = await DataManager.get.currentLiveActivityId("test-id");
      });

      expect(logs.length, 1);
      expect(
        logs.first.contains("Multiple live activity IDs found for activity"),
        isTrue,
      );
      expect(liveActivityId, "id-1");
    },
  );

  testWidgets(
    "startSession requests notification permission for Android pro users",
    (tester) async {
      when(managers.lib.subscriptionManager.isPro).thenReturn(true);
      when(managers.lib.ioWrapper.isAndroid).thenReturn(true);
      when(
        managers.notificationManager.requestPermission(any),
      ).thenAnswer((_) => Future.value(true));

      await DataManager.get.startSession(
        await buildContext(tester),
        ActivityBuilder("Test").build,
      );

      verify(managers.notificationManager.requestPermission(any)).called(1);
    },
  );

  testWidgets("startSession notifies session listeners", (tester) async {
    when(managers.lib.subscriptionManager.isPro).thenReturn(false);

    final streamExpectation = expectLater(
      DataManager.get.sessionStream,
      emits(predicate<SessionEvent>((e) => e.type == .started)),
    );

    await DataManager.get.startSession(
      await buildContext(tester),
      ActivityBuilder("Test").build,
    );

    await streamExpectation;
  });

  test("endSession uses passed in timestamp", () async {
    final batch = MockBatch();
    when(batch.rawUpdate(any, any)).thenAnswer((_) {});
    when(batch.commit()).thenAnswer((_) => Future.value([]));

    when(database.batch()).thenReturn(batch);

    final activity = (ActivityBuilder(
      "Test",
    )..currentSessionId = "session-id").build;
    await DataManager.get.endSession(activity, 5000);

    final result = verify(batch.rawUpdate(any, captureAny));
    result.called(greaterThan(0));
    expect(result.captured.first[0], 5000);
    expect(result.captured.first[1], "session-id");
  });

  test("endSession uses current timestamp", () async {
    when(managers.lib.timeManager.currentTimestamp).thenReturn(1000);

    final batch = MockBatch();
    when(batch.rawUpdate(any, any)).thenAnswer((_) {});
    when(batch.commit()).thenAnswer((_) => Future.value([]));

    when(database.batch()).thenReturn(batch);

    final activity = (ActivityBuilder(
      "Test",
    )..currentSessionId = "session-id").build;
    await DataManager.get.endSession(activity);

    final result = verify(batch.rawUpdate(any, captureAny));
    result.called(greaterThan(0));
    expect(result.captured.first[0], 1000);
    expect(result.captured.first[1], "session-id");
  });

  test(
    "endSession logs a debug message if ended session can't be found",
    () async {
      final logs = await capturePrintStatements(() async {
        await DataManager.get.endSession(
          (ActivityBuilder("Test")..currentSessionId = "session-id").build,
        );
      });
      expect(logs.length, 1);
      expect(logs.first.startsWith("D/"), isTrue);
      expect(logs.first.contains("Cannot find ended session"), isTrue);
    },
  );

  test("endSession notifies session listeners when session is ended", () async {
    when(
      database.rawQuery(any, any),
    ).thenAnswer((_) => Future.value([SessionBuilder("id").build.toMap()]));

    final streamExpectation = expectLater(
      DataManager.get.sessionStream,
      emits(predicate<SessionEvent>((e) => e.type == .ended)),
    );

    final logs = await capturePrintStatements(() async {
      await DataManager.get.endSession(
        (ActivityBuilder("Test")..currentSessionId = "session-id").build,
      );
    });

    expect(logs, isEmpty);
    await streamExpectation;
  });

  test("deleteSession notifies session listeners", () async {
    final streamExpectation = expectLater(
      DataManager.get.sessionStream,
      emits(predicate<SessionEvent>((e) => e.type == .deleted)),
    );

    await DataManager.get.deleteSession(SessionBuilder("id").build);
    await streamExpectation;
  });

  test("addSession notifies the listeners of the session's activity", () async {
    when(database.insert(any, any)).thenAnswer((_) => Future.value(1));

    var otherEvents = 0;
    final otherSub = DataManager.get
        .getSessionsUpdatedStream("other-id")
        .listen((_) => otherEvents++);
    final streamExpectation = expectLater(
      DataManager.get.getSessionsUpdatedStream("id"),
      emits(predicate<SessionEvent>((e) => e.type == .added)),
    );

    DataManager.get.addSession(SessionBuilder("id").build);

    await streamExpectation;
    expect(otherEvents, 0);
    await otherSub.cancel();
  });

  test("getSession returns null if database map is null", () async {
    when(database.rawQuery(any, any)).thenAnswer((_) => Future.value([]));
    expect(await DataManager.get.getSession("id"), isNull);
  });

  test("getSession returns null if database map is empty", () async {
    when(database.rawQuery(any, any)).thenAnswer((_) => Future.value([{}]));
    expect(await DataManager.get.getSession("id"), isNull);
  });

  test("replaceAll clears and saves everything in one batch", () async {
    final batch = MockBatch();
    when(
      batch.commit(noResult: anyNamed("noResult")),
    ).thenAnswer((_) => Future.value([]));
    when(database.batch()).thenReturn(batch);
    clearInteractions(database);

    final activity = ActivityBuilder("Test").build;
    final session = (SessionBuilder(activity.id)..endTimestamp = 10).build;
    final report = ReportBuilder(
      name: "Report",
      activityIds: [activity.id],
      dateRange: DateRange(period: DateRange_Period.allDates),
    ).build;
    await DataManager.get.replaceAll(
      activities: [activity],
      sessions: [session],
      reports: [report],
    );

    verify(database.batch()).called(1);
    verifyNoMoreInteractions(database);
    verifyInOrder([
      batch.delete("activity"),
      batch.delete("session"),
      batch.delete("report"),
      batch.insert("activity", activity.toMap()),
      batch.insert("session", session.toMap()),
      batch.insert(
        "report",
        report.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      ),
      batch.commit(noResult: true),
    ]);
    verify(managers.reportManager.notifyReportsReplaced()).called(1);
  });

  test("replaceAll notifies listeners once per activity", () async {
    final activityIds = <String>[];
    var activityEvents = 0;
    final sessionSub = DataManager.get.sessionStream.listen(
      (e) => activityIds.add(e.session.activityId),
    );
    final activitySub = DataManager.get.activitiesUpdatedStream.listen(
      (_) => activityEvents++,
    );

    await DataManager.get.replaceAll(
      activities: [],
      sessions: [
        SessionBuilder("id-1").build,
        SessionBuilder("id-1").build,
        SessionBuilder("id-2").build,
      ],
      reports: [],
    );
    await pumpEventQueue();

    expect(activityIds, ["id-1", "id-2"]);
    expect(activityEvents, 1);
    await sessionSub.cancel();
    await activitySub.cancel();
  });

  test("replaceAll throws and doesn't notify when saving fails", () async {
    final batch = MockBatch();
    when(
      batch.commit(noResult: anyNamed("noResult")),
    ).thenAnswer((_) => Future.error(Exception("Test error")));
    when(database.batch()).thenReturn(batch);

    var events = 0;
    final sub = DataManager.get.activitiesUpdatedStream.listen((_) => events++);

    await expectLater(
      DataManager.get.replaceAll(activities: [], sessions: [], reports: []),
      throwsException,
    );
    await pumpEventQueue();

    expect(events, 0);
    verifyNever(managers.reportManager.notifyReportsReplaced());
    await sub.cancel();
  });

  test("activityCount uses rowCount utility", () async {
    when(database.rawQuery("SELECT COUNT(*) FROM activity")).thenAnswer(
      (_) => Future.value([
        {"COUNT(*)": 3},
      ]),
    );

    expect(await DataManager.get.activityCount, 3);
  });

  test("sessionCount uses rowCount utility", () async {
    when(database.rawQuery("SELECT COUNT(*) FROM session")).thenAnswer(
      (_) => Future.value([
        {"COUNT(*)": 5},
      ]),
    );

    expect(await DataManager.get.sessionCount, 5);
  });

  test("activityNameExists returns true when name exists", () async {
    when(
      database.rawQuery(
        "SELECT COUNT(*) FROM activity WHERE name = ? COLLATE NOCASE",
        ["Run"],
      ),
    ).thenAnswer(
      (_) => Future.value([
        {"COUNT(*)": 1},
      ]),
    );

    expect(await DataManager.get.activityNameExists("Run"), isTrue);
  });

  test("activityNameExists returns false when name does not exist", () async {
    when(
      database.rawQuery(
        "SELECT COUNT(*) FROM activity WHERE name = ? COLLATE NOCASE",
        ["Missing"],
      ),
    ).thenAnswer(
      (_) => Future.value([
        {"COUNT(*)": 0},
      ]),
    );

    expect(await DataManager.get.activityNameExists("Missing"), isFalse);
  });

  test("addActivity sets createdAt to current timestamp", () async {
    when(managers.lib.timeManager.currentTimestamp).thenReturn(99999);
    when(database.insert(any, any)).thenAnswer((_) => Future.value(1));

    await DataManager.get.addActivity(ActivityBuilder("Run").build);

    expect(
      (verify(database.insert("activity", captureAny)).captured.single
          as Map<String, dynamic>)[Activity.keyCreatedAt],
      99999,
    );
  });

  test("getActivityListModel populates mostRecentSessionTimestamp", () async {
    final activity = ActivityBuilder("Run").build;
    final batch = MockBatch();

    when(database.batch()).thenReturn(batch);
    when(batch.commit()).thenAnswer(
      (_) => Future.value([
        [activity.toMap()], // activities
        [], // in-progress sessions
        [], // total durations
        [], // banked sessions
        [
          {"activity_id": activity.id, "max_ts": 12345},
        ], // most recent session timestamps
      ]),
    );

    when(
      managers.preferencesManager.homeDateRange,
    ).thenReturn(DateRange(period: DateRange_Period.allDates));

    final result = await DataManager.get.getActivityListModel(
      dateRange: DateRange(period: DateRange_Period.allDates),
    );

    expect(result.length, 1);
    expect(result.first.mostRecentSessionTimestamp, 12345);
  });

  test(
    "getActivityListModel mostRecentSessionTimestamp is null when no sessions",
    () async {
      final activity = ActivityBuilder("Run").build;
      final batch = MockBatch();

      when(database.batch()).thenReturn(batch);
      when(batch.commit()).thenAnswer(
        (_) => Future.value([
          [activity.toMap()], // activities
          [], // in-progress sessions
          [], // total durations
          [], // banked sessions
          [], // most recent session timestamps (empty)
        ]),
      );

      final result = await DataManager.get.getActivityListModel(
        dateRange: DateRange(period: DateRange_Period.allDates),
      );

      expect(result.length, 1);
      expect(result.first.mostRecentSessionTimestamp, isNull);
    },
  );

  test(
    "getSummarizedActivities excludes activities where isHiddenFromStats is true",
    () async {
      final hiddenActivity = (ActivityBuilder(
        "Hidden",
      )..isHiddenFromStats = true).build;
      final visibleActivity = ActivityBuilder("Visible").build;

      stubActivities([hiddenActivity.toMap(), visibleActivity.toMap()]);

      final dateRange = DateRange(
        startTimestamp: Int64(TimeManager.get.currentTimestamp),
        endTimestamp: Int64(TimeManager.get.currentTimestamp),
      );

      final result = await DataManager.get.getSummarizedActivities(dateRange);

      expect(result.activities.length, 1);
      expect(result.activities.first.value.name, "Visible");
    },
  );
}
