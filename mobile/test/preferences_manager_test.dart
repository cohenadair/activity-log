import 'package:adair_flutter_lib/model/gen/adair_flutter_lib.pb.dart';
import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/preferences_manager.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'stubbed_managers.dart';

void main() {
  void stubSharedPreferences(StubbedManagers managers) {
    when(
      managers.lib.sharedPreferencesWrapper.sharedPreferences(),
    ).thenAnswer((_) => SharedPreferences.getInstance());
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    stubSharedPreferences(StubbedManagers.create());
    PreferencesManager.reset();
    await PreferencesManager.get.init();
  });

  test("init defaults activitySortOption to alphabetical when not set", () {
    expect(
      PreferencesManager.get.activitySortOption,
      ActivitySortOption.alphabetical,
    );
  });

  test("init loads activitySortOption from SharedPreferences", () async {
    SharedPreferences.setMockInitialValues({
      "preferences.activitySortOption": ActivitySortOption.totalTime.index,
    });
    PreferencesManager.reset();
    await PreferencesManager.get.init();

    expect(
      PreferencesManager.get.activitySortOption,
      ActivitySortOption.totalTime,
    );
  });

  test("setActivitySortOption does nothing when option is the same", () async {
    var emitted = false;
    PreferencesManager.get.activitySortOptionStream.listen((_) {
      emitted = true;
    });

    await PreferencesManager.get.setActivitySortOption(
      ActivitySortOption.alphabetical,
    );

    expect(emitted, isFalse);
    expect(
      PreferencesManager.get.activitySortOption,
      ActivitySortOption.alphabetical,
    );
  });

  test("setActivitySortOption saves new option and notifies", () async {
    var emitted = false;
    PreferencesManager.get.activitySortOptionStream.listen((_) {
      emitted = true;
    });

    await PreferencesManager.get.setActivitySortOption(
      ActivitySortOption.totalTime,
    );
    await Future.delayed(Duration.zero);

    expect(emitted, isTrue);
    expect(
      PreferencesManager.get.activitySortOption,
      ActivitySortOption.totalTime,
    );

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getInt("preferences.activitySortOption"),
      ActivitySortOption.totalTime.index,
    );
  });

  test("init defaults statsShowsCalendar to false when not set", () {
    expect(PreferencesManager.get.statsShowsCalendar, isFalse);
  });

  test("init loads statsShowsCalendar from SharedPreferences", () async {
    SharedPreferences.setMockInitialValues({
      "preferences.statsShowsCalendar": true,
    });
    PreferencesManager.reset();
    await PreferencesManager.get.init();

    expect(PreferencesManager.get.statsShowsCalendar, isTrue);
  });

  test("setStatsShowsCalendar does nothing when value is the same", () async {
    await PreferencesManager.get.setStatsShowsCalendar(false);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool("preferences.statsShowsCalendar"), isNull);
  });

  test("setStatsShowsCalendar saves the new value", () async {
    await PreferencesManager.get.setStatsShowsCalendar(true);

    expect(PreferencesManager.get.statsShowsCalendar, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool("preferences.statsShowsCalendar"), isTrue);
  });

  test("init migrates the old name and email", () async {
    SharedPreferences.setMockInitialValues({
      "preferences.userName": "Name",
      "preferences.userEmail": "a@b.com",
    });
    final managers = StubbedManagers.create();
    stubSharedPreferences(managers);
    PreferencesManager.reset();
    await PreferencesManager.get.init();

    verify(
      managers.lib.contactInfoManager.migrate(name: "Name", email: "a@b.com"),
    ).called(1);
  });

  test("init uses defaults when nothing is saved", () {
    final prefs = PreferencesManager.get;
    expect(prefs.largestDurationUnit, DurationUnit.days);
    expect(prefs.homeDateRange, DateRange(period: DateRange_Period.allDates));
    expect(prefs.statsDateRange, DateRange(period: DateRange_Period.allDates));
    expect(prefs.statsSelectedActivityIds, isEmpty);
    expect(prefs.selectedReportId, isNull);
  });

  test("init loads values saved by earlier versions", () async {
    SharedPreferences.setMockInitialValues({
      "preferences.largestDurationUnit": 1,
      "preferences.homeDateRange": "lastWeek",
      "preferences.statsDateRange": DateRange(
        period: DateRange_Period.thisMonth,
      ).writeToJson(),
      "preferences.statsSelectedActivityIds": ["id0", "id1"],
      "preferences.selectedReportId": "report",
    });
    PreferencesManager.reset();
    await PreferencesManager.get.init();

    final prefs = PreferencesManager.get;
    expect(prefs.largestDurationUnit, DurationUnit.hours);
    expect(prefs.homeDateRange, DateRange(period: DateRange_Period.lastWeek));
    expect(prefs.statsDateRange, DateRange(period: DateRange_Period.thisMonth));
    expect(prefs.statsSelectedActivityIds, ["id0", "id1"]);
    expect(prefs.selectedReportId, "report");
  });

  test("setLargestDurationUnit saves and only notifies its stream", () async {
    var unitEvents = 0;
    var otherEvents = 0;
    PreferencesManager.get.largestDurationUnitStream.listen(
      (_) => unitEvents++,
    );
    PreferencesManager.get.homeDateRangeStream.listen((_) => otherEvents++);
    PreferencesManager.get.activitySortOptionStream.listen(
      (_) => otherEvents++,
    );

    await PreferencesManager.get.setLargestDurationUnit(DurationUnit.minutes);
    await PreferencesManager.get.setLargestDurationUnit(DurationUnit.minutes);
    await Future.delayed(Duration.zero);

    expect(unitEvents, 1);
    expect(otherEvents, 0);
    expect(PreferencesManager.get.largestDurationUnit, DurationUnit.minutes);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt("preferences.largestDurationUnit"), 2);
  });

  test("setHomeDateRange saves and notifies once", () async {
    var events = 0;
    PreferencesManager.get.homeDateRangeStream.listen((_) => events++);
    final range = DateRange(period: DateRange_Period.thisWeek);

    await PreferencesManager.get.setHomeDateRange(range);
    await PreferencesManager.get.setHomeDateRange(range);
    await Future.delayed(Duration.zero);

    expect(events, 1);
    expect(PreferencesManager.get.homeDateRange, range);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString("preferences.homeDateRange"), range.writeToJson());
  });

  test("setHomeDateRange doesn't save an unchanged default", () async {
    await PreferencesManager.get.setHomeDateRange(
      DateRange(period: DateRange_Period.allDates),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString("preferences.homeDateRange"), isNull);
  });

  test("setStatsDateRange saves the new value", () async {
    final range = DateRange(period: DateRange_Period.thisYear);
    await PreferencesManager.get.setStatsDateRange(range);

    expect(PreferencesManager.get.statsDateRange, range);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString("preferences.statsDateRange"), range.writeToJson());
  });

  test("setStatsSelectedActivityIds saves and ignores order changes", () async {
    await PreferencesManager.get.setStatsSelectedActivityIds(["a", "b"]);
    await PreferencesManager.get.setStatsSelectedActivityIds(["b", "a"]);

    expect(PreferencesManager.get.statsSelectedActivityIds, ["a", "b"]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList("preferences.statsSelectedActivityIds"), [
      "a",
      "b",
    ]);
  });

  test("setStatsSelectedActivityIds null clears the selection", () async {
    await PreferencesManager.get.setStatsSelectedActivityIds(["a"]);
    await PreferencesManager.get.setStatsSelectedActivityIds(null);
    expect(PreferencesManager.get.statsSelectedActivityIds, isEmpty);

    // Also cleared after a restart.
    PreferencesManager.reset();
    await PreferencesManager.get.init();
    expect(PreferencesManager.get.statsSelectedActivityIds, isEmpty);
  });

  test("setSelectedReportId saves, then removes when null", () async {
    await PreferencesManager.get.setSelectedReportId("report");
    expect(PreferencesManager.get.selectedReportId, "report");
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString("preferences.selectedReportId"), "report");

    await PreferencesManager.get.setSelectedReportId(null);
    expect(PreferencesManager.get.selectedReportId, isNull);
    expect(prefs.containsKey("preferences.selectedReportId"), isFalse);
  });
}
