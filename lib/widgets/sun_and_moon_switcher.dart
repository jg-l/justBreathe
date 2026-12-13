import 'package:material_ui/material_ui.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

class SunAndMoonSwitcher extends StatelessWidget {
  const SunAndMoonSwitcher({
    Key? key,
    required this.isDarkMode,
  }) : super(key: key);
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    return Icon(
      isDarkMode ? Ionicons.ios_moon : Ionicons.ios_sunny,
      color: Theme.of(context).colorScheme.secondary,
      size: 28.0,
    );
  }
}
