import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' show MediaStreamTrack;
import 'package:livekit_client/livekit_client.dart';

import 'native/orbit_beauty_channel.dart';
import 'orbit_beauty_profile.dart';

/// Beauty filter for a local camera track.
///
/// Hand one to `CameraCaptureOptions(processor: ...)` and LiveKit drives its
/// lifecycle. Frames are filtered on the GPU inside flutter_webrtc's capture
/// path, before encoding, so the local preview and every remote viewer see the
/// same picture.
///
/// [processedTrack] stays null: the native side rewrites frames in place on
/// the existing track rather than producing a second one, which keeps the
/// sender, the renderer and the publication all pointing at one track.
class OrbitBeautyProcessor implements TrackProcessor<VideoProcessorOptions> {
  OrbitBeautyProcessor({
    OrbitBeautySettings? settings,
    bool enabled = true,
  })  : _settings = settings ?? OrbitBeautySettings.of(OrbitBeautyProfile.natural),
        _enabled = enabled;

  OrbitBeautySettings _settings;
  bool _enabled;
  String? _trackId;
  bool _attached = false;

  /// Held past [destroy] so a look chosen after a camera restart can find its
  /// way back onto the track. LiveKit tears the processor down when it stops
  /// capture for a mute and does not always build it again on unmute, and the
  /// track's id changes when it does — without the track itself there is
  /// nothing left to re-resolve against.
  MediaStreamTrack? _track;

  @override
  String get name => 'orbit_beauty';

  @override
  MediaStreamTrack? get processedTrack => null;

  OrbitBeautySettings get settings => _settings;

  bool get isEnabled => _enabled;

  /// False when the GPU pipeline never came up. Frames still flow, unfiltered.
  bool get isAttached => _attached;

  @override
  Future<void> init(VideoProcessorOptions options) async {
    if (kIsWeb) return;
    _track = options.track;
    final id = options.track.id;
    if (id == null) return;
    _trackId = id;
    if (!_enabled || !_settings.isActive) return;
    _attached = await OrbitBeautyChannel.attach(id, _settings.toMap());
  }

  @override
  Future<void> restart(VideoProcessorOptions options) async {
    await destroy();
    await init(options);
  }

  @override
  Future<void> destroy() async {
    final id = _trackId;
    _trackId = null;
    if (!_attached || id == null) {
      _attached = false;
      return;
    }
    _attached = false;
    await OrbitBeautyChannel.detach(id);
  }

  /// The id the native side knows the camera by *now*.
  ///
  /// A camera restarted for a mute, a resolution change or a lens switch comes
  /// back under a new id while this object lives on. Reading it from the track
  /// each time, rather than trusting what [init] captured, is what keeps a
  /// retune pointed at the track that is actually capturing.
  ///
  /// Re-attaches when the id has moved, so the caller does not have to know a
  /// restart happened.
  Future<String?> _liveId() async {
    final live = _track?.id ?? _trackId;
    if (live == null) return null;
    if (live == _trackId && _attached) return live;

    if (_attached && _trackId != null && _trackId != live) {
      _attached = false;
      await OrbitBeautyChannel.detach(_trackId!);
    }
    _trackId = live;
    return live;
  }

  @override
  Future<void> onPublish(Room room) async {}

  @override
  Future<void> onUnpublish() async {}

  /// Live switch. Detaching entirely rather than drawing a no-op pass, so a
  /// disabled filter costs nothing on the GPU or the battery.
  Future<void> setEnabled(bool enabled) async {
    if (_enabled == enabled) return;
    _enabled = enabled;
    final id = await _liveId();
    if (id == null) return;

    if (!enabled) {
      if (_attached) {
        _attached = false;
        await OrbitBeautyChannel.detach(id);
      }
      return;
    }
    if (_settings.isActive) {
      _attached = await OrbitBeautyChannel.attach(id, _settings.toMap());
    }
  }

  /// Swaps the look. Safe to call per frame of a slider drag.
  Future<void> setSettings(OrbitBeautySettings settings) async {
    _settings = settings;
    final id = await _liveId();
    if (id == null || !_enabled) return;

    // A move to or from `off` changes whether the pass runs at all, so it is
    // an attach/detach rather than a uniform update.
    if (!settings.isActive) {
      if (_attached) {
        _attached = false;
        await OrbitBeautyChannel.detach(id);
      }
      return;
    }
    if (!_attached) {
      _attached = await OrbitBeautyChannel.attach(id, settings.toMap());
      return;
    }
    await OrbitBeautyChannel.update(id, settings.toMap());
  }

  Future<void> setProfile(OrbitBeautyProfile profile) =>
      setSettings(OrbitBeautySettings.of(profile));

  /// Measured on the render thread. Read this before shipping a tuning change.
  ///
  /// Null only before [init] has run. Once there is a track this always
  /// answers, reporting `attached: false` and an [OrbitBeautyStats.error] when
  /// the pipeline never came up, so a filter that silently does nothing is
  /// distinguishable from one that is working.
  Future<OrbitBeautyStats?> stats() async {
    final id = _track?.id ?? _trackId;
    if (id == null) return null;
    final raw = await OrbitBeautyChannel.stats(id);
    if (raw == null) {
      return const OrbitBeautyStats(
        attached: false,
        enabled: false,
        faceDetected: false,
        width: 0,
        height: 0,
        framesProcessed: 0,
        framesPassedThrough: 0,
        gpuMillis: 0,
        error: 'platform returned no stats',
      );
    }
    return OrbitBeautyStats.fromMap(raw);
  }
}

/// What the GPU pass actually did.
@immutable
class OrbitBeautyStats {
  const OrbitBeautyStats({
    required this.attached,
    required this.enabled,
    required this.faceDetected,
    required this.width,
    required this.height,
    required this.framesProcessed,
    required this.framesPassedThrough,
    required this.gpuMillis,
    this.error,
  });

  factory OrbitBeautyStats.fromMap(Map<String, dynamic> m) {
    double d(String k) => (m[k] as num?)?.toDouble() ?? 0;
    int i(String k) => (m[k] as num?)?.toInt() ?? 0;
    return OrbitBeautyStats(
      attached: m['attached'] == true,
      enabled: m['enabled'] == true,
      faceDetected: m['faceDetected'] == true,
      width: i('width'),
      height: i('height'),
      framesProcessed: i('framesProcessed'),
      framesPassedThrough: i('framesPassedThrough'),
      gpuMillis: d('gpuMillis'),
      error: m['error'] as String?,
    );
  }

  final bool attached;
  final bool enabled;

  /// Whether the last frame had a face. Without one the filter falls back to
  /// the skin-tone mask alone, which is weaker but never wrong.
  final bool faceDetected;

  final int width;
  final int height;
  final int framesProcessed;

  /// Frames forwarded untouched because the pass would have blown the budget.
  /// A number that climbs during a call means the device is throttling.
  final int framesPassedThrough;

  /// Rolling average of the GPU pass, in milliseconds.
  final double gpuMillis;

  /// Why the filter is not running, when [attached] is false. Null otherwise.
  final String? error;

  /// True when the filter is attached but no frame has reached it. Usually a
  /// camera that was rebuilt after the filter was installed; recreating the
  /// track fixes it.
  bool get isStalled => attached && framesProcessed == 0;

  @override
  String toString() => 'OrbitBeautyStats(attached: $attached, '
      'enabled: $enabled, face: $faceDetected, ${width}x$height, '
      'frames: $framesProcessed, dropped: $framesPassedThrough, '
      'gpu: ${gpuMillis.toStringAsFixed(2)}ms'
      '${error == null ? '' : ', error: $error'})';
}
