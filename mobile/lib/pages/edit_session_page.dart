import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:adair_flutter_lib/utils/date_time.dart';
import 'package:adair_flutter_lib/widgets/checkbox_input.dart';
import 'package:adair_flutter_lib/widgets/date_time_picker.dart';
import 'package:adair_flutter_lib/widgets/input_controller.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/l10n_extension.dart';
import 'package:mobile/model/activity.dart';
import 'package:mobile/model/session.dart';
import 'package:mobile/widgets/edit_page.dart';
import 'package:mobile/widgets/text.dart';
import 'package:timezone/timezone.dart';

import '../database/data_manager.dart';

class EditSessionPage extends StatefulWidget {
  final Activity _activity;
  final Session? _editingSession;

  const EditSessionPage({required Activity activity, Session? editingSession})
    : _activity = activity,
      _editingSession = editingSession;

  @override
  EditSessionPageState createState() => EditSessionPageState();
}

class EditSessionPageState extends State<EditSessionPage> {
  final _formKey = GlobalKey<FormState>();

  Activity get _activity => widget._activity;

  Session? get _editingSession => widget._editingSession;

  bool get _isEditing => _editingSession != null;

  bool get _isEditingInProgress => _isEditing && _editingSession!.inProgress;

  /// The start and end when the page was opened, accurate to the millisecond.
  late final TZDateTime _initialStart;
  late final TZDateTime _initialEnd;

  late final DateTimeInputController _startController;
  late final DateTimeInputController _endController;
  late bool _isBanked;

  String? _formValidationValue;

  @override
  void initState() {
    super.initState();

    _initialStart = _editingSession?.startDateTime ?? TimeManager.get.now();
    _initialEnd = _editingSession?.endDateTime ?? _initialStart;
    _isBanked = _editingSession?.isBanked ?? false;

    _startController = DateTimeInputController(value: _initialStart);
    _endController = DateTimeInputController(value: _initialEnd);
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EditPage(
      title: _isEditing
          ? L10n.get.app.editSessionPageEditTitle(_activity.name)
          : L10n.get.app.editSessionPageNewTitle(_activity.name),
      padding: insetsVerticalSmall,
      onSave: _onPressedSaveButton,
      onDelete: () => DataManager.get.deleteSession(_editingSession!),
      deleteDescription: L10n.get.app.sessionListDeleteMessage,
      isEditingCallback: () => _isEditing,
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AnimatedErrorText(
              _formValidationValue,
              padding: const EdgeInsets.only(
                left: paddingDefault,
                right: paddingDefault,
                top: paddingSmall,
                bottom: paddingSmall,
              ),
            ),
            _buildStart(),
            Container(height: paddingDefault),
            _buildEnd(),
            Container(height: paddingDefault),
            CheckboxInput(
              label: L10n.get.app.editSessionPageBankedSession,
              helpText: L10n.get.app.editSessionPageBankedSessionDescription,
              value: _isBanked,
              padding: insetsHorizontalDefault,
              onChanged: (value) => setState(() => _isBanked = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStart() {
    return DateTimePicker(
      datePicker: DatePicker(
        label: L10n.get.app.editSessionPageStartDate,
        controller: _startController,
        lastDate: TimeManager.get.now(),
        validator: _validateStartDate,
      ),
      timePicker: TimePicker(
        label: L10n.get.app.editSessionPageStartTime,
        controller: _startController,
        validator: _validateStartTime,
      ),
    );
  }

  Widget _buildEnd() {
    return DateTimePicker(
      datePicker: DatePicker(
        label: L10n.get.app.editSessionPageEndDate,
        controller: _endController,
        lastDate: TimeManager.get.now(),
        enabled: !_isEditingInProgress,
      ),
      timePicker: TimePicker(
        label: L10n.get.app.editSessionPageEndTime,
        controller: _endController,
        validator: _validateEndTime,
        enabled: !_isEditingInProgress,
      ),
      helper: _isEditingInProgress
          ? Text(
              L10n.get.app.editSessionPageInProgress,
              style: context.styleWarning,
            )
          : null,
    );
  }

  /// Returns the timestamp of [controller], which is only accurate to the
  /// minute. If its date is still that of [initial], the seconds of [initial]
  /// are kept, so saving a session without changing it doesn't alter its
  /// duration.
  int _timestamp(DateTimeInputController controller, TZDateTime initial) {
    final date = controller.date!;
    return combine(
      isSameDate(date, initial) ? initial : date,
      controller.time,
    )!.millisecondsSinceEpoch;
  }

  void _onPressedSaveButton() {
    _clearFormValidationText();

    if (_formKey.currentState != null && !_formKey.currentState!.validate()) {
      return;
    }

    SessionBuilder builder;
    if (_isEditing) {
      builder = SessionBuilder.fromSession(_editingSession!);
    } else {
      builder = SessionBuilder(_activity.id);
    }
    builder
      ..startTimestamp = _timestamp(_startController, _initialStart)
      ..endTimestamp = _isEditingInProgress
          ? null
          : _timestamp(_endController, _initialEnd)
      ..isBanked = _isBanked;
    var session = builder.build;

    var navigator = Navigator.of(context);

    DataManager.get.getOverlappingSession(session).then((
      Session? overlappingSession,
    ) {
      if (overlappingSession != null) {
        setState(() {
          String conflictingString =
              "${DateFormat(L10n.get.lib.dateFormatMonthDay).format(overlappingSession.startDateTime)}, "
              "${formatTimeOfDay(context, overlappingSession.startTimeOfDay)}";

          if (overlappingSession.inProgress) {
            conflictingString += " (${L10n.get.app.sessionListInProgress})";
          } else {
            conflictingString +=
                " - ${formatTimeOfDay(context, overlappingSession.endTimeOfDay!)}";
          }

          _formValidationValue = L10n.get.app.editSessionPageOverlap(
            conflictingString,
          );
        });
        return;
      }

      if (_isEditing) {
        DataManager.get.updateSession(session);
      } else {
        DataManager.get.addSession(session);
      }

      navigator.pop();
    });
  }

  void _clearFormValidationText() {
    setState(() {
      _formValidationValue = null;
    });
  }

  String? _validateStartDate(TZDateTime? dateTime) {
    // Start time is always valid if the session is in progress.
    if (_isEditingInProgress) {
      return null;
    }

    // Don't compare times because they are selected and validated separately.
    if (isInFutureWithDayAccuracy(
      _startController.date!,
      _endController.date!,
    )) {
      return L10n.get.app.editSessionPageInvalidStartDate;
    }

    return null;
  }

  String? _validateStartTime(TimeOfDay? time) {
    // Start time comes after end time.
    if (!_isEditingInProgress &&
        isSameDate(_startController.date!, _endController.date!) &&
        isLater(_startController.time!, _endController.time!)) {
      return L10n.get.app.editSessionPageInvalidStartTime;
    }

    // Start time is in the future.
    if (isInFutureWithMinuteAccuracy(
      _startController.value!,
      TimeManager.get.now(),
    )) {
      return L10n.get.app.editSessionPageFutureStartTime;
    }

    return null;
  }

  String? _validateEndTime(TimeOfDay? time) {
    // Don't validate end time for in progress sessions. The user can't
    // modify it anyway.
    if (_isEditingInProgress) {
      return null;
    }

    // Start and end times are equal.
    if (isSameDate(_startController.date!, _endController.date!) &&
        _startController.time == _endController.time) {
      return L10n.get.app.editSessionPageInvalidEndTime;
    }

    // End time is in the future.
    if (isInFutureWithMinuteAccuracy(
      _endController.value!,
      TimeManager.get.now(),
    )) {
      return L10n.get.app.editSessionPageFutureEndTime;
    }

    // The case of the end time coming before the start time is handled in
    // the start time validation.

    return null;
  }
}
