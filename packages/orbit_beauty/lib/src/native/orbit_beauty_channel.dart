import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Thin bindings to the native beauty pipeline.
///
/// Every call swallows platform errors and reports a miss instead. A camera
/// that publishes unfiltered is a far better failure than a call that cannot
/// start, and the caller can see what happened through
/// `OrbitBeautyProcessor.stats`.
abstract final class OrbitBeautyChannel {
  static const _channel = MethodChannel('orbit_beauty');

  /// Whether this device has a working GPU pipeline. False on unsupported
  /// ABIs, old GPUs, and web.
  static Future<bool> isSupported() async {
    if (kIsWeb) return false;
    try {
      return await _channel.invokeMethod<bool>('isSupported') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Inserts the filter into the capture path of [trackId].
  static Future<bool> attach(String trackId, Map<String, dynamic> settings) async {
    if (kIsWeb) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('attach', {
        'trackId': trackId,
        ...settings,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> detach(String trackId) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('detach', {'trackId': trackId});
    } catch (_) {}
  }

  /// Applies new strengths to an already attached track. Cheap enough to call
  /// from a slider drag; the native side just swaps uniforms.
  static Future<void> update(
    String trackId,
    Map<String, dynamic> settings,
  ) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('update', {
        'trackId': trackId,
        ...settings,
      });
    } catch (_) {}
  }

  static Future<void> setEnabled(String trackId, bool enabled) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('setEnabled', {
        'trackId': trackId,
        'enabled': enabled,
      });
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> stats(String trackId) async {
    if (kIsWeb) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('stats', {
        'trackId': trackId,
      });
      return raw;
    } catch (_) {
      return null;
    }
  }
}
