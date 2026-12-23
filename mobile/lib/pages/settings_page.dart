import 'dart:async';
import 'dart:io';

import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/subscription_manager.dart';
import 'package:adair_flutter_lib/model/gen/adair_flutter_lib.pb.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:adair_flutter_lib/utils/date_range.dart';
import 'package:adair_flutter_lib/utils/dialog.dart';
import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:adair_flutter_lib/utils/log.dart';
import 'package:adair_flutter_lib/utils/page.dart';
import 'package:adair_flutter_lib/utils/widget.dart';
import 'package:adair_flutter_lib/widgets/app_version.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/widgets/min_divider.dart';
import 'package:adair_flutter_lib/widgets/right_chevron_icon.dart';
import 'package:adair_flutter_lib/wrappers/file_picker_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/io_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/url_launcher_wrapper.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/database/backup.dart';
import 'package:mobile/database/xlsx_export.dart';
import 'package:mobile/l10n/l10n_extension.dart';
import 'package:mobile/pages/activity_log_pro_page.dart';
import 'package:mobile/pages/feedback_page.dart';
import 'package:mobile/preferences_manager.dart';
import 'package:mobile/widgets/list_item.dart';
import 'package:mobile/widgets/list_picker.dart';
import 'package:mobile/widgets/my_page.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage();

  @override
  SettingsPageState createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  static const _rateAppStoreUrl =
      "itms-apps://itunes.apple.com/app/id1458926666?action=write-review";
  static const _playStoreUrl = "market://details?id=com.cohenadair.activitylog";
  static const _privacyUrl = "https://activitylog.ca/privacy-policy.html";
  static const _log = Log("SettingsPage");

  final GlobalKey _exportKey = GlobalKey();
  final GlobalKey _exportXlsxKey = GlobalKey();

  bool _isCreatingBackup = false;
  bool _isCreatingXlsx = false;
  bool _isImporting = false;

  @override
  Widget build(BuildContext context) {
    return MyPage(
      appBarStyle: MyPageAppBarStyle(
        title: L10n.get.app.settingsPageTitle,
        showLeadingProButton: true,
      ),
      child: ListView(
        children: <Widget>[
          _buildHeading(L10n.get.app.settingsPageHeadingSupportUs),
          _buildPro(),
          MinDivider(),
          _buildHeading(L10n.get.app.settingsPageHeadingOther),
          _buildLargestDurationPicker(),
          _buildHomeDateRangePicker(),
          MinDivider(),
          _buildHeading(L10n.get.app.settingsPageHeadingBackup),
          _buildExport(),
          _buildImport(),
          MinDivider(),
          _buildHeading(L10n.get.app.settingsPageHeadingExport),
          _buildExportXlsx(),
          MinDivider(),
          _buildHeading(L10n.get.app.settingsPageHeadingHelpAndFeedback),
          _buildContact(),
          _buildRate(),
          MinDivider(),
          _buildHeading(L10n.get.app.settingsPageHeadingAbout),
          _buildAbout(),
          _buildPrivacy(),
        ],
      ),
    );
  }

  Widget _buildHeading(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: paddingDefault,
        bottom: paddingSmall,
        left: paddingDefault,
        right: paddingDefault,
      ),
      child: SafeArea(child: Text(title, style: context.styleListHeading)),
    );
  }

  Widget _buildPro() {
    return ListItem(
      title: Text(L10n.get.app.settingsPagePro),
      onTap: () => ActivityLogProPage.present(context),
    );
  }

  Widget _buildLargestDurationPicker() {
    return LargestDurationBuilder(
      builder: (BuildContext context, DurationUnit durationUnit) {
        return ListPicker<DurationUnit>(
          pageTitle: L10n.get.app.settingsPageLargestDurationLabel,
          initialValues: {durationUnit},
          showsValueOnTrailing: true,
          onChanged: (selectedValues) {
            PreferencesManager.get.setLargestDurationUnit(selectedValues.first);
          },
          titleBuilder: (_) =>
              Text(L10n.get.app.settingsPageLargestDurationLabel),
          items: [
            ListPickerItem<DurationUnit>(
              title: L10n.get.app.settingsPageLargestDurationDays,
              subtitle: _getLargestDurationUnitSubtitle(DurationUnit.days),
              value: DurationUnit.days,
            ),
            ListPickerItem<DurationUnit>(
              title: L10n.get.app.settingsPageLargestDurationHours,
              subtitle: _getLargestDurationUnitSubtitle(DurationUnit.hours),
              value: DurationUnit.hours,
            ),
            ListPickerItem<DurationUnit>(
              title: L10n.get.app.settingsPageLargestDurationMinutes,
              subtitle: _getLargestDurationUnitSubtitle(DurationUnit.minutes),
              value: DurationUnit.minutes,
            ),
          ],
        );
      },
    );
  }

  String _getLargestDurationUnitSubtitle(DurationUnit unit) {
    return formatDurations(
      largestDurationUnit: unit,
      context: context,
      durations: [const Duration(days: 3, hours: 15, minutes: 30, seconds: 55)],
    );
  }

  Widget _buildHomeDateRangePicker() {
    return HomeDateRangeBuilder(
      builder: (BuildContext context, DateRange dateRange) {
        return ListPicker<DateRange>(
          pageTitle: L10n.get.app.settingsPageHomeDateRangeLabel,
          initialValues: {dateRange},
          showsValueOnTrailing: true,
          onChanged: (selectedValues) {
            PreferencesManager.get.setHomeDateRange(selectedValues.first);
          },
          titleBuilder: (_) =>
              Text(L10n.get.app.settingsPageHomeDateRangeLabel),
          listHeader: Text(L10n.get.app.settingsPageHomeDateRangeDescription),
          items: [
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.allDates),
            ),
            ListPickerItem.divider(),
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.today),
            ),
            ListPickerItem.divider(),
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.thisWeek),
            ),
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.thisMonth),
            ),
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.thisYear),
            ),
            ListPickerItem.divider(),
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.last7Days),
            ),
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.last30Days),
            ),
            _buildDisplayDateRangeItem(
              DateRange(period: DateRange_Period.last12Months),
            ),
          ],
        );
      },
    );
  }

  ListPickerItem<DateRange> _buildDisplayDateRangeItem(DateRange dateRange) {
    return ListPickerItem<DateRange>(
      title: dateRange.displayName,
      value: dateRange,
    );
  }

  Widget _buildContact() {
    return ListItem(
      title: Text(L10n.get.app.settingsPageContactLabel),
      trailing: RightChevronIcon(),
      onTap: () => push(context, FeedbackPage()),
    );
  }

  Widget _buildRate() {
    return ListItem(
      title: Text(L10n.get.app.settingsPageRateLabel),
      onTap: () async {
        String url;
        String errorMessage;

        if (IoWrapper.get.isAndroid) {
          url = _playStoreUrl;
          errorMessage = L10n.get.app.settingsPageAndroidErrorRateMessage;
        } else {
          url = _rateAppStoreUrl;
          errorMessage = L10n.get.app.settingsPageIosErrorRateMessage;
        }

        if (await UrlLauncherWrapper.get.canLaunch(url)) {
          await UrlLauncherWrapper.get.launch(url);
        } else if (mounted) {
          showErrorDialog(context: context, description: Text(errorMessage));
        }
      },
    );
  }

  Widget _buildAbout() {
    return AppVersion(
      inListTile: true,
      style: Theme.of(
        context,
      ).textTheme.titleMedium!.copyWith(color: context.colorSecondaryText),
    );
  }

  Widget _buildPrivacy() {
    return ListItem(
      title: Text(L10n.get.app.settingsPagePrivacyPolicy),
      onTap: () => UrlLauncherWrapper.get.launch(
        _privacyUrl,
        mode: LaunchMode.externalApplication,
      ),
    );
  }

  Widget _buildExport() {
    return ListItem(
      key: _exportKey,
      title: Text(L10n.get.app.settingsPageExportLabel),
      subtitle: Text(L10n.get.app.settingsPageExportDescription),
      trailing: _isCreatingBackup
          ? const Loading.minimized()
          : const SizedBox(),
      onTap: () {
        setState(() => _isCreatingBackup = true);
        _startExport(_exportKey.globalPosition());
      },
    );
  }

  Widget _buildExportXlsx() {
    return ListItem(
      key: _exportXlsxKey,
      title: Text(L10n.get.app.settingsPageExportXlsxLabel),
      subtitle: Text(L10n.get.app.settingsPageExportXlsxDescription),
      trailing: _isCreatingXlsx ? const Loading.minimized() : const SizedBox(),
      onTap: () {
        if (SubscriptionManager.get.isFree) {
          ActivityLogProPage.present(context);
          return;
        }
        setState(() => _isCreatingXlsx = true);
        _startExportXlsx(_exportXlsxKey.globalPosition());
      },
    );
  }

  Widget _buildImport() {
    return ListItem(
      title: Text(L10n.get.app.settingsPageImportLabel),
      subtitle: Text(L10n.get.app.settingsPageImportDescription),
      trailing: _isImporting ? const Loading.minimized() : const SizedBox(),
      onTap: _startImport,
    );
  }

  Future<void> _startExport(Rect? sharePositionOrigin) async {
    await _shareFile(
      sharePositionOrigin,
      await export(),
      mimeType: "text/plain",
      onDone: () => _isCreatingBackup = false,
    );
  }

  Future<void> _startExportXlsx(Rect? sharePositionOrigin) async {
    await _shareFile(
      sharePositionOrigin,
      await exportXlsx(),
      onDone: () => _isCreatingXlsx = false,
    );
  }

  Future<void> _shareFile(
    Rect? sharePositionOrigin,
    String path, {
    String? mimeType,
    required void Function() onDone,
  }) async {
    if (!mounted) {
      return;
    }

    setState(onDone);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: mimeType)],
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  void _startImport() async {
    FilePickerResult? result;
    try {
      result = await FilePickerWrapper.get.pickFiles();
    } catch (e) {
      // Some old Android devices fail to pick from the downloads folder.
      _log.e(e, reason: "Failed to pick a file to import");

      if (mounted) {
        showErrorDialog(
          context: context,
          description: Text(L10n.get.app.settingsPageImportFailed),
        );
      }
      return;
    }

    if (result == null || result.files.isEmpty) {
      return;
    }

    if (mounted) {
      showWarningDialog(
        context: context,
        description: Text(L10n.get.app.settingsPageImportWarning),
        onContinue: () {
          setState(() {
            _isImporting = true;
          });

          _import(File(result!.files.first.path!));
        },
      );
    }
  }

  void _import(File file) async {
    String? jsonString;

    try {
      // This method will throw an exception for non-text files, such as
      // an image or archive.
      jsonString = await file.readAsString();
    } on Exception {
      if (mounted) {
        showErrorDialog(
          context: context,
          description: Text(L10n.get.app.settingsPageImportBadFile),
        );
      }
    }

    if (jsonString != null) {
      ImportResult result = await import(json: jsonString);

      if (mounted) {
        if (result == ImportResult.success) {
          showOkDialog(
            context: context,
            description: Text(L10n.get.app.settingsPageImportSuccess),
          );
        } else {
          _showImportError(result, file);
        }
      }
    }

    if (!mounted) {
      return;
    }

    setState(() => _isImporting = false);
  }

  void _showImportError(ImportResult result, File importFile) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(L10n.get.app.error),
        content: Text(L10n.get.app.settingsPageImportFailed),
        actions: <Widget>[
          DialogButton(
            label: L10n.get.app.settingsPageImportSendLogs,
            popsOnTap: false,
            onTap: () {
              Navigator.of(context).pop();
              present(
                this.context,
                FeedbackPage(
                  error: result.toString(),
                  errorDetails: "Import",
                  attachmentPath: importFile.path,
                ),
              );
            },
          ),
          DialogButton(label: L10n.get.app.done),
        ],
      ),
    );
  }
}
