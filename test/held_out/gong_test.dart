// Held-out: the gong itself (lib/utils/sound.dart).
//
// Original (HEAD:lib/widgets/timer_countdown.dart):
//
//   AssetsAudioPlayer().open(Audio("assets/audio/gong.mp3"), autoStart: true)
//
// i.e. the bundled gong, started at once, played once at the default volume.
// The audio plugin is replaced by a recording fake below the `AudioPlayer`
// API, so the real `playGong` runs unmodified.
import 'dart:async';
import 'dart:io';

import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/utils/sound.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class FakeAudio extends AudioplayersPlatformInterface {
  final List<String> created = <String>[];
  final List<({String player, String url, bool? isLocal})> sources = [];
  final List<String> resumed = <String>[];
  final List<String> disposed = <String>[];
  final List<String> other = <String>[];
  final Map<String, StreamController<AudioEvent>> events = {};

  @override
  Future<void> create(String playerId) async => created.add(playerId);

  @override
  Stream<AudioEvent> getEventStream(String playerId) =>
      (events[playerId] ??= StreamController<AudioEvent>.broadcast()).stream;

  @override
  Future<void> setSourceUrl(
    String playerId,
    String url, {
    bool? isLocal,
    String? mimeType,
  }) async {
    sources.add((player: playerId, url: url, isLocal: isLocal));
    events[playerId]!.add(
      const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true),
    );
  }

  @override
  Future<void> resume(String playerId) async => resumed.add(playerId);

  @override
  Future<void> dispose(String playerId) async => disposed.add(playerId);

  @override
  Future<int?> getDuration(String playerId) async => null;

  @override
  Future<int?> getCurrentPosition(String playerId) async => null;

  void ringOut(String playerId) {
    events[playerId]!.add(const AudioEvent(eventType: AudioEventType.complete));
  }

  // stop, release, setVolume, setReleaseMode...
  @override
  dynamic noSuchMethod(Invocation invocation) {
    other.add('${invocation.memberName}'
        '${invocation.positionalArguments.skip(1).toList()}');
    return Future<void>.value();
  }
}

class FakeGlobalAudio implements GlobalAudioplayersPlatformInterface {
  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class FakePaths extends PathProviderPlatform {
  FakePaths(this.temp);
  final String temp;

  @override
  Future<String?> getTemporaryPath() async => temp;
}

Future<void> until(bool Function() condition, String what) async {
  final watch = Stopwatch()..start();
  while (!condition()) {
    if (watch.elapsed > const Duration(seconds: 10)) {
      fail('timed out waiting for $what');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  testWidgets('held-out gong: playGong starts the bundled '
      'assets/audio/gong.mp3, once, without looping or changing the volume',
      (tester) async {
    final audio = FakeAudio();
    AudioplayersPlatformInterface.instance = audio;
    GlobalAudioplayersPlatformInterface.instance = FakeGlobalAudio();
    final temp = Directory.systemTemp.createTempSync('held_out_gong');
    addTearDown(() => temp.deleteSync(recursive: true));
    PathProviderPlatform.instance = FakePaths(temp.path);

    await tester.runAsync(() async {
      playGong();
      await until(() => audio.resumed.isNotEmpty, 'the gong to start');

      // One player, given one local copy of the bundled gong, started once
      expect(audio.created, hasLength(1));
      expect(audio.sources, hasLength(1));
      expect(audio.sources.single.isLocal, isTrue);
      final played = File(audio.sources.single.url).readAsBytesSync();
      final bundled = await rootBundle.load('assets/audio/gong.mp3');
      expect(played, bundled.buffer.asUint8List());
      expect(audio.resumed, audio.created);

      // Nothing that would make it loop, or play quieter or louder
      expect(
        audio.other.where((call) =>
            call.contains('setReleaseMode') ||
            call.contains('setVolume') ||
            call.contains('setPlaybackRate')),
        isEmpty,
      );

      // A second gong (end of session) is independent of the first
      playGong();
      await until(() => audio.resumed.length == 2, 'the second gong');
      expect(audio.created.toSet(), hasLength(2));

      // Not in the original (it never released its players): the rewrite
      // frees a player once its gong has rung out, and only that player
      audio.ringOut(audio.created.first);
      await until(() => audio.disposed.isNotEmpty, 'the player to be freed');
      expect(audio.disposed, [audio.created.first]);

      audio.ringOut(audio.created.last);
      await until(() => audio.disposed.length == 2, 'the second player');
    });
  });
}
