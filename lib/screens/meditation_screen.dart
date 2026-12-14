import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_breathe/model/breathe_mode.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/widgets/dark_mode_switcher.dart';
import 'package:just_breathe/widgets/timer_countdown.dart';

class MeditationScreen extends ConsumerWidget {
  const MeditationScreen({this.mode = BreatheMode.free, Key? key})
      : super(key: key);

  /// The kind of session to run
  final BreatheMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read without listening: a running session is not rebuilt when the
    // settings change
    final _appState = ref.read(appStateProvider);
    return Scaffold(
      appBar: AppBar(
        leading: SizedBox.shrink(),
        actions: [
          DarkModeSwitcher(),
        ],
      ),
      body: Center(
        child: TimerCountdown(
          _appState.duration,
          zenMode: _appState.isZenMode,
          playSounds: _appState.playSounds,
          boxSideLength:
              mode == BreatheMode.box ? _appState.sideLength : null,
        ),
      ),
    );
  }
}
