import 'package:e1547/logs/logs.dart';
import 'package:flutter/services.dart';

final Logger _logger = Logger('Shared');

/// Platform bridge for fullscreen video gesture controls (issue #47):
/// reads and adjusts window brightness and media volume without requiring
/// extra native plugins.
class PlayerPlatform {
  static const MethodChannel _channel = MethodChannel('e1547/player');

  /// Reads the current screen brightness in [0.0, 1.0], falling back to 0.5
  /// when the platform channel is unavailable (e.g. desktop or unit tests).
  static Future<double> getBrightness() async {
    try {
      final double? value = await _channel.invokeMethod<double>(
        'getBrightness',
      );
      return (value ?? 0.5).clamp(0.0, 1.0);
    } on MissingPluginException {
      return 0.5;
    } on PlatformException catch (e) {
      _logger.debug('Brightness could not be read', {'error': '$e'});
      return 0.5;
    }
  }

  /// Sets the window screen brightness in [0.0, 1.0]. Passing a negative
  /// value restores the system default brightness.
  static Future<void> setBrightness(double value) async {
    try {
      await _channel.invokeMethod<bool>('setBrightness', {
        'value': value < 0 ? -1.0 : value.clamp(0.0, 1.0),
      });
    } on MissingPluginException {
      // No-op on platforms without a brightness channel.
    } on PlatformException catch (e) {
      // Ignore transient platform errors during gesture sweeps.
      _logger.debug('Brightness could not be set', {'error': '$e'});
    }
  }

  /// Reads the current media stream volume in [0.0, 1.0], or null if
  /// the platform channel is unavailable so callers can fall back to the
  /// player's own volume state.
  static Future<double?> getVolume() async {
    try {
      final double? value = await _channel.invokeMethod<double>('getVolume');
      return value?.clamp(0.0, 1.0);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      _logger.debug('Volume could not be read', {'error': '$e'});
      return null;
    }
  }

  /// Sets the media stream volume in [0.0, 1.0]. Returns true if handled
  /// by the platform channel.
  static Future<bool> setVolume(double value) async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>('setVolume', {
        'value': value.clamp(0.0, 1.0),
      });
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      _logger.debug('Volume could not be set', {'error': '$e'});
      return false;
    }
  }
}
