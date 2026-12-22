// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ActivityLogLocalizationsEn extends ActivityLogLocalizations {
  ActivityLogLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String get none => 'None';

  @override
  String get error => 'Error';

  @override
  String get navigationBarHome => 'Home';

  @override
  String get navigationBarStats => 'Stats';

  @override
  String get navigationBarSettings => 'Settings';

  @override
  String get activitiesPageTitle => 'Activities';

  @override
  String get activitiesPageNoActivitiesMessage =>
      'No activities to display. Click the \"+\" button to begin.';

  @override
  String get activitiesPageSortBy => 'Sort By';

  @override
  String get activitiesPageSortTotalTime => 'Total session time';

  @override
  String get activitiesPageSortMostRecentSession => 'Most recent session';

  @override
  String get activitiesPageSortCreationDate => 'Newest first';

  @override
  String get activitiesPageSortAlphabetical => 'Alphabetical';

  @override
  String get archived => 'Archived';

  @override
  String get editActivityPageNewTitle => 'New Activity';

  @override
  String get editActivityPageEditTitle => 'Edit Activity';

  @override
  String get editActivityPageNameLabel => 'Name';

  @override
  String editActivityPageDeleteMessage(String name) {
    return 'Are you sure you want to delete activity $name? This action cannot be undone.';
  }

  @override
  String get editActivityPageNameExists => 'Activity name already exists';

  @override
  String get editActivityPageMissingName => 'Enter a name for your activity';

  @override
  String get editActivityPageRecentSessions => 'Recent Sessions';

  @override
  String get editActivityPageMoreSessions => 'View All';

  @override
  String get editActivityPageArchivedDescription =>
      'Archived activities are hidden from stats and shown at the bottom of the Home page.';

  @override
  String get editActivityPageHideFromStats => 'Hidden From Stats';

  @override
  String get activityPickerArchivedHint =>
      'Don\'t see your activity? Verify it isn\'t Archived.';

  @override
  String editSessionPageNewTitle(String activityName) {
    return 'New $activityName Session';
  }

  @override
  String editSessionPageEditTitle(String activityName) {
    return 'Edit $activityName Session';
  }

  @override
  String get editSessionPageStartDate => 'Start date';

  @override
  String get editSessionPageStartTime => 'Start time';

  @override
  String get editSessionPageEndDate => 'End date';

  @override
  String get editSessionPageEndTime => 'End time';

  @override
  String get editSessionPageInvalidStartDate =>
      'Start date cannot come after end date';

  @override
  String get editSessionPageInvalidStartTime =>
      'Start time cannot come after end time';

  @override
  String get editSessionPageInvalidEndTime =>
      'End time cannot equal start time';

  @override
  String get editSessionPageFutureStartTime =>
      'Start time cannot be in the future';

  @override
  String get editSessionPageFutureEndTime => 'End time cannot be in the future';

  @override
  String get editSessionPageInProgress =>
      'End date and time cannot be modified for in progress sessions';

  @override
  String get editSessionPageBankedSession => 'Banked Session';

  @override
  String get editSessionPageBankedSessionDescription =>
      'Banked Session durations are subtracted from the Activity\'s total duration. These sessions are excluded from Stats.';

  @override
  String editSessionPageOverlap(String session) {
    return 'Session must not overlap with another session in the same activity\n\nConflicting session: $session';
  }

  @override
  String get sessionListDeleteMessage =>
      'Are you sure you want to delete this session? This action cannot be undone.';

  @override
  String get sessionListInProgress => 'In progress';

  @override
  String get sessionListItemBankedAddition => ' - Banked';

  @override
  String get settingsPageTitle => 'Settings';

  @override
  String get settingsPagePrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsPageHeadingSupportUs => 'Support Us';

  @override
  String get settingsPageHeadingAbout => 'About';

  @override
  String get settingsPageHeadingOther => 'Preferences';

  @override
  String get settingsPageHeadingHelpAndFeedback => 'Help & Feedback';

  @override
  String get settingsPageHeadingBackup => 'Backup';

  @override
  String get settingsPageHeadingExport => 'Export';

  @override
  String get settingsPageLargestDurationLabel => 'Largest Duration Unit';

  @override
  String get settingsPageLargestDurationDays => 'Days';

  @override
  String get settingsPageLargestDurationHours => 'Hours';

  @override
  String get settingsPageLargestDurationMinutes => 'Minutes';

  @override
  String get settingsPageHomeDateRangeLabel => 'Home Date Range';

  @override
  String get settingsPageHomeDateRangeDescription =>
      'Select the date range for durations shown in the activity list on the Home screen.';

  @override
  String get settingsPageContactLabel => 'Email Support';

  @override
  String get settingsPageRateLabel => 'Rate Activity Log';

  @override
  String get settingsPageIosErrorRateMessage =>
      'Unable to open App Store. Please make sure it is installed and enabled.';

  @override
  String get settingsPageAndroidErrorRateMessage =>
      'Unable to open Google Play. Please make sure it is installed and enabled';

  @override
  String get settingsPageExportXlsxLabel => 'Excel Spreadsheet';

  @override
  String get settingsPageExportXlsxDescription =>
      'Save your data as a XLSX spreadsheet.';

  @override
  String get settingsPageExportLabel => 'Export';

  @override
  String get settingsPageExportDescription =>
      'Save your data to any storage location.';

  @override
  String get settingsPageImportLabel => 'Import';

  @override
  String get settingsPageImportDescription =>
      'Restore previously exported data.';

  @override
  String get settingsPageImportWarning =>
      'Importing will overwrite your current data. This cannot be undone.';

  @override
  String get settingsPageImportSuccess => 'Data imported successfully.';

  @override
  String get settingsPageImportBadFile =>
      'Invalid file format. Ensure the selected file was a file exported by Activity Log.';

  @override
  String get settingsPageImportFailed =>
      'Something went wrong. Please try again with a different file, or send the logs to Activity Log support.';

  @override
  String get settingsPageImportSendLogs => 'Send Logs';

  @override
  String get settingsPagePro => 'Activity Log Pro';

  @override
  String get statsPageTitle => 'Stats';

  @override
  String get statsPageChartTab => 'Chart';

  @override
  String get statsPageCalendarTab => 'Calendar';

  @override
  String get statsPageSaveReportTooltip => 'Save Report';

  @override
  String get statsPageSaveAsReportTooltip => 'Save as New Report';

  @override
  String get statsPageSaveReportSuccess => 'Report saved successfully.';

  @override
  String get reportListPageTitle => 'Select a Report';

  @override
  String get reportListPageDefaultItem => 'Default';

  @override
  String get editReportPageNewTitle => 'New Report';

  @override
  String get editReportPageEditTitle => 'Edit Report';

  @override
  String get editReportPageNameLabel => 'Name';

  @override
  String editReportPageDeleteMessage(String name) {
    return 'Are you sure you want to delete report $name? This action cannot be undone.';
  }

  @override
  String get editReportPageNameExists => 'Report name already exists.';

  @override
  String get editReportPageMissingName => 'Enter a name for your report.';

  @override
  String get statsPageNoActivitiesMessage =>
      'No activities to display. Visit the \"Home\" page to begin.';

  @override
  String get statsPageNoDataMessage =>
      'No data to show; try different filter options.';

  @override
  String get statsPageDurationTitle => 'Session Duration';

  @override
  String get statsPageNumberOfSessionsTitle => 'Number of Sessions';

  @override
  String get statsPageLongestSessionLabel => 'Longest session';

  @override
  String get statsPageMostFrequentActivityLabel => 'Most frequent activity';

  @override
  String statsPageMostFrequentActivityValue(int count) {
    return '$count sessions';
  }

  @override
  String get statsPageTotalDuration => 'Total duration';

  @override
  String get activitySummarySessionTitle => 'Sessions';

  @override
  String get activitySummaryNumberOfSessions => 'Number of sessions';

  @override
  String activitySummarySessionCountWithPercent(
    int count,
    int days,
    int percent,
  ) {
    return '$count in $days days ($percent%)';
  }

  @override
  String activitySummarySessionCountWithPercentSingular(
    int count,
    int days,
    int percent,
  ) {
    return '$count in $days day ($percent%)';
  }

  @override
  String get activitySummaryAverageSessions => 'Average sessions';

  @override
  String get activitySummaryTotalDuration => 'Total duration';

  @override
  String get activitySummaryAverageDurations => 'Average durations';

  @override
  String get activitySummaryAverageOverall => 'Overall';

  @override
  String get activitySummaryAveragePerDay => 'Per day';

  @override
  String get activitySummaryAveragePerWeek => 'Per week';

  @override
  String get activitySummaryAveragePerMonth => 'Per month';

  @override
  String get activitySummaryShortestSession => 'Shortest session';

  @override
  String get activitySummaryLongestSession => 'Longest session';

  @override
  String get activitySummaryStreak => 'Longest streak';

  @override
  String get activitySummaryCurrentStreak => 'Current streak';

  @override
  String get activitySummaryStreakDescription => 'Days in a row';

  @override
  String get summaryDefaultTitle => 'Summary';

  @override
  String get activityDropdownAllActivities => 'All activities';

  @override
  String dateDurationFormat(String date, String duration) {
    return '$date ($duration)';
  }

  @override
  String get proPageExportXlsx => 'Save data to an Excel (XLSX) spreadsheet';

  @override
  String get proPageCalendarView => 'View sessions on a calendar';

  @override
  String get proPageArchiveActivities => 'Archive activities';

  @override
  String get proPageHideFromStats => 'Hide activities from stats';

  @override
  String get proPageSaveCustomStatsFilters => 'Save custom stats filters';

  @override
  String get proPageWakeLock =>
      'Keep the screen on while in full screen activities';

  @override
  String get proPageLiveActivitiesAndroid =>
      'Ongoing notifications of in-progress sessions';

  @override
  String get proPageLiveActivitiesAndroidUnsupported => 'Requires Android 8+';

  @override
  String get proPageLiveActivitiesApple =>
      'Live Activities for in-progress sessions';

  @override
  String get proPageLiveActivitiesAppleDynamicIsland =>
      'Live Activity and Dynamic Island support for in-progress sessions';

  @override
  String get proPageLiveActivitiesAppleUnsupported => 'Requires iOS 17+';

  @override
  String get notificationPermissionPageDescAndroid =>
      'Allow Activity Log to create ongoing notifications of in-progress sessions.';
}
