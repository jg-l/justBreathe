import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays the gong that marks the beginning and the end of a session
void playGong() {
  final player = AudioPlayer();
  // Free the player once the gong has rung out
  player.onPlayerComplete.first.then((_) => player.dispose());
  // AssetSource paths are relative to the `assets/` folder
  player.play(AssetSource('audio/gong.mp3'));
}

/// How the gong gets played.
/// Tests override this so that they never reach the audio plugin.
final gongProvider = Provider<void Function()>((ref) => playGong);
