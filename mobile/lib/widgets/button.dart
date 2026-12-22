import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/l10n_extension.dart';

/// A [TextButton] wrapper meant to be used as an action in an [AppBar].
class ActionButton extends StatelessWidget {
  final String? text;
  final VoidCallback? onPressed;

  final String Function()? _localizedText;

  const ActionButton({required this.text, required this.onPressed})
    : _localizedText = null;

  const ActionButton.done({required this.onPressed})
    : _localizedText = _done,
      text = null;

  const ActionButton.save({required this.onPressed})
    : _localizedText = _save,
      text = null;

  static String _done() => L10n.get.app.done;

  static String _save() => L10n.get.app.save;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      child: Text((text ?? _localizedText!()).toUpperCase()),
    );
  }
}
