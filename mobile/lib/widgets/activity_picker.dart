import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/subscription_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/database/data_manager.dart';
import 'package:mobile/l10n/l10n_extension.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/widgets/list_picker.dart';

typedef OnActivityDropdownItemSelected = void Function(Activity);

/// A [ListPicker] wrapper for selecting a single [Activity], or
/// "All activities".
class ActivityPicker extends StatefulWidget {
  final Set<Activity> initialActivities;

  /// This function is invoked with an empty set if "All activities" is
  /// selected, or if nothing is selected.
  final OnListPickerChanged<Set<Activity>> onPickedActivitiesChanged;

  const ActivityPicker({
    required this.initialActivities,
    required this.onPickedActivitiesChanged,
  });

  @override
  ActivityPickerState createState() => ActivityPickerState();
}

class ActivityPickerState extends State<ActivityPicker> {
  late Activity _allActivitiesActivity;

  @override
  Widget build(BuildContext context) {
    return ActivitiesBuilder(
      builder: (BuildContext context, List<Activity> activities) {
        _allActivitiesActivity = ActivityBuilder(
          L10n.get.app.activityDropdownAllActivities,
        ).build;

        final showHeader =
            !SubscriptionManager.get.isFree &&
            activities.any((a) => a.isArchived);

        return ListPicker<Activity>(
          allowsMultiSelect: true,
          initialValues: widget.initialActivities.isEmpty
              ? {_allActivitiesActivity}
              : widget.initialActivities,
          onChanged: (Set<Activity> newActivities) {
            if (newActivities.isEmpty ||
                newActivities.first == _allActivitiesActivity) {
              // Invoke the callback with an empty set if "All activities"
              // was picked, or if nothing was picked, which defaults to
              // "All activities".
              widget.onPickedActivitiesChanged({});
            } else {
              widget.onPickedActivitiesChanged(newActivities);
            }
          },
          allItem: _buildItem(_allActivitiesActivity),
          items: activities
              .where((a) => !a.isHiddenFromStats)
              .map((activity) => _buildItem(activity))
              .toList(),
          listHeader: showHeader
              ? Text(L10n.get.app.activityPickerArchivedHint)
              : null,
          titleBuilder: (Set<Activity> selectedActivities) {
            return Text(
              selectedActivities
                  .map((activity) => activity.name)
                  .toList()
                  .join(", "),
            );
          },
        );
      },
    );
  }

  ListPickerItem<Activity> _buildItem(Activity activity) {
    return ListPickerItem<Activity>(value: activity, title: activity.name);
  }
}
