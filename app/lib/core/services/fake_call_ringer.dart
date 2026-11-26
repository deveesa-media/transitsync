import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class FakeCallRinger {
  Future<void> startLoop();
  Future<void> stop();
  Future<void> vibrate();
  Future<void> dispose();
}

class AudioPlayersFakeCallRinger implements FakeCallRinger {
  final AudioPlayer _player = AudioPlayer();
  Future<void>? _startOperation;
  bool _startRequested = false;

  @override
  Future<void> startLoop() {
    _startRequested = true;
    return _startOperation = _startPlayback();
  }

  Future<void> _startPlayback() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    if (!_startRequested) return;
    await _player.play(AssetSource('audio/fake_call_ringtone.wav'));
  }

  @override
  Future<void> stop() async {
    _startRequested = false;
    final pendingStart = _startOperation;
    if (pendingStart != null) {
      try {
        await pendingStart;
      } on Exception catch (error, stack) {
        logFakeCallRingerFailure('ringtone start', error, stack);
      }
    }
    await _player.stop();
    _startOperation = null;
  }

  @override
  Future<void> vibrate() => HapticFeedback.vibrate();

  @override
  Future<void> dispose() async {
    await stop();
    await _player.dispose();
  }
}

final fakeCallRingerProvider = Provider<FakeCallRinger>((ref) {
  final ringer = AudioPlayersFakeCallRinger();
  ref.onDispose(() => unawaited(_disposeRingerSafely(ringer)));
  return ringer;
});

Future<void> _disposeRingerSafely(FakeCallRinger ringer) async {
  try {
    await ringer.dispose();
  } on Exception catch (error, stack) {
    logFakeCallRingerFailure('disposal', error, stack);
  }
}

void logFakeCallRingerFailure(String action, Object error, StackTrace stack) {
  debugPrint('Fake call $action failed: $error');
  debugPrintStack(stackTrace: stack);
}
