import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:adair_flutter_lib/managers/properties_manager.dart';
import 'package:adair_flutter_lib/managers/subscription_manager.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:adair_flutter_lib/utils/firebase_setup.dart';
import 'package:adair_flutter_lib/widgets/adair_flutter_lib_app.dart';
import 'package:adair_install_attribution/install_attribution_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/localizations.dart';
import 'package:mobile/l10n/syncfusion_localizations.dart';
import 'package:mobile/live_activities_manager.dart';
import 'package:mobile/pages/main_page.dart';
import 'package:mobile/preferences_manager.dart';

import 'database/data_manager.dart';
import 'report_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupFirebase();
  runApp(ActivityLog());
}

class ActivityLog extends StatefulWidget {
  @override
  ActivityLogState createState() => ActivityLogState();
}

class ActivityLogState extends State<ActivityLog> {
  static const double _borderWidth = 2.0;

  /// Matches Flutter's default.
  static const double _selectionOpacity = 0.4;

  @override
  void initState() {
    super.initState();

    AdairFlutterLibAppConfig.get.init(
      appName: "Activity Log",
      companyName: "Cohen Adair",
      landingLogo: "assets/app.svg",
      proLogo: "assets/app.svg",
      appStoreId: "1458926666",
      colorAppTheme: Colors.green,
    );

    AppReviewManager.get.configure(eventThreshold: 15);
  }

  @override
  Widget build(BuildContext context) {
    return AdairFlutterLibApp(
      managers: [
        TimeManager.get,
        PropertiesManager.get,
        SubscriptionManager.get,
        AppReviewManager.get,
        InstallAttributionManager.get,
        ContactInfoManager.get,

        // App managers.
        PreferencesManager.get,
        DataManager.get,
        ReportManager.get,
        LiveActivitiesManager.get,
      ],
      theme: AdairFlutterLibTheme.light().copyWith(
        buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
        iconTheme: IconThemeData(
          color: AdairFlutterLibAppConfig.get.colorAppTheme,
        ),
        listTileTheme: ListTileThemeData(
          iconColor: AdairFlutterLibAppConfig.get.colorAppTheme,
        ),
        progressIndicatorTheme: ProgressIndicatorThemeData(
          color: AdairFlutterLibAppConfig.get.colorAppTheme,
        ),
        checkboxTheme: _checkboxThemeData(),
        extensions: _themeExtensions(),
      ),
      darkTheme: AdairFlutterLibTheme.dark().copyWith(
        inputDecorationTheme: InputDecorationTheme(
          floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
            return TextStyle(
              color:
                  (states.contains(WidgetState.focused) &&
                      !states.contains(WidgetState.error))
                  ? AdairFlutterLibAppConfig.get.colorAppTheme
                  : null,
            );
          }),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: AdairFlutterLibAppConfig.get.colorAppTheme,
              width: _borderWidth,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(foregroundColor: _appThemeColor()),
        ),
        iconTheme: IconThemeData(
          color: AdairFlutterLibAppConfig.get.colorAppTheme,
        ),
        checkboxTheme: _checkboxThemeData(),
        radioTheme: _radioThemeData(),
        textSelectionTheme: _textSelectionThemeData(),
        expansionTileTheme: ExpansionTileThemeData(
          textColor: AdairFlutterLibAppConfig.get.colorAppTheme,
          iconColor: AdairFlutterLibAppConfig.get.colorAppTheme,
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          selectedItemColor: AdairFlutterLibAppConfig.get.colorAppTheme,
        ),
        progressIndicatorTheme: ProgressIndicatorThemeData(
          color: AdairFlutterLibAppConfig.get.colorAppTheme,
        ),
        timePickerTheme: TimePickerThemeData(
          dialHandColor: AdairFlutterLibAppConfig.get.colorAppTheme,
          hourMinuteTextColor: _timePickerTextColor(),
          hourMinuteColor: _timePickerTimeColor(),
          dayPeriodTextColor: _timePickerTextColor(),
          dayPeriodColor: _timePickerTimeColor(),
        ),
        datePickerTheme: DatePickerThemeData(
          dayOverlayColor: _appThemeColor(),
          dayBackgroundColor: _selectedBackgroundColor(),
          todayForegroundColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : AdairFlutterLibAppConfig.get.colorAppTheme,
          ),
          todayBackgroundColor: _selectedBackgroundColor(),
        ),
        extensions: _themeExtensions(),
      ),
      themeMode: AdairFlutterLibAppConfig.get.themeMode(),
      homeBuilder: (_) => MainPage(),
      localizationsDelegates: [
        ActivityLogLocalizations.delegate,
        const SyncfusionLocalizationsDelegate(),
      ],
    );
  }

  WidgetStateColor _timePickerTextColor() {
    return WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? AdairFlutterLibAppConfig.get.colorAppTheme
          : Colors.white,
    );
  }

  WidgetStateColor _timePickerTimeColor() {
    return WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? AdairFlutterLibAppConfig.get.colorAppTheme.withValues(alpha: 0.24)
          : ThemeData.dark().colorScheme.onSurface.withValues(alpha: 0.12),
    );
  }

  WidgetStateColor _appThemeColor() {
    return WidgetStateColor.resolveWith(
      (_) => AdairFlutterLibAppConfig.get.colorAppTheme,
    );
  }

  WidgetStateColor _selectedBackgroundColor() {
    return WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? AdairFlutterLibAppConfig.get.colorAppTheme
          : Colors.transparent,
    );
  }

  CheckboxThemeData _checkboxThemeData() {
    return CheckboxThemeData(
      fillColor: _selectedBackgroundColor(),
      side: BorderSide(
        color: AdairFlutterLibAppConfig.get.colorAppTheme,
        width: 2.0,
      ),
    );
  }

  RadioThemeData _radioThemeData() {
    return RadioThemeData(
      // Null falls back to the default color.
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AdairFlutterLibAppConfig.get.colorAppTheme
            : null,
      ),
    );
  }

  TextSelectionThemeData _textSelectionThemeData() {
    final color = AdairFlutterLibAppConfig.get.colorAppTheme;
    return TextSelectionThemeData(
      cursorColor: color,
      selectionColor: color.withValues(alpha: _selectionOpacity),
      selectionHandleColor: color,
    );
  }

  List<ThemeExtension> _themeExtensions() => [
    const AdairFlutterLibThemeExtension(app: Colors.green, onApp: Colors.white),
  ];
}
