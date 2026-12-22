import 'dart:async';

import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/managers/subscription_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/database/data_manager.dart';
import 'package:mobile/l10n/l10n_extension.dart';
import 'package:mobile/pages/activities_page.dart';
import 'package:mobile/pages/activity_log_pro_page.dart';
import 'package:mobile/pages/settings_page.dart';
import 'package:mobile/pages/stats_page.dart';

class MainPage extends StatefulWidget {
  const MainPage();

  @override
  MainPageState createState() => MainPageState();
}

class MainPageState extends State<MainPage> {
  static const _proPagePromptFrequency = 10;

  int _currentItemIndex = 0;

  late final StreamSubscription<SessionEvent> _sessionSub;

  List<_BarItemData> get _navItems {
    return [
      _BarItemData(
        page: ActivitiesPage(),
        item: BottomNavigationBarItem(
          icon: const Icon(Icons.home),
          label: L10n.get.app.navigationBarHome,
        ),
      ),
      _BarItemData(
        page: StatsPage(),
        item: BottomNavigationBarItem(
          icon: const Icon(Icons.show_chart),
          label: L10n.get.app.navigationBarStats,
        ),
      ),
      _BarItemData(
        page: SettingsPage(),
        item: BottomNavigationBarItem(
          icon: const Icon(Icons.settings),
          label: L10n.get.app.navigationBarSettings,
        ),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _sessionSub = DataManager.get.sessionStream.listen(_onSessionEvent);
  }

  @override
  void dispose() {
    _sessionSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navItems = _navItems;

    return Scaffold(
      // An IndexedStack is an easy way to keep page states while navigating
      // the app.
      body: IndexedStack(
        index: _currentItemIndex,
        children: navItems.map((barItem) => barItem.page).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentItemIndex,
        items: navItems.map((_BarItemData data) => data.item).toList(),
        onTap: (int index) {
          setState(() {
            _currentItemIndex = index;
          });
        },
      ),
    );
  }

  Future<void> _onSessionEvent(SessionEvent event) async {
    if (event.type != SessionEventType.ended) {
      return;
    }

    final count = await DataManager.get.sessionCount;
    if (!mounted) {
      return;
    }

    var didShowProUpsell = false;
    if (SubscriptionManager.get.isFree &&
        count % _proPagePromptFrequency == 0) {
      ActivityLogProPage.present(context);
      didShowProUpsell = true;
    }

    await AppReviewManager.get.onQualifyingEventOccurred(
      skip: didShowProUpsell,
    );
  }
}

class _BarItemData {
  final Widget page;
  final BottomNavigationBarItem item;

  _BarItemData({required this.page, required this.item});
}
