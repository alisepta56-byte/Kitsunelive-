import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import 'native/orbit_beauty_channel.dart';
import 'orbit_beauty_processor.dart';
import 'orbit_beauty_profile.dart';

/// Entry point for the beauty filters.
///
/// ```dart
/// final options = await OrbitBeauty.cameraOptions(
///   OrbitBeautySettings.of(OrbitBeautyProfile.softGlow),
/// );
/// final track = await LocalVideoTrack.createCameraTrack(options);
/// ```
///
/// The filter is off until asked for. Video filtering costs GPU time and
/// battery on every frame, so unlike the audio denoise it is not something to
/// switch on behind an app's back.
abstract final class OrbitBeauty {
  static bool? _supported;

  /// Whether this device can run the pipeline. Cached after the first call.
  ///
  /// Worth checking before showing a beauty toggle in a UI — on an
  /// unsupported device the toggle would do nothing.
  static Future<bool> isSupported() async {
    if (kIsWeb) return false;
    return _supported ??= await OrbitBeautyChannel.isSupported();
  }

  /// Warms the GPU pipeline so the first filtered frame is not the one that
  /// compiles the shaders. Optional; attaching works without it.
  static Future<void> prewarm() => isSupported();

  /// Camera options with the filter already wired in.
  ///
  /// Returns plain options on an unsupported device, so the same call site
  /// works everywhere.
  static Future<CameraCaptureOptions> cameraOptions(
    OrbitBeautySettings settings, {
    CameraCaptureOptions base = const CameraCaptureOptions(),
    OrbitBeautyProcessor? processor,
  }) async {
    if (!settings.isActive || !await isSupported()) return base;
    return CameraCaptureOptions(
      cameraPosition: base.cameraPosition,
      focusMode: base.focusMode,
      exposureMode: base.exposureMode,
      deviceId: base.deviceId,
      maxFrameRate: base.maxFrameRate,
      params: base.params,
      stopCameraCaptureOnMute: base.stopCameraCaptureOnMute,
      processor: processor ?? OrbitBeautyProcessor(settings: settings),
    );
  }

  /// The processor already attached to [track], if there is one. Use it to
  /// retune or toggle mid-call.
  static OrbitBeautyProcessor? of(LocalVideoTrack track) {
    final p = track.processor;
    return p is OrbitBeautyProcessor ? p : null;
  }
}
