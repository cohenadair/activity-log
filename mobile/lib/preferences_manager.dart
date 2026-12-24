import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:adair_flutter_lib/managers/shared_preference_manager.dart';
import 'package:adair_flutter_lib/model/gen/adair_flutter_lib.pb.dart';
import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/utils/date_range.dart';
import 'package:mobile/utils/duration.dart';

class PreferencesManager extends SharedPreferenceManager {
  static var _instance = PreferencesManager._();

  static PreferencesManager get get => _instance;

  @visibleForTesting
  static void set(PreferencesManager manager) => _instance = manager;

  @visibleForTesting
  static void reset() => _instance = PreferencesManager._();

  PreferencesManager._();

  final _keyActivitySortOption = "preferences.activitySortOption";
  final _keyLargestDurationUnit = "preferences.largestDurationUnit";
  final _keyHomeDateRange = "preferences.homeDateRange";
  final _keyStatsSelectedActivityIds = "preferences.statsSelectedActivityIds";
  final _keyStatsDateRange = "preferences.statsDateRange";
  final _keyStatsShowCalendar = "preferences.statsShowsCalendar";
  final _keyUserName = "preferences.userName";
  final _keyUserEmail = "preferences.userEmail";
  final _keySelectedReportId = "preferences.selectedReportId";

  // Filtered once each, so rebuilding a listener doesn't resubscribe it.
  late final Stream<void> activitySortOptionStream = _streamOf(
    _keyActivitySortOption,
  );
  late final Stream<void> largestDurationUnitStream = _streamOf(
    _keyLargestDurationUnit,
  );
  late final Stream<void> homeDateRangeStream = _streamOf(_keyHomeDateRange);

  ActivitySortOption get activitySortOption =>
      ActivitySortOption.values[preferences[_keyActivitySortOption] ??
          ActivitySortOption.alphabetical.index];

  /// The largest unit used to display [Duration] objects. This value will never
  /// be `null`. Defaults to [DurationUnit.days].
  DurationUnit get largestDurationUnit =>
      DurationUnits.fromPreferenceValue(preferences[_keyLargestDurationUnit]) ??
      DurationUnit.days;

  /// The date range used to display the total [Duration] of an [Activity] on
  /// the home page. This value will never be `null`. Defaults to all dates.
  DateRange get homeDateRange =>
      DateRanges.fromPreference(preferences[_keyHomeDateRange]);

  List<String> get statsSelectedActivityIds =>
      stringList(_keyStatsSelectedActivityIds);

  DateRange get statsDateRange =>
      DateRanges.fromPreference(preferences[_keyStatsDateRange]);

  /// Whether the Stats page's calendar view (rather than the chart view) was
  /// last shown.
  bool get statsShowsCalendar => preferences[_keyStatsShowCalendar] ?? false;

  String? get selectedReportId => preferences[_keySelectedReportId];

  /// Initializes preference properties. This method should be called on app
  /// start.
  @override
  Future<void> init() async {
    await super.init();
    await ContactInfoManager.get.migrate(
      name: preferences[_keyUserName],
      email: preferences[_keyUserEmail],
    );
  }

  // Setters compare with the current value, so choosing a default that was
  // never saved does nothing.

  Future<void> setActivitySortOption(ActivitySortOption option) async {
    if (activitySortOption != option) {
      await put(_keyActivitySortOption, option.index);
    }
  }

  Future<void> setLargestDurationUnit(DurationUnit unit) async {
    if (largestDurationUnit != unit) {
      await put(_keyLargestDurationUnit, unit.preferenceValue);
    }
  }

  Future<void> setHomeDateRange(DateRange range) async {
    if (homeDateRange != range) {
      await put(_keyHomeDateRange, range.writeToJson());
    }
  }

  Future<void> setStatsSelectedActivityIds(List<String>? ids) async {
    if (!const DeepCollectionEquality.unordered().equals(
      statsSelectedActivityIds,
      ids,
    )) {
      await put(_keyStatsSelectedActivityIds, ids ?? <String>[]);
    }
  }

  Future<void> setStatsDateRange(DateRange range) async {
    if (statsDateRange != range) {
      await put(_keyStatsDateRange, range.writeToJson());
    }
  }

  Future<void> setStatsShowsCalendar(bool value) async {
    if (statsShowsCalendar != value) {
      await put(_keyStatsShowCalendar, value);
    }
  }

  Future<void> setSelectedReportId(String? id) => put(_keySelectedReportId, id);

  Stream<void> _streamOf(String key) => stream.where((k) => k == key);
}

class LargestDurationBuilder extends _SimpleStreamBuilder<DurationUnit> {
  LargestDurationBuilder({required super.builder})
    : super(
        stream: PreferencesManager.get.largestDurationUnitStream,
        valueCallback: () => PreferencesManager.get.largestDurationUnit,
      );
}

class HomeDateRangeBuilder extends _SimpleStreamBuilder<DateRange> {
  HomeDateRangeBuilder({required super.builder})
    : super(
        stream: PreferencesManager.get.homeDateRangeStream,
        valueCallback: () => PreferencesManager.get.homeDateRange,
      );
}

class _SimpleStreamBuilder<T> extends StatelessWidget {
  final Stream stream;
  final T Function() valueCallback;
  final Widget Function(BuildContext, T) builder;

  const _SimpleStreamBuilder({
    required this.stream,
    required this.valueCallback,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
      stream: stream,
      builder: (BuildContext context, _) => builder(context, valueCallback()),
    );
  }
}
