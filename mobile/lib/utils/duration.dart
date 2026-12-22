import 'package:adair_flutter_lib/utils/duration.dart';

/// Converts a [DurationUnit] to and from the number saved in the user's
/// preferences and backups.
extension DurationUnits on DurationUnit {
  /// The units a user can choose from. The position of each unit is its saved
  /// value, so never reorder or remove them.
  static const _preferenceUnits = [
    DurationUnit.days,
    DurationUnit.hours,
    DurationUnit.minutes,
  ];

  int get preferenceValue => _preferenceUnits.indexOf(this);

  /// Returns the [DurationUnit] saved as [value], or `null` if there isn't one.
  static DurationUnit? fromPreferenceValue(int? value) =>
      value == null || value < 0
      ? null
      : _preferenceUnits.elementAtOrNull(value);
}
