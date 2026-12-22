import 'package:adair_flutter_lib/pages/feedback_page.dart' as lib;
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/database/data_manager.dart';
import 'package:mobile/pages/feedback_page.dart';
import 'package:mockito/mockito.dart';

import '../../../../adair-flutter-lib/test/test_utils/testable.dart';
import '../mocks/mocks.mocks.dart';
import '../stubbed_managers.dart';

void main() {
  setUp(() async {
    await StubbedManagers.create();
    var dataManager = MockDataManager();
    when(dataManager.databasePath).thenReturn("/test.db");
    DataManager.set(dataManager);
  });

  testWidgets("The database can be attached", (tester) async {
    await pumpContext(tester, (_) => const FeedbackPage());
    expect(
      tester
          .widget<lib.FeedbackPage>(find.byType(lib.FeedbackPage))
          .databasePath,
      "/test.db",
    );
  });

  testWidgets("Parameters are passed to the shared page", (tester) async {
    await pumpContext(
      tester,
      (_) => const FeedbackPage(
        title: "Title",
        error: "Error",
        errorDetails: "Details",
        attachmentPath: "/a.dat",
      ),
    );
    var page = tester.widget<lib.FeedbackPage>(find.byType(lib.FeedbackPage));
    expect(page.title, "Title");
    expect(page.error, "Error");
    expect(page.errorDetails, "Details");
    expect(page.attachmentPath, "/a.dat");
  });
}
