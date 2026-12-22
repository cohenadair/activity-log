import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ActivityLogLocalizations
/// returned by `ActivityLogLocalizations.of(context)`.
///
/// Applications need to include `ActivityLogLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ActivityLogLocalizations.localizationsDelegates,
///   supportedLocales: ActivityLogLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the ActivityLogLocalizations.supportedLocales
/// property.
abstract class ActivityLogLocalizations {
  ActivityLogLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ActivityLogLocalizations of(BuildContext context) {
    return Localizations.of<ActivityLogLocalizations>(
      context,
      ActivityLogLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ActivityLogLocalizations> delegate =
      _ActivityLogLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @navigationBarHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navigationBarHome;

  /// No description provided for @navigationBarStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navigationBarStats;

  /// No description provided for @navigationBarSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navigationBarSettings;

  /// No description provided for @activitiesPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activitiesPageTitle;

  /// No description provided for @activitiesPageNoActivitiesMessage.
  ///
  /// In en, this message translates to:
  /// **'No activities to display. Click the \"+\" button to begin.'**
  String get activitiesPageNoActivitiesMessage;

  /// No description provided for @activitiesPageSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get activitiesPageSortBy;

  /// No description provided for @activitiesPageSortTotalTime.
  ///
  /// In en, this message translates to:
  /// **'Total session time'**
  String get activitiesPageSortTotalTime;

  /// No description provided for @activitiesPageSortMostRecentSession.
  ///
  /// In en, this message translates to:
  /// **'Most recent session'**
  String get activitiesPageSortMostRecentSession;

  /// No description provided for @activitiesPageSortCreationDate.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get activitiesPageSortCreationDate;

  /// No description provided for @activitiesPageSortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get activitiesPageSortAlphabetical;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @editActivityPageNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Activity'**
  String get editActivityPageNewTitle;

  /// No description provided for @editActivityPageEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Activity'**
  String get editActivityPageEditTitle;

  /// No description provided for @editActivityPageNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editActivityPageNameLabel;

  /// No description provided for @editActivityPageDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete activity {name}? This action cannot be undone.'**
  String editActivityPageDeleteMessage(String name);

  /// No description provided for @editActivityPageNameExists.
  ///
  /// In en, this message translates to:
  /// **'Activity name already exists'**
  String get editActivityPageNameExists;

  /// No description provided for @editActivityPageMissingName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for your activity'**
  String get editActivityPageMissingName;

  /// No description provided for @editActivityPageRecentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent Sessions'**
  String get editActivityPageRecentSessions;

  /// No description provided for @editActivityPageMoreSessions.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get editActivityPageMoreSessions;

  /// No description provided for @editActivityPageArchivedDescription.
  ///
  /// In en, this message translates to:
  /// **'Archived activities are hidden from stats and shown at the bottom of the Home page.'**
  String get editActivityPageArchivedDescription;

  /// No description provided for @editActivityPageHideFromStats.
  ///
  /// In en, this message translates to:
  /// **'Hidden From Stats'**
  String get editActivityPageHideFromStats;

  /// No description provided for @activityPickerArchivedHint.
  ///
  /// In en, this message translates to:
  /// **'Don\'t see your activity? Verify it isn\'t Archived.'**
  String get activityPickerArchivedHint;

  /// No description provided for @editSessionPageNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New {activityName} Session'**
  String editSessionPageNewTitle(String activityName);

  /// No description provided for @editSessionPageEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {activityName} Session'**
  String editSessionPageEditTitle(String activityName);

  /// No description provided for @editSessionPageStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get editSessionPageStartDate;

  /// No description provided for @editSessionPageStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get editSessionPageStartTime;

  /// No description provided for @editSessionPageEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get editSessionPageEndDate;

  /// No description provided for @editSessionPageEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get editSessionPageEndTime;

  /// No description provided for @editSessionPageInvalidStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date cannot come after end date'**
  String get editSessionPageInvalidStartDate;

  /// No description provided for @editSessionPageInvalidStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time cannot come after end time'**
  String get editSessionPageInvalidStartTime;

  /// No description provided for @editSessionPageInvalidEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time cannot equal start time'**
  String get editSessionPageInvalidEndTime;

  /// No description provided for @editSessionPageFutureStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time cannot be in the future'**
  String get editSessionPageFutureStartTime;

  /// No description provided for @editSessionPageFutureEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time cannot be in the future'**
  String get editSessionPageFutureEndTime;

  /// No description provided for @editSessionPageInProgress.
  ///
  /// In en, this message translates to:
  /// **'End date and time cannot be modified for in progress sessions'**
  String get editSessionPageInProgress;

  /// No description provided for @editSessionPageBankedSession.
  ///
  /// In en, this message translates to:
  /// **'Banked Session'**
  String get editSessionPageBankedSession;

  /// No description provided for @editSessionPageBankedSessionDescription.
  ///
  /// In en, this message translates to:
  /// **'Banked Session durations are subtracted from the Activity\'s total duration. These sessions are excluded from Stats.'**
  String get editSessionPageBankedSessionDescription;

  /// No description provided for @editSessionPageOverlap.
  ///
  /// In en, this message translates to:
  /// **'Session must not overlap with another session in the same activity\n\nConflicting session: {session}'**
  String editSessionPageOverlap(String session);

  /// No description provided for @sessionListDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this session? This action cannot be undone.'**
  String get sessionListDeleteMessage;

  /// No description provided for @sessionListInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get sessionListInProgress;

  /// No description provided for @sessionListItemBankedAddition.
  ///
  /// In en, this message translates to:
  /// **' - Banked'**
  String get sessionListItemBankedAddition;

  /// No description provided for @settingsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsPageTitle;

  /// No description provided for @settingsPagePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPagePrivacyPolicy;

  /// No description provided for @settingsPageHeadingSupportUs.
  ///
  /// In en, this message translates to:
  /// **'Support Us'**
  String get settingsPageHeadingSupportUs;

  /// No description provided for @settingsPageHeadingAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsPageHeadingAbout;

  /// No description provided for @settingsPageHeadingOther.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPageHeadingOther;

  /// No description provided for @settingsPageHeadingHelpAndFeedback.
  ///
  /// In en, this message translates to:
  /// **'Help & Feedback'**
  String get settingsPageHeadingHelpAndFeedback;

  /// No description provided for @settingsPageHeadingBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsPageHeadingBackup;

  /// No description provided for @settingsPageHeadingExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get settingsPageHeadingExport;

  /// No description provided for @settingsPageLargestDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Largest Duration Unit'**
  String get settingsPageLargestDurationLabel;

  /// No description provided for @settingsPageLargestDurationDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get settingsPageLargestDurationDays;

  /// No description provided for @settingsPageLargestDurationHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get settingsPageLargestDurationHours;

  /// No description provided for @settingsPageLargestDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get settingsPageLargestDurationMinutes;

  /// No description provided for @settingsPageHomeDateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Home Date Range'**
  String get settingsPageHomeDateRangeLabel;

  /// No description provided for @settingsPageHomeDateRangeDescription.
  ///
  /// In en, this message translates to:
  /// **'Select the date range for durations shown in the activity list on the Home screen.'**
  String get settingsPageHomeDateRangeDescription;

  /// No description provided for @settingsPageContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Support'**
  String get settingsPageContactLabel;

  /// No description provided for @settingsPageRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate Activity Log'**
  String get settingsPageRateLabel;

  /// No description provided for @settingsPageIosErrorRateMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to open App Store. Please make sure it is installed and enabled.'**
  String get settingsPageIosErrorRateMessage;

  /// No description provided for @settingsPageAndroidErrorRateMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to open Google Play. Please make sure it is installed and enabled'**
  String get settingsPageAndroidErrorRateMessage;

  /// No description provided for @settingsPageExportXlsxLabel.
  ///
  /// In en, this message translates to:
  /// **'Excel Spreadsheet'**
  String get settingsPageExportXlsxLabel;

  /// No description provided for @settingsPageExportXlsxDescription.
  ///
  /// In en, this message translates to:
  /// **'Save your data as a XLSX spreadsheet.'**
  String get settingsPageExportXlsxDescription;

  /// No description provided for @settingsPageExportLabel.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get settingsPageExportLabel;

  /// No description provided for @settingsPageExportDescription.
  ///
  /// In en, this message translates to:
  /// **'Save your data to any storage location.'**
  String get settingsPageExportDescription;

  /// No description provided for @settingsPageImportLabel.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get settingsPageImportLabel;

  /// No description provided for @settingsPageImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Restore previously exported data.'**
  String get settingsPageImportDescription;

  /// No description provided for @settingsPageImportWarning.
  ///
  /// In en, this message translates to:
  /// **'Importing will overwrite your current data. This cannot be undone.'**
  String get settingsPageImportWarning;

  /// No description provided for @settingsPageImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully.'**
  String get settingsPageImportSuccess;

  /// No description provided for @settingsPageImportBadFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid file format. Ensure the selected file was a file exported by Activity Log.'**
  String get settingsPageImportBadFile;

  /// No description provided for @settingsPageImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again with a different file, or send the logs to Activity Log support.'**
  String get settingsPageImportFailed;

  /// No description provided for @settingsPageImportSendLogs.
  ///
  /// In en, this message translates to:
  /// **'Send Logs'**
  String get settingsPageImportSendLogs;

  /// No description provided for @settingsPagePro.
  ///
  /// In en, this message translates to:
  /// **'Activity Log Pro'**
  String get settingsPagePro;

  /// No description provided for @statsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsPageTitle;

  /// No description provided for @statsPageChartTab.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get statsPageChartTab;

  /// No description provided for @statsPageCalendarTab.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get statsPageCalendarTab;

  /// No description provided for @statsPageSaveReportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save Report'**
  String get statsPageSaveReportTooltip;

  /// No description provided for @statsPageSaveAsReportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save as New Report'**
  String get statsPageSaveAsReportTooltip;

  /// No description provided for @statsPageSaveReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report saved successfully.'**
  String get statsPageSaveReportSuccess;

  /// No description provided for @reportListPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a Report'**
  String get reportListPageTitle;

  /// No description provided for @reportListPageDefaultItem.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get reportListPageDefaultItem;

  /// No description provided for @editReportPageNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Report'**
  String get editReportPageNewTitle;

  /// No description provided for @editReportPageEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Report'**
  String get editReportPageEditTitle;

  /// No description provided for @editReportPageNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editReportPageNameLabel;

  /// No description provided for @editReportPageDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete report {name}? This action cannot be undone.'**
  String editReportPageDeleteMessage(String name);

  /// No description provided for @editReportPageNameExists.
  ///
  /// In en, this message translates to:
  /// **'Report name already exists.'**
  String get editReportPageNameExists;

  /// No description provided for @editReportPageMissingName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for your report.'**
  String get editReportPageMissingName;

  /// No description provided for @statsPageNoActivitiesMessage.
  ///
  /// In en, this message translates to:
  /// **'No activities to display. Visit the \"Home\" page to begin.'**
  String get statsPageNoActivitiesMessage;

  /// No description provided for @statsPageNoDataMessage.
  ///
  /// In en, this message translates to:
  /// **'No data to show; try different filter options.'**
  String get statsPageNoDataMessage;

  /// No description provided for @statsPageDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Duration'**
  String get statsPageDurationTitle;

  /// No description provided for @statsPageNumberOfSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Number of Sessions'**
  String get statsPageNumberOfSessionsTitle;

  /// No description provided for @statsPageLongestSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Longest session'**
  String get statsPageLongestSessionLabel;

  /// No description provided for @statsPageMostFrequentActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Most frequent activity'**
  String get statsPageMostFrequentActivityLabel;

  /// No description provided for @statsPageMostFrequentActivityValue.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String statsPageMostFrequentActivityValue(int count);

  /// No description provided for @statsPageTotalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total duration'**
  String get statsPageTotalDuration;

  /// No description provided for @activitySummarySessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get activitySummarySessionTitle;

  /// No description provided for @activitySummaryNumberOfSessions.
  ///
  /// In en, this message translates to:
  /// **'Number of sessions'**
  String get activitySummaryNumberOfSessions;

  /// No description provided for @activitySummarySessionCountWithPercent.
  ///
  /// In en, this message translates to:
  /// **'{count} in {days} days ({percent}%)'**
  String activitySummarySessionCountWithPercent(
    int count,
    int days,
    int percent,
  );

  /// No description provided for @activitySummarySessionCountWithPercentSingular.
  ///
  /// In en, this message translates to:
  /// **'{count} in {days} day ({percent}%)'**
  String activitySummarySessionCountWithPercentSingular(
    int count,
    int days,
    int percent,
  );

  /// No description provided for @activitySummaryAverageSessions.
  ///
  /// In en, this message translates to:
  /// **'Average sessions'**
  String get activitySummaryAverageSessions;

  /// No description provided for @activitySummaryTotalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total duration'**
  String get activitySummaryTotalDuration;

  /// No description provided for @activitySummaryAverageDurations.
  ///
  /// In en, this message translates to:
  /// **'Average durations'**
  String get activitySummaryAverageDurations;

  /// No description provided for @activitySummaryAverageOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get activitySummaryAverageOverall;

  /// No description provided for @activitySummaryAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get activitySummaryAveragePerDay;

  /// No description provided for @activitySummaryAveragePerWeek.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get activitySummaryAveragePerWeek;

  /// No description provided for @activitySummaryAveragePerMonth.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get activitySummaryAveragePerMonth;

  /// No description provided for @activitySummaryShortestSession.
  ///
  /// In en, this message translates to:
  /// **'Shortest session'**
  String get activitySummaryShortestSession;

  /// No description provided for @activitySummaryLongestSession.
  ///
  /// In en, this message translates to:
  /// **'Longest session'**
  String get activitySummaryLongestSession;

  /// No description provided for @activitySummaryStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get activitySummaryStreak;

  /// No description provided for @activitySummaryCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get activitySummaryCurrentStreak;

  /// No description provided for @activitySummaryStreakDescription.
  ///
  /// In en, this message translates to:
  /// **'Days in a row'**
  String get activitySummaryStreakDescription;

  /// No description provided for @summaryDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryDefaultTitle;

  /// No description provided for @activityDropdownAllActivities.
  ///
  /// In en, this message translates to:
  /// **'All activities'**
  String get activityDropdownAllActivities;

  /// No description provided for @dateDurationFormat.
  ///
  /// In en, this message translates to:
  /// **'{date} ({duration})'**
  String dateDurationFormat(String date, String duration);

  /// No description provided for @proPageExportXlsx.
  ///
  /// In en, this message translates to:
  /// **'Save data to an Excel (XLSX) spreadsheet'**
  String get proPageExportXlsx;

  /// No description provided for @proPageCalendarView.
  ///
  /// In en, this message translates to:
  /// **'View sessions on a calendar'**
  String get proPageCalendarView;

  /// No description provided for @proPageArchiveActivities.
  ///
  /// In en, this message translates to:
  /// **'Archive activities'**
  String get proPageArchiveActivities;

  /// No description provided for @proPageHideFromStats.
  ///
  /// In en, this message translates to:
  /// **'Hide activities from stats'**
  String get proPageHideFromStats;

  /// No description provided for @proPageSaveCustomStatsFilters.
  ///
  /// In en, this message translates to:
  /// **'Save custom stats filters'**
  String get proPageSaveCustomStatsFilters;

  /// No description provided for @proPageWakeLock.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on while in full screen activities'**
  String get proPageWakeLock;

  /// No description provided for @proPageLiveActivitiesAndroid.
  ///
  /// In en, this message translates to:
  /// **'Ongoing notifications of in-progress sessions'**
  String get proPageLiveActivitiesAndroid;

  /// No description provided for @proPageLiveActivitiesAndroidUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Requires Android 8+'**
  String get proPageLiveActivitiesAndroidUnsupported;

  /// No description provided for @proPageLiveActivitiesApple.
  ///
  /// In en, this message translates to:
  /// **'Live Activities for in-progress sessions'**
  String get proPageLiveActivitiesApple;

  /// No description provided for @proPageLiveActivitiesAppleDynamicIsland.
  ///
  /// In en, this message translates to:
  /// **'Live Activity and Dynamic Island support for in-progress sessions'**
  String get proPageLiveActivitiesAppleDynamicIsland;

  /// No description provided for @proPageLiveActivitiesAppleUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Requires iOS 17+'**
  String get proPageLiveActivitiesAppleUnsupported;

  /// No description provided for @notificationPermissionPageDescAndroid.
  ///
  /// In en, this message translates to:
  /// **'Allow Activity Log to create ongoing notifications of in-progress sessions.'**
  String get notificationPermissionPageDescAndroid;
}

class _ActivityLogLocalizationsDelegate
    extends LocalizationsDelegate<ActivityLogLocalizations> {
  const _ActivityLogLocalizationsDelegate();

  @override
  Future<ActivityLogLocalizations> load(Locale locale) {
    return SynchronousFuture<ActivityLogLocalizations>(
      lookupActivityLogLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_ActivityLogLocalizationsDelegate old) => false;
}

ActivityLogLocalizations lookupActivityLogLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ActivityLogLocalizationsEn();
  }

  throw FlutterError(
    'ActivityLogLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
