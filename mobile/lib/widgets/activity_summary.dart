import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/utils/date_time.dart';
import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:adair_flutter_lib/widgets/min_divider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/l10n_extension.dart';
import 'package:mobile/model/summarized_activity.dart';
import 'package:mobile/preferences_manager.dart';
import 'package:mobile/widgets/average_durations_list_item.dart';
import 'package:mobile/widgets/list_item.dart';
import 'package:mobile/widgets/sessions_line_chart.dart';
import 'package:mobile/widgets/summary.dart';

/// A widget displays statistical information about a single [Activity].
class ActivitySummary extends StatelessWidget {
  final SummarizedActivity activity;
  final ScrollController scrollController;

  const ActivitySummary({
    required this.activity,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return LargestDurationBuilder(
      builder: (BuildContext context, DurationUnit largestDurationUnit) {
        return Column(
          children: <Widget>[
            _buildSessionsChart(),
            MinDivider(),
            Summary(
              title: L10n.get.app.summaryDefaultTitle,
              padding: insetsTopDefault,
              items: <SummaryItem>[
                SummaryItem(
                  title: L10n.get.app.activitySummaryNumberOfSessions,
                  value: _buildSessionCountValue(context),
                ),
              ],
            ),
            ExpansionListItem(
              scrollController: scrollController,
              title: Text(L10n.get.app.activitySummaryAverageSessions),
              children: <Widget>[
                Summary(
                  items: <SummaryItem>[
                    SummaryItem(
                      title: L10n.get.app.activitySummaryAveragePerDay,
                      value: activity.sessionsPerDay.toStringAsFixed(2),
                    ),
                    SummaryItem(
                      title: L10n.get.app.activitySummaryAveragePerWeek,
                      value: activity.sessionsPerWeek.toStringAsFixed(2),
                    ),
                    SummaryItem(
                      title: L10n.get.app.activitySummaryAveragePerMonth,
                      value: activity.sessionsPerMonth.toStringAsFixed(2),
                    ),
                  ],
                ),
              ],
            ),
            Summary(
              items: <SummaryItem>[
                SummaryItem(
                  title: L10n.get.app.activitySummaryShortestSession,
                  subtitle: activity.shortestSession == null
                      ? null
                      : formatDateTime(
                          context,
                          activity.shortestSession!.startDateTime,
                        ),
                  value: activity.shortestSession == null
                      ? L10n.get.app.none
                      : formatDurations(
                          context: context,
                          durations: [activity.shortestSession!.duration],
                          largestDurationUnit: largestDurationUnit,
                        ),
                ),
                SummaryItem(
                  title: L10n.get.app.activitySummaryLongestSession,
                  subtitle: activity.longestSession == null
                      ? null
                      : formatDateTime(
                          context,
                          activity.longestSession!.startDateTime,
                        ),
                  value: activity.longestSession == null
                      ? L10n.get.app.none
                      : formatDurations(
                          context: context,
                          durations: [activity.longestSession!.duration],
                          largestDurationUnit: largestDurationUnit,
                        ),
                ),
                SummaryItem(
                  title: L10n.get.app.activitySummaryCurrentStreak,
                  subtitle: L10n.get.app.activitySummaryStreakDescription,
                  value: activity.currentStreak,
                ),
                SummaryItem(
                  title: L10n.get.app.activitySummaryStreak,
                  subtitle: L10n.get.app.activitySummaryStreakDescription,
                  value: activity.longestStreak,
                ),
              ],
            ),
            Summary(
              items: <SummaryItem>[
                SummaryItem(
                  title: L10n.get.app.activitySummaryTotalDuration,
                  value: formatDurations(
                    context: context,
                    durations: [activity.totalDuration],
                    largestDurationUnit: largestDurationUnit,
                  ),
                ),
              ],
            ),
            AverageDurationsListItem(
              scrollController: scrollController,
              largestDurationUnit: largestDurationUnit,
              averageDurations: activity.averageDurations,
            ),
          ],
        );
      },
    );
  }

  String _buildSessionCountValue(BuildContext context) {
    final totalDays = activity.totalDaysForSessions;
    final percent = totalDays > 0
        ? (activity.sessionCount / totalDays * 100).round()
        : 0;
    final sessionCount = activity.sessionCount;
    return totalDays == 1
        ? L10n.get.app.activitySummarySessionCountWithPercentSingular(
            sessionCount,
            totalDays,
            percent,
          )
        : L10n.get.app.activitySummarySessionCountWithPercent(
            sessionCount,
            totalDays,
            percent,
          );
  }

  Widget _buildSessionsChart() {
    return SessionsLineChart(
      sessions: activity.sessions,
      padding: insetsVerticalDefault,
    );
  }
}
