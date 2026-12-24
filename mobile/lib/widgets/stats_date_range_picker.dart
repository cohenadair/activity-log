import 'dart:async';

import 'package:adair_flutter_lib/model/gen/adair_flutter_lib.pb.dart';
import 'package:adair_flutter_lib/utils/custom_date_range.dart';
import 'package:adair_flutter_lib/utils/date_range.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/list_picker.dart';

/// A [ListPicker] wrapper widget for selecting a date range, such as the
/// "Last 7 days" or "This week" from a list.
class StatsDateRangePicker extends StatefulWidget {
  final DateRange initialValue;
  final OnListPickerChanged<DateRange> onDurationPicked;

  const StatsDateRangePicker({
    required this.initialValue,
    required this.onDurationPicked,
  });

  @override
  StatsDateRangePickerState createState() => StatsDateRangePickerState();
}

class StatsDateRangePickerState extends State<StatsDateRangePicker> {
  var _customDateRange = DateRange(period: DateRange_Period.custom);

  @override
  void initState() {
    super.initState();

    if (widget.initialValue.period == DateRange_Period.custom) {
      _customDateRange = widget.initialValue;
    }
  }

  @override
  void didUpdateWidget(StatsDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.initialValue.period == DateRange_Period.custom) {
      _customDateRange = widget.initialValue;
    } else {
      _customDateRange = DateRange(period: DateRange_Period.custom);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListPicker<DateRange>(
      initialValues: {widget.initialValue},
      onChanged: (Set<DateRange> pickedDurations) {
        widget.onDurationPicked(pickedDurations.first);

        if (pickedDurations.first != _customDateRange) {
          // If anything other than the custom option is picked, reset the
          // custom text back to the default.
          setState(() {
            _customDateRange = DateRange(period: DateRange_Period.custom);
          });
        }
      },
      allItem: _buildItem(
        context,
        DateRange(period: DateRange_Period.allDates),
      ),
      items: [
        ListPickerItem.divider(),
        _buildItem(context, DateRange(period: DateRange_Period.today)),
        _buildItem(context, DateRange(period: DateRange_Period.yesterday)),
        ListPickerItem.divider(),
        _buildItem(context, DateRange(period: DateRange_Period.thisWeek)),
        _buildItem(context, DateRange(period: DateRange_Period.thisMonth)),
        _buildItem(context, DateRange(period: DateRange_Period.thisYear)),
        ListPickerItem.divider(),
        _buildItem(context, DateRange(period: DateRange_Period.lastWeek)),
        _buildItem(context, DateRange(period: DateRange_Period.lastMonth)),
        _buildItem(context, DateRange(period: DateRange_Period.lastYear)),
        ListPickerItem.divider(),
        _buildItem(context, DateRange(period: DateRange_Period.last7Days)),
        _buildItem(context, DateRange(period: DateRange_Period.last14Days)),
        _buildItem(context, DateRange(period: DateRange_Period.last30Days)),
        _buildItem(context, DateRange(period: DateRange_Period.last60Days)),
        _buildItem(context, DateRange(period: DateRange_Period.last12Months)),
        ListPickerItem.divider(),
        ListPickerItem<DateRange>(
          popsListOnPicked: false,
          title: _customDateRange.displayName,
          onTap: () => _onTapCustom(context),
          value: _customDateRange,
        ),
      ],
    );
  }

  ListPickerItem<DateRange> _buildItem(
    BuildContext context,
    DateRange duration,
  ) {
    return ListPickerItem<DateRange>(
      title: duration.displayName,
      value: duration,
    );
  }

  Future<DateRange?> _onTapCustom(BuildContext context) async {
    var dateRange = await showCustomDateRangePicker(
      context,
      initialValue: _customDateRange,
    );
    if (dateRange == null) {
      return null;
    }

    setState(() => _customDateRange = dateRange);
    return _customDateRange;
  }
}
