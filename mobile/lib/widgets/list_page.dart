import 'package:adair_flutter_lib/utils/page.dart';
import 'package:adair_flutter_lib/widgets/min_divider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/my_page.dart' as p;

/// A generic page for listing a given type, T, with the ability to navigate
/// to an "edit" page.
class ListPage<T> extends StatefulWidget {
  final String title;

  /// A [Widget] to show when the list is empty.
  final Widget? empty;
  final bool showLeadingProButton;
  final Widget Function(T?) getEditPageCallback;
  final Widget Function(T, Function(T)) buildTileCallback;
  final List<T> items;

  const ListPage({
    required this.title,
    this.empty,
    this.showLeadingProButton = false,
    required this.getEditPageCallback,
    required this.buildTileCallback,
    required this.items,
  });

  @override
  ListPageState createState() => ListPageState<T>();
}

class ListPageState<T> extends State<ListPage<T>> {
  @override
  Widget build(BuildContext context) {
    return p.MyPage(
      appBarStyle: p.MyPageAppBarStyle(
        title: widget.title,
        showLeadingProButton: widget.showLeadingProButton,
        actions: <Widget>[
          IconButton(icon: const Icon(Icons.add), onPressed: _onPressAddButton),
        ],
      ),
      child: _buildList(),
    );
  }

  Widget _buildList() {
    if (widget.items.isEmpty && widget.empty != null) {
      return widget.empty!;
    }

    return ListView.separated(
      itemCount: widget.items.length,
      separatorBuilder: (BuildContext context, int i) => MinDivider(),
      itemBuilder: (BuildContext context, int i) =>
          widget.buildTileCallback(widget.items[i], _openEditPage),
    );
  }

  void _onPressAddButton() {
    _openEditPage(null);
  }

  void _openEditPage(T? t) {
    push(context, widget.getEditPageCallback(t), fullscreenDialog: t == null);
  }
}
