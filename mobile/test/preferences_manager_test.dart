import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/preferences_manager.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'stubbed_managers.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StubbedManagers.create();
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
    PreferencesManager.reset();
    await PreferencesManager.get.init();

    verify(
      managers.lib.contactInfoManager.migrate(name: "Name", email: "a@b.com"),
    ).called(1);
  });
}
