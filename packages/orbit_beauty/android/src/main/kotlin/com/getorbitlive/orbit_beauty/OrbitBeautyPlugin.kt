package com.getorbitlive.orbit_beauty

import android.os.Handler
import android.os.Looper
import android.util.Log
import com.cloudwebrtc.webrtc.video.LocalVideoTrack
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class OrbitBeautyPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {

  private lateinit var channel: MethodChannel
  private val processors = HashMap<String, OrbitBeautyProcessor>()
  private val main = Handler(Looper.getMainLooper())

  /** Why attach failed, per track, surfaced through `stats` so a caller sees
   *  the reason instead of an unexplained null. */
  private val attachErrors = HashMap<String, String>()

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(binding.binaryMessenger, "orbit_beauty")
    channel.setMethodCallHandler(this)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    synchronized(processors) {
      processors.keys.toList().forEach { detach(it) }
    }
    channel.setMethodCallHandler(null)
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "isSupported" -> result.success(isSupported())
      "attach" -> {
        val trackId = call.argument<String>("trackId")
        if (trackId == null) {
          result.success(false)
          return
        }
        attachWithRetry(trackId, params(call), budget(call), 1, result)
      }
      "detach" -> {
        call.argument<String>("trackId")?.let { detach(it) }
        result.success(null)
      }
      "update" -> {
        val trackId = call.argument<String>("trackId")
        val processor = trackId?.let { synchronized(processors) { processors[it] } }
        processor?.updateParams(params(call), budget(call))
        result.success(null)
      }
      "setEnabled" -> {
        val trackId = call.argument<String>("trackId")
        val processor = trackId?.let { synchronized(processors) { processors[it] } }
        processor?.enabled = call.argument<Boolean>("enabled") ?: true
        result.success(null)
      }
      "stats" -> {
        val trackId = call.argument<String>("trackId")
        val processor = trackId?.let { synchronized(processors) { processors[it] } }
        // Never null. A caller that gets nothing back cannot tell a filter
        // that is working from one that never attached.
        result.success(
          processor?.stats(attached = true)
            ?: mapOf(
              "attached" to false,
              "enabled" to false,
              "faceDetected" to false,
              "width" to 0,
              "height" to 0,
              "framesProcessed" to 0L,
              "framesPassedThrough" to 0L,
              "gpuMillis" to 0.0,
              "error" to (attachErrors[trackId] ?: "not attached"),
            ),
        )
      }
      else -> result.notImplemented()
    }
  }

  /**
   * Whether flutter_webrtc is present and exposes the per-track processing
   * hook. The GPU itself is not probed here: shader compilation needs a live
   * context, which only exists once frames are flowing, so a compile failure
   * shows up later as a pass-through rather than as an unsupported device.
   */
  private fun isSupported(): Boolean = try {
    Class.forName("com.cloudwebrtc.webrtc.video.LocalVideoTrack")
    Class.forName("com.cloudwebrtc.webrtc.FlutterWebRTCPlugin")
    true
  } catch (_: Throwable) {
    false
  }

  /**
   * A camera that has just been (re)opened registers with flutter_webrtc a
   * moment after Dart has the track, so the first attach of a restart can look
   * up an id that is not in the map yet. Retrying briefly costs nothing and
   * turns that race from a dead filter into a late one.
   */
  private fun attachWithRetry(
    trackId: String,
    p: OrbitBeautyParams,
    budget: Int,
    attempt: Int,
    result: MethodChannel.Result,
  ) {
    if (attach(trackId, p, budget)) {
      if (attempt > 1) Log.i(TAG, "attached on try $attempt")
      result.success(true)
      return
    }
    if (attempt >= MAX_ATTACH_TRIES) {
      Log.w(TAG, "attach failed after $attempt tries: ${attachErrors[trackId]}")
      result.success(false)
      return
    }
    main.postDelayed(
      { attachWithRetry(trackId, p, budget, attempt + 1, result) },
      ATTACH_RETRY_MS,
    )
  }

  private fun attach(trackId: String, p: OrbitBeautyParams, budget: Int): Boolean {
    val stale = ArrayList<OrbitBeautyProcessor>()
    synchronized(processors) {
      processors[trackId]?.let {
        it.updateParams(p, budget)
        it.enabled = true
        return true
      }
      // Camera restart uses a new track id — free leftovers so GL sets do not
      // stack across claim/reconnect cycles.
      if (processors.isNotEmpty()) {
        stale.addAll(processors.values)
        processors.clear()
      }
    }
    for (old in stale) {
      try {
        old.release()
      } catch (t: Throwable) {
        Log.w(TAG, "stale processor release failed", t)
      }
    }

    val track = resolveTrack(trackId) ?: return false

    val processor = OrbitBeautyProcessor().apply { updateParams(p, budget) }
    return try {
      track.addProcessor(processor)
      synchronized(processors) { processors[trackId] = processor }
      attachErrors.remove(trackId)
      true
    } catch (t: Throwable) {
      attachErrors[trackId] = "addProcessor threw: ${t.message}"
      Log.w(TAG, "attach failed", t)
      try {
        processor.release()
      } catch (_: Throwable) {
      }
      false
    }
  }

  private fun detach(trackId: String) {
    attachErrors.remove(trackId)
    val processor = synchronized(processors) { processors.remove(trackId) } ?: return
    try {
      resolveTrack(trackId)?.removeProcessor(processor)
    } catch (t: Throwable) {
      Log.w(TAG, "detach failed", t)
    }
    // After the adapter has let go, so the capture thread cannot be inside the
    // renderer while its GL objects are deleted.
    try {
      processor.release()
    } catch (t: Throwable) {
      Log.w(TAG, "processor release failed", t)
    }
  }

  /**
   * Finds flutter_webrtc's wrapper for a local video track.
   *
   * The documented route is [FlutterWebRTCPlugin.getLocalTrack], but the id
   * Dart holds does not always match the map key — a track restarted for a
   * camera switch, or created from a shared capture source, can leave the two
   * out of step. Rather than fail the filter over a bookkeeping mismatch,
   * a miss falls back to the only local video track when there is exactly one,
   * which is the case for every call that has a single camera published.
   */
  private fun resolveTrack(trackId: String): LocalVideoTrack? {
    val singleton = try {
      Class.forName("com.cloudwebrtc.webrtc.FlutterWebRTCPlugin")
        .getField("sharedSingleton")
        .get(null)
    } catch (t: Throwable) {
      attachErrors[trackId] = "flutter_webrtc plugin not reachable: ${t.message}"
      return null
    }
    if (singleton == null) {
      attachErrors[trackId] = "flutter_webrtc plugin not initialised yet"
      return null
    }

    try {
      val direct = singleton.javaClass
        .getMethod("getLocalTrack", String::class.java)
        .invoke(singleton, trackId)
      if (direct is LocalVideoTrack) {
        attachErrors.remove(trackId)
        return direct
      }
      if (direct != null) {
        attachErrors[trackId] = "track $trackId is ${direct.javaClass.simpleName}, not video"
        return null
      }
    } catch (t: Throwable) {
      attachErrors[trackId] = "getLocalTrack threw: ${t.message}"
      return null
    }

    val all = localVideoTracks(singleton, trackId)
    if (all.size == 1) {
      Log.w(TAG, "track $trackId not registered; using the only local video track")
      attachErrors.remove(trackId)
      return all.values.first()
    }

    if (all.isEmpty()) {
      // Keep whatever localVideoTracks diagnosed; it knows whether the map was
      // unreadable or genuinely empty, and those call for different fixes.
      attachErrors.putIfAbsent(
        trackId,
        "no local video track for $trackId (none registered — camera stopped?)",
      )
    } else {
      attachErrors[trackId] = "no local video track for $trackId (have ${all.keys})"
    }
    return null
  }

  /**
   * Every registered local video track, by id.
   *
   * Reads flutter_webrtc's private map because the plugin exposes lookup by id
   * but no enumeration. Only ever used to recover from a failed lookup and to
   * put the real ids in the log, so a future rename costs a diagnostic rather
   * than the feature.
   */
  private fun localVideoTracks(
    singleton: Any,
    trackId: String,
  ): Map<String, LocalVideoTrack> = try {
    val handlerField = singleton.javaClass.getDeclaredField("methodCallHandler")
    handlerField.isAccessible = true
    val handler = handlerField.get(singleton)

    if (handler == null) {
      // flutter_webrtc assigns `sharedSingleton` in its constructor and notes
      // that it can be built more than once, so the static can point at an
      // instance that was never attached to the running engine — or was
      // detached from it. Its registry is empty and always will be.
      attachErrors[trackId] =
        "flutter_webrtc singleton has no handler (stale plugin instance)"
      emptyMap()
    } else {
      val tracksField = handler.javaClass.getDeclaredField("localTracks")
      tracksField.isAccessible = true

      @Suppress("UNCHECKED_CAST")
      val map = tracksField.get(handler) as Map<String, Any>
      synchronized(map) {
        map.entries
          .filter { it.value is LocalVideoTrack }
          .associate { it.key to it.value as LocalVideoTrack }
      }
    }
  } catch (t: Throwable) {
    attachErrors[trackId] = "cannot read flutter_webrtc tracks: ${t.message}"
    Log.w(TAG, "cannot enumerate local tracks", t)
    emptyMap()
  }

  private fun params(call: MethodCall): OrbitBeautyParams {
    fun f(key: String) = call.argument<Double>(key)?.toFloat() ?: 0f
    // A colour is the one place where a missing value is not the same as a
    // zero: zero would be black lipstick. A caller that sends no shade — an
    // older Dart side, or a hand-rolled channel call — gets the default.
    fun shade(key: String, fallback: Float) = call.argument<Double>(key)?.toFloat() ?: fallback
    return OrbitBeautyParams(
      smooth = f("smooth"),
      whiten = f("whiten"),
      rosy = f("rosy"),
      sharpen = f("sharpen"),
      temperature = f("temperature"),
      glow = f("glow"),
      contrast = f("contrast"),
      vibrance = f("vibrance"),
      lowLight = f("lowLight"),
      thinFace = f("thinFace"),
      lipTint = f("lipTint"),
      lipGloss = f("lipGloss"),
      eyeDefine = f("eyeDefine"),
      eyeBrighten = f("eyeBrighten"),
      contour = f("contour"),
      highlight = f("highlight"),
      blemish = shade("blemish", 0.26f),
      darkFactor = shade("darkFactor", 0.70f),
      blurRadius = shade("blurRadius", 1.5f),
      lipShadeR = shade("lipShadeR", 0.88f),
      lipShadeG = shade("lipShadeG", 0.38f),
      lipShadeB = shade("lipShadeB", 0.45f),
      blushShadeR = shade("blushShadeR", 1.0f),
      blushShadeG = shade("blushShadeG", 0.62f),
      blushShadeB = shade("blushShadeB", 0.68f),
    )
  }

  private fun budget(call: MethodCall) = call.argument<Int>("frameBudgetMillis") ?: 12

  private companion object {
    const val TAG = "OrbitBeauty"
    const val MAX_ATTACH_TRIES = 6
    const val ATTACH_RETRY_MS = 120L
  }
}
