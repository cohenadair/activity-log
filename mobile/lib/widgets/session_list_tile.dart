import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/utils/dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/l10n_extension.dart';
import 'package:mobile/model/session.dart';
import 'package:mobile/widgets/list_item.dart';
import 'package:mobile/widgets/text.dart';

import '../database/data_manager.dart';

typedef OnTapSessionListTile = Function(Session);

class SessionListTile extends StatelessWidget {
  final Session _session;
  final bool _hasDivider;
  final OnTapSessionListTile? _onTap;

  const SessionListTile({
    required Session session,
    bool hasDivider = false,
    OnTapSessionListTile? onTap,
  }) : _session = session,
       _hasDivider = hasDivider,
       _onTap = onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        ListItem(
          contentPadding: insetsLeftDefault,
          onTap: () {
            _onTap?.call(_session);
          },
          title: DateDurationText(
            _session.startDateTime,
            _session.duration,
            suffix: _session.isBanked
                ? L10n.get.app.sessionListItemBankedAddition
                : "",
          ),
          subtitle: _getSubtitle(context),
          trailing: IconButton(
            color: Colors.red,
            icon: const Icon(Icons.delete),
            onPressed: () {
              showDeleteDialog(
                context: context,
                description: Text(L10n.get.app.sessionListDeleteMessage),
                onDelete: () {
                  DataManager.get.deleteSession(_session);
                },
              );
            },
          ),
        ),
        _hasDivider ? const Divider(height: 1) : const SizedBox(),
      ],
    );
  }

  Widget _getSubtitle(BuildContext context) {
    if (_session.inProgress) {
      return Text(L10n.get.app.sessionListInProgress);
    }

    return TimeRangeText(
      startTime: _session.startTimeOfDay,
      endTime: _session.endTimeOfDay,
    );
  }
}
