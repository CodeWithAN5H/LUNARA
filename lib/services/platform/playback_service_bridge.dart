import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridge to the native Android foreground playback service that keeps audio
/// alive with the screen off or the app in the background.
class PlaybackServiceBridge {
  static const MethodChannel _channel = MethodChannel('lunara/playback_service');
  bool _running = false;

  Future<void> start({required String title, required String subtitle}) async {
    try {
      await _channel.invokeMethod('start', {'title': title, 'subtitle': subtitle});
      _running = true;
    } catch (e) {
      debugPrint('PlaybackService start failed: $e');
    }
  }

  Future<void> update({required String title, required String subtitle}) async {
    if (!_running) return;
    await start(title: title, subtitle: subtitle);
  }

  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    try {
      await _channel.invokeMethod('stop');
    } catch (e) {
      debugPrint('PlaybackService stop failed: $e');
    }
  }

  Future<void> openTtsSettings() async {
    try {
      await _channel.invokeMethod('openTtsSettings');
    } catch (e) {
      debugPrint('openTtsSettings failed: $e');
    }
  }
}
