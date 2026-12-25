import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:adair_flutter_lib/utils/log.dart';
import 'package:adair_flutter_lib/wrappers/path_provider_wrapper.dart';
import 'package:mobile/database/data_manager.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/model/report.dart';
import 'package:mobile/model/session.dart';
import 'package:mobile/preferences_manager.dart';
import 'package:mobile/report_manager.dart';
import 'package:quiver/strings.dart';

import '../utils/date_range.dart';
import '../utils/duration.dart';

enum ImportResult {
  success,
  errorNullInput,
  errorReplacingData,
  errorDecodingJson,
  errorActivitiesNotList,
  errorActivityNotMap,
  errorActivityInvalid,
  errorSessionsNotList,
  errorSessionNotMap,
  errorSessionInvalid,
  errorSessionActivityMissing,
}

const _log = Log("Backup");

const _keyActivities = "activities";
const _keySessions = "sessions";
const _keyReports = "reports";

const _backupFileName = "ActivityLogBackup.dat";

const _keyPreferences = "preferences";
const _keyPreferencesLargestDurationUnit = "largest_duration_unit";
const _keyPreferencesHomeDateRange = "home_date_range";

Future<Map<String, dynamic>> _fetchExportData() async {
  Map<String, dynamic> jsonMap = {};

  // Activities.
  List<Activity> activityList = await DataManager.get.activities;
  jsonMap[_keyActivities] = activityList.map((activity) {
    if (activity.isRunning) {
      // End any running activities. This ensures that when the database
      // is imported, there isn't a potentially long session in progress.
      activity = (ActivityBuilder.fromActivity(
        activity,
      )..currentSessionId = null).build;
    }

    return activity.toJson();
  }).toList();

  // Sessions.
  List<Session> sessionList = await DataManager.get.sessions;
  jsonMap[_keySessions] = sessionList.map((session) {
    if (session.inProgress) {
      // End any running sessions. This ensures that when the database
      // is imported, there isn't a potentially long session in progress.
      session = SessionBuilder.fromSession(session).endNow().build;
    }
    return session.toMap();
  }).toList();

  // Reports.
  List<Report> reportList = await ReportManager.get.reports();
  jsonMap[_keyReports] = reportList.map((report) => report.toMap()).toList();

  // Preferences.
  jsonMap[_keyPreferences] = <String, dynamic>{};
  jsonMap[_keyPreferences][_keyPreferencesLargestDurationUnit] =
      PreferencesManager.get.largestDurationUnit.preferenceValue;
  jsonMap[_keyPreferences][_keyPreferencesHomeDateRange] = PreferencesManager
      .get
      .homeDateRange
      .writeToJson();

  return jsonMap;
}

/// Serializes the database to a backup file in the temporary directory and
/// returns the file path.
Future<String> export() async {
  final map = await _fetchExportData();
  final tempPath = await PathProviderWrapper.get.temporaryPath;
  final path = "$tempPath/$_backupFileName";
  await Isolate.run(() async {
    await File(path).writeAsString(jsonEncode(map));
  });
  return path;
}

/// Returns an [ImportResult] from parsing the given JSON and replacing the
/// current database contents.
///
/// All of the data is checked before the database is changed, and is replaced in
/// a single transaction, so the current data is kept if the import fails.
///
/// Note that this method includes aggressive error handling because the import
/// file is just a JSON file that can be modified by anyone. We can't
/// guarantee that the user didn't modify the file after it was exported, or
/// that they even selected the correct JSON file.
Future<ImportResult> import({String? json}) async {
  if (isEmpty(json)) {
    return ImportResult.errorNullInput;
  }

  dynamic decoded;
  try {
    decoded = jsonDecode(json!);
  } on FormatException {
    return ImportResult.errorDecodingJson;
  }

  // Valid JSON that isn't an object (e.g. a list), so it can't be a backup.
  if (decoded is! Map<String, dynamic>) {
    return ImportResult.errorDecodingJson;
  }
  final jsonMap = decoded;

  // Get activities to add.
  if (jsonMap[_keyActivities] is! List) {
    return ImportResult.errorActivitiesNotList;
  }

  List<dynamic> activityListJson = jsonMap[_keyActivities];
  List<Activity> activitiesToAdd = [];
  for (var activityJson in activityListJson) {
    if (activityJson is! Map<String, dynamic>) {
      return ImportResult.errorActivityNotMap;
    }

    Activity activity;
    try {
      activity = Activity.fromMap(activityJson);
    } catch (e, stackTrace) {
      _log.e(e, reason: "Malformed activity", stackTrace: stackTrace);
      return ImportResult.errorActivityInvalid;
    }

    // ID and name can't be empty, and the activity can't be running.
    if (isEmpty(activity.id) || isEmpty(activity.name) || activity.isRunning) {
      return ImportResult.errorActivityInvalid;
    } else {
      activitiesToAdd.add(activity);
    }
  }

  // Get sessions to add.
  if (jsonMap[_keySessions] is! List) {
    return ImportResult.errorSessionsNotList;
  }

  List<dynamic> sessionListJson = jsonMap[_keySessions];
  List<Session> sessionsToAdd = [];
  final activityIds = activitiesToAdd.map((e) => e.id).toSet();
  for (var sessionJson in sessionListJson) {
    if (sessionJson is! Map<String, dynamic>) {
      return ImportResult.errorSessionNotMap;
    }

    Session session;
    try {
      session = Session.fromMap(sessionJson);
    } catch (e, stackTrace) {
      _log.e(e, reason: "Malformed session", stackTrace: stackTrace);
      return ImportResult.errorSessionInvalid;
    }

    // ID, start time, and session ID can't be empty, and the session must be
    // complete.
    if (isEmpty(session.id) ||
        isEmpty(session.activityId) ||
        session.startTimestamp == -1 ||
        session.endTimestamp == null) {
      return ImportResult.errorSessionInvalid;
    }

    // The rest of the app assumes a session's activity always exists.
    if (!activityIds.contains(session.activityId)) {
      return ImportResult.errorSessionActivityMissing;
    }

    sessionsToAdd.add(session);
  }

  // Get reports to add. Use lenient handling — skip malformed entries.
  List<Report> reportsToAdd = [];
  if (jsonMap[_keyReports] is List) {
    for (var reportJson in jsonMap[_keyReports] as List) {
      if (reportJson is! Map<String, dynamic>) {
        continue;
      }
      try {
        reportsToAdd.add(Report.fromMap(reportJson));
      } catch (e, stackTrace) {
        _log.e(e, reason: "Malformed report", stackTrace: stackTrace);
      }
    }
  }

  try {
    await DataManager.get.replaceAll(
      activities: activitiesToAdd,
      sessions: sessionsToAdd,
      reports: reportsToAdd,
    );
  } catch (e, stackTrace) {
    // Database exceptions include the values being saved, such as activity
    // names, so only the type is logged.
    _log.e(
      Exception("${e.runtimeType}"),
      reason: "Failed to replace data",
      stackTrace: stackTrace,
    );
    return ImportResult.errorReplacingData;
  }

  // Update preferences. We have less strict error handling here since we can
  // just default to the current preferences.
  if (jsonMap[_keyPreferences] is Map<String, dynamic>) {
    Map<String, dynamic> preferences = jsonMap[_keyPreferences];

    if (preferences[_keyPreferencesHomeDateRange] is String) {
      PreferencesManager.get.setHomeDateRange(
        DateRanges.fromPreference(preferences[_keyPreferencesHomeDateRange]),
      );
    }

    if (preferences[_keyPreferencesLargestDurationUnit] is int) {
      final durationUnit = DurationUnits.fromPreferenceValue(
        preferences[_keyPreferencesLargestDurationUnit],
      );

      if (durationUnit != null) {
        PreferencesManager.get.setLargestDurationUnit(durationUnit);
      }
    }
  }

  return ImportResult.success;
}
