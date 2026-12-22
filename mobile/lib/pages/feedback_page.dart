import 'package:adair_flutter_lib/pages/feedback_page.dart' as lib;
import 'package:material_ui/material_ui.dart';
import 'package:mobile/database/data_manager.dart';

/// The shared feedback page, with Activity Log's database available to attach.
class FeedbackPage extends StatelessWidget {
  /// See [lib.FeedbackPage.title].
  final String? title;

  /// See [lib.FeedbackPage.error].
  final String? error;

  /// See [lib.FeedbackPage.errorDetails].
  final String? errorDetails;

  /// See [lib.FeedbackPage.attachmentPath].
  final String? attachmentPath;

  const FeedbackPage({
    this.title,
    this.error,
    this.errorDetails,
    this.attachmentPath,
  });

  @override
  Widget build(BuildContext context) {
    return lib.FeedbackPage(
      title: title,
      error: error,
      errorDetails: errorDetails,
      attachmentPath: attachmentPath,
      databasePath: DataManager.get.databasePath,
    );
  }
}
