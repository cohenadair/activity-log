import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extension.dart';
import 'list_item.dart';
import 'summary.dart';

class AverageDurations {
  final Duration overall;
  final Duration perDay;
  final Duration perWeek;
  final Duration perMonth;

  AverageDurations({
    required this.overall,
    required this.perDay,
    required this.perWeek,
    required this.perMonth,
  });
}

class AverageDurationsListItem extends StatelessWidget {
  final ScrollController? scrollController;
  final DurationUnit largestDurationUnit;
  final AverageDurations averageDurations;

  const AverageDurationsListItem({
    this.scrollController,
    required this.largestDurationUnit,
    required this.averageDurations,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionListItem(
      scrollController: scrollController,
      toBottomSafeArea: true,
      title: Text(L10n.get.app.activitySummaryAverageDurations),
      children: <Widget>[
        Summary(
          items: <SummaryItem>[
            SummaryItem(
              title: L10n.get.app.activitySummaryAverageOverall,
              value: formatDurations(
                context: context,
                durations: [averageDurations.overall],
                largestDurationUnit: largestDurationUnit,
              ),
            ),
            SummaryItem(
              title: L10n.get.app.activitySummaryAveragePerDay,
              value: formatDurations(
                context: context,
                durations: [averageDurations.perDay],
                largestDurationUnit: largestDurationUnit,
              ),
            ),
            SummaryItem(
              title: L10n.get.app.activitySummaryAveragePerWeek,
              value: formatDurations(
                context: context,
                durations: [averageDurations.perWeek],
                largestDurationUnit: largestDurationUnit,
              ),
            ),
            SummaryItem(
              title: L10n.get.app.activitySummaryAveragePerMonth,
              value: formatDurations(
                context: context,
                durations: [averageDurations.perMonth],
                largestDurationUnit: largestDurationUnit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
