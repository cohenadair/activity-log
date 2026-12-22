import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/duration.dart';

void main() {
  // These numbers are in users' preferences and backups, so must not change.
  test("Preference values match what is already saved", () {
    expect(DurationUnit.days.preferenceValue, 0);
    expect(DurationUnit.hours.preferenceValue, 1);
    expect(DurationUnit.minutes.preferenceValue, 2);
  });

  test("fromPreferenceValue returns the saved unit", () {
    expect(DurationUnits.fromPreferenceValue(0), DurationUnit.days);
    expect(DurationUnits.fromPreferenceValue(1), DurationUnit.hours);
    expect(DurationUnits.fromPreferenceValue(2), DurationUnit.minutes);
  });

  test("fromPreferenceValue returns null for an unknown value", () {
    expect(DurationUnits.fromPreferenceValue(null), isNull);
    expect(DurationUnits.fromPreferenceValue(-1), isNull);
    expect(DurationUnits.fromPreferenceValue(3), isNull);
  });
}
