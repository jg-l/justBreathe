import 'package:material_ui/material_ui.dart';
import 'package:styled_widget/styled_widget.dart';

class SettingsCard extends StatefulWidget {
  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final Widget trailing;
  // When enabled, the top border is rounded
  final bool start;
  // When enabled, the bottom border is rounded
  final bool end;
  final bool isFlat;
  SettingsCard(
      {required this.leading,
      required this.title,
      this.subtitle,
      required this.trailing,
      this.start = false,
      this.end = false,
      Key? key,
      this.isFlat = true})
      : super(key: key);

  @override
  _SettingsCard createState() => _SettingsCard();
}

class _SettingsCard extends State<SettingsCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 24.0, horizontal: 32.0),
      decoration: BoxDecoration(
        color: Theme.of(context).canvasColor,
        borderRadius: !widget.isFlat
            ? BorderRadius.vertical(
                top: Radius.circular(widget.start ? 20.0 : 0.0),
                bottom: Radius.circular(widget.end ? 20.0 : 0.0),
              )
            : BorderRadius.zero,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          this.widget.leading,
          SizedBox(
            width: 21.0,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              this.widget.title,
              this.widget.subtitle ?? Container(),
            ],
          ).expanded(),
          SizedBox(
            width: 12,
          ),
          widget.trailing,
        ],
      ),
    );
  }
}
