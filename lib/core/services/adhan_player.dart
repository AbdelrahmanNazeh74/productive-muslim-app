import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Plays an adhan inside the app, so a voice can be heard before it is chosen.
class AdhanPlayer {
  static const _channel = MethodChannel('productive_muslim/adhan_player');

  /// The recordings ship with the Android app. iPhone limits a notification's
  /// sound to 30 seconds, so a full adhan can't play there.
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// The recording that is playing, or null.
  final ValueNotifier<String?> playing = ValueNotifier(null);

  AdhanPlayer() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'stopped') playing.value = null;
    });
  }

  Future<void> toggle(String sound) async {
    if (playing.value == sound) return stop();
    playing.value = sound;
    try {
      await _channel.invokeMethod<void>('play', sound);
    } on PlatformException {
      playing.value = null;
    }
  }

  Future<void> stop() async {
    playing.value = null;
    await _channel.invokeMethod<void>('stop');
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    if (playing.value != null) _channel.invokeMethod<void>('stop');
    playing.dispose();
  }
}
