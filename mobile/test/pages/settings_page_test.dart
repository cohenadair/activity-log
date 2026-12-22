import 'dart:io';

import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/model/gen/adair_flutter_lib.pb.dart';
import 'package:adair_flutter_lib/pages/pro_page.dart';
import 'package:adair_flutter_lib/utils/duration.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/l10n/l10n_extension.dart';
import 'package:mobile/pages/activity_log_pro_page.dart';
import 'package:mobile/pages/feedback_page.dart';
import 'package:mobile/pages/settings_page.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../adair-flutter-lib/test/test_utils/testable.dart';
import '../../../../adair-flutter-lib/test/test_utils/widget.dart';
import '../stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers.create();

    when(managers.lib.appConfig.proLogo).thenReturn("assets/app.svg");
    when(managers.lib.appConfig.appName).thenReturn("Activity Log");

    when(
      managers.preferencesManager.largestDurationUnit,
    ).thenReturn(DurationUnit.days);
    when(
      managers.preferencesManager.homeDateRange,
    ).thenReturn(DateRange(period: DateRange_Period.allDates));

    when(
      managers.lib.subscriptionManager.subscriptions(),
    ).thenAnswer((_) => Future.value(null));
    when(managers.lib.subscriptionManager.isPro).thenReturn(false);
    when(managers.lib.subscriptionManager.isFree).thenReturn(true);
    when(
      managers.lib.subscriptionManager.stream,
    ).thenAnswer((_) => const Stream.empty());

    when(managers.lib.ioWrapper.isIOS).thenReturn(false);
    when(managers.lib.ioWrapper.isAndroid).thenReturn(true);

    when(
      managers.liveActivitiesManager.isSupported(),
    ).thenAnswer((_) => Future.value(true));

    when(managers.lib.packageInfoWrapper.fromPlatform()).thenAnswer(
      (_) => Future.value(
        PackageInfo(
          appName: "Activity Log",
          packageName: "com.test.activitylog",
          version: "1.0.0",
          buildNumber: "1",
        ),
      ),
    );
  });

  Future<void> scrollToAndTap(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(find.text(text), 100);
    await ensureVisibleAndSettle(tester, find.text(text));
    await tapAndSettle(tester, find.text(text));
  }

  testWidgets("ProPage is shown", (tester) async {
    managers.lib.stubIosDeviceInfo();
    await tester.pumpWidget(Testable((_) => SettingsPage()));

    await tapAndSettle(tester, find.text("Activity Log Pro"));
    expect(find.byType(ProPage), findsOneWidget);
  });

  testWidgets("Export XLSX tap shows pro page when subscription is free", (
    tester,
  ) async {
    managers.lib.stubIosDeviceInfo();
    when(managers.lib.subscriptionManager.isPro).thenReturn(false);
    when(managers.lib.subscriptionManager.isFree).thenReturn(true);

    await tester.pumpWidget(Testable((_) => SettingsPage()));
    await ensureVisibleAndSettle(tester, find.text("Excel Spreadsheet"));
    await tapAndSettle(tester, find.text("Excel Spreadsheet"));

    expect(find.byType(ActivityLogProPage), findsOneWidget);
  });

  testWidgets("Export XLSX tap does not show pro page when subscribed", (
    tester,
  ) async {
    managers.lib.stubIosDeviceInfo();
    when(managers.lib.subscriptionManager.isPro).thenReturn(true);
    when(managers.lib.subscriptionManager.isFree).thenReturn(false);
    when(
      managers.lib.pathProviderWrapper.temporaryPath,
    ).thenAnswer((_) async => Directory.systemTemp.path);
    when(managers.dataManager.activities).thenAnswer((_) async => []);

    await tester.pumpWidget(Testable((_) => SettingsPage()));
    await ensureVisibleAndSettle(tester, find.text("Excel Spreadsheet"));
    await tester.tap(find.text("Excel Spreadsheet"));
    await tester.pump();

    expect(find.byType(ActivityLogProPage), findsNothing);
  });

  testWidgets("Rate launches the Play Store on Android", (tester) async {
    managers.lib.stubAndroidDeviceInfo();
    when(
      managers.lib.urlLauncherWrapper.canLaunch(any),
    ).thenAnswer((_) async => true);
    when(
      managers.lib.urlLauncherWrapper.launch(any),
    ).thenAnswer((_) async => true);

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Rate Activity Log");

    verify(
      managers.lib.urlLauncherWrapper.launch(
        "market://details?id=com.cohenadair.activitylog",
      ),
    ).called(1);
  });

  testWidgets("Rate launches the App Store on iOS", (tester) async {
    managers.lib.stubIosDeviceInfo();
    when(
      managers.lib.urlLauncherWrapper.canLaunch(any),
    ).thenAnswer((_) async => true);
    when(
      managers.lib.urlLauncherWrapper.launch(any),
    ).thenAnswer((_) async => true);

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Rate Activity Log");

    verify(
      managers.lib.urlLauncherWrapper.launch(
        "itms-apps://itunes.apple.com/app/id1458926666?action=write-review",
      ),
    ).called(1);
  });

  testWidgets("Rate shows Android error when store can't launch", (
    tester,
  ) async {
    managers.lib.stubAndroidDeviceInfo();
    when(
      managers.lib.urlLauncherWrapper.canLaunch(any),
    ).thenAnswer((_) async => false);

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Rate Activity Log");

    expect(
      find.text(L10n.get.app.settingsPageAndroidErrorRateMessage),
      findsOneWidget,
    );
    verifyNever(managers.lib.urlLauncherWrapper.launch(any));
  });

  testWidgets("Rate shows iOS error when store can't launch", (tester) async {
    managers.lib.stubIosDeviceInfo();
    when(
      managers.lib.urlLauncherWrapper.canLaunch(any),
    ).thenAnswer((_) async => false);

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Rate Activity Log");

    expect(
      find.text(L10n.get.app.settingsPageIosErrorRateMessage),
      findsOneWidget,
    );
    verifyNever(managers.lib.urlLauncherWrapper.launch(any));
  });

  testWidgets("Privacy Policy launches in an external app", (tester) async {
    managers.lib.stubIosDeviceInfo();
    when(
      managers.lib.urlLauncherWrapper.launch(any, mode: anyNamed("mode")),
    ).thenAnswer((_) async => true);

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Privacy Policy");

    verify(
      managers.lib.urlLauncherWrapper.launch(
        "https://activitylog.ca/privacy-policy.html",
        mode: LaunchMode.externalApplication,
      ),
    ).called(1);
  });

  testWidgets("Import shows an error when picking a file fails", (
    tester,
  ) async {
    when(
      managers.lib.filePickerWrapper.pickFiles(),
    ).thenAnswer((_) => Future.error(Exception("Test")));

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Import");
    await tester.pumpAndSettle();

    expect(find.textContaining("Something went wrong."), findsOneWidget);
    expect(find.text("CONTINUE"), findsNothing);
  });

  testWidgets("Import does nothing when no file is picked", (tester) async {
    when(
      managers.lib.filePickerWrapper.pickFiles(),
    ).thenAnswer((_) => Future.value(null));

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Import");
    await tester.pumpAndSettle();

    expect(find.textContaining("Something went wrong."), findsNothing);
    expect(find.text("CONTINUE"), findsNothing);
  });

  testWidgets("Send Logs opens the feedback page with the failed file", (
    tester,
  ) async {
    managers.lib.stubIosDeviceInfo();
    when(managers.lib.contactInfoManager.name).thenReturn(null);
    when(managers.lib.contactInfoManager.email).thenReturn(null);
    when(managers.dataManager.databasePath).thenReturn("/test.db");

    // Valid JSON that isn't an object, so the import fails.
    var file = File("${Directory.systemTemp.createTempSync().path}/bad.dat")
      ..writeAsStringSync("[]");
    when(managers.lib.filePickerWrapper.pickFiles()).thenAnswer(
      (_) => Future.value(
        FilePickerResult([
          PlatformFile(name: "bad.dat", size: 2, path: file.path),
        ]),
      ),
    );

    await pumpContext(tester, (_) => SettingsPage());
    await scrollToAndTap(tester, "Import");
    await tester.tap(find.text("CONTINUE"));
    // Reading the file takes several real I/O steps, each needing a pump.
    for (var i = 0; i < 20 && find.text("SEND LOGS").evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text("SEND LOGS"));

    var page = tester.widget<FeedbackPage>(find.byType(FeedbackPage));
    expect(page.attachmentPath, file.path);
    expect(page.error, isNotEmpty);
  });
}
