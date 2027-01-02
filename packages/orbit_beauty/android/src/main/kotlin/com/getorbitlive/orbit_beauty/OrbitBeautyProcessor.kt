package com.getorbitlive.orbit_beauty

import android.graphics.Matrix
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import com.cloudwebrtc.webrtc.video.LocalVideoTrack
import org.webrtc.TextureBufferImpl
import org.webrtc.VideoFrame
import org.webrtc.YuvConverter

/**
 * Filters camera frames on their way to the encoder.
 *
 * [onFrame] is called on the capture thread, the same thread that owns the
 * EGL context the incoming texture belongs to, so the GPU work happens on the
 * context that is already current. Nothing here touches the Flutter thread.
 */
internal class OrbitBeautyProcessor : LocalVideoTrack.ExternalVideoFrameProcessing {

  @Volatile
  var enabled: Boolean = true

  @Volatile
  private var look: OrbitBeautyParams = OrbitBeautyParams(0f, 0f, 0f, 0f, 0f)

  @Volatile
  private var budgetMillis: Int = 12

  private var gl: OrbitBeautyGl? = null
  private var glFailed = false

  @Volatile private var glError: String? = null
  private var yuvConverter: YuvConverter? = null
  private var handler: Handler? = null
  private var faceTracker: OrbitBeautyFaceTracker? = null

  @Volatile private var framesProcessed = 0L
  @Volatile private var framesPassedThrough = 0L
  @Volatile private var lastWidth = 0
  @Volatile private var lastHeight = 0
  @Volatile private var gpuMillis = 0.0
  @Volatile private var lastFaceValid = false

  private var consecutiveOverruns = 0
  private var throttled = false

  @Volatile
  private var released = false

  fun updateParams(p: OrbitBeautyParams, budget: Int) {
    // Only the look. Every face field is overwritten from the tracker on the
    // way to the GPU, so there is nothing here to preserve.
    look = p
    budgetMillis = budget
    consecutiveOverruns = 0
    throttled = false
  }

  override fun onFrame(frame: VideoFrame): VideoFrame {
    if (released || !enabled || throttled || glFailed) {
      if (!released && enabled && (throttled || glFailed)) framesPassedThrough++
      return frame
    }

    val buffer = frame.buffer
    if (buffer !is VideoFrame.TextureBuffer) {
      framesPassedThrough++
      return frame
    }

    val width = buffer.width
    val height = buffer.height

    val renderer = gl ?: OrbitBeautyGl().also { created ->
      if (!created.initialize()) {
        glFailed = true
        glError = created.error
        created.release()
        return frame
      }
      gl = created
      yuvConverter = YuvConverter()
      handler = Handler(Looper.myLooper() ?: Looper.getMainLooper())
      // Face tracker is created lazily on first makeup/slim look — grades
      // must not pay for ML Kit init.
    }
    if (glFailed) return frame

    // Only landmark makeup / slimming need a face. Rosy blush alone used to
    // trip this too — softGlow/pinkBlush then ran ML Kit + toI420 every
    // ~80ms and froze mid-range Androids (BLASTBufferQueue / Lost connection).
    // Without a face, rosy falls back to the skin-wide mask (fine for grades).
    val current = look
    val needsFace = current.thinFace > 0f ||
      current.lipTint > 0f ||
      current.lipGloss > 0f ||
      current.eyeDefine > 0f ||
      current.eyeBrighten > 0f ||
      current.contour > 0f ||
      current.highlight > 0f
    val face = if (needsFace) {
      val tracker = faceTracker ?: OrbitBeautyFaceTracker().also { faceTracker = it }
      tracker.submit(buffer, frame.rotation)
      tracker.currentPose()
    } else {
      val tracker = faceTracker
      if (tracker != null && tracker.currentPose().valid) tracker.invalidate()
      OrbitBeautyFacePose()
    }
    lastFaceValid = face.valid
    val params = current.withFace(face)

    val isOes = buffer.type == VideoFrame.TextureBuffer.Type.OES
    val matrix = FloatArray(16)
    matrixToGl(buffer.transformMatrix, matrix)

    val gpuStarted = SystemClock.elapsedRealtimeNanos()
    val outTexture = renderer.render(
      inputTexture = buffer.textureId,
      isOes = isOes,
      texMatrix = matrix,
      width = width,
      height = height,
      params = params,
    )
    if (outTexture == 0) {
      framesPassedThrough++
      return frame
    }

    val out = TextureBufferImpl(
      width,
      height,
      VideoFrame.TextureBuffer.Type.RGB,
      outTexture,
      Matrix(),
      handler,
      yuvConverter,
      // Texture is owned by OrbitBeautyGl's round-robin pool — deleting it
      // here forced a new FBO+tex every frame (Mali egl spam / jank).
      Runnable { },
    )

    val elapsed = (SystemClock.elapsedRealtimeNanos() - gpuStarted) / 1_000_000.0
    gpuMillis = if (gpuMillis == 0.0) elapsed else gpuMillis * 0.9 + elapsed * 0.1
    framesProcessed++
    lastWidth = width
    lastHeight = height

    if (elapsed > budgetMillis) {
      if (++consecutiveOverruns >= OVERRUN_LIMIT) throttled = true
    } else {
      consecutiveOverruns = 0
    }

    // Do NOT release [frame] here. flutter_webrtc's LocalVideoTrack is invoked
    // from WebRTC VideoProcessor's default onFrameCaptured(frame, params), which
    // always releases the adapted input after onFrameCaptured(VideoFrame)
    // returns. Releasing here double-frees TextureBufferImpl and crashes the
    // capture thread: "release() called on an object with refcount < 1".
    // Ownership of the input stays with that caller; we only hand a new frame
    // to the sink via the return value.
    return VideoFrame(out, frame.rotation, frame.timestampNs)
  }

  /**
   * Drop GPU + face-tracker ownership. Safe to call more than once.
   *
   * The GL objects live on the camera capture thread. When that thread is
   * already dead (common on seat-claim reconnect / camera restart),
   * [Handler.post] fails or throws — if we ignore that, framebuffers /
   * programs leak and MediaTek devices OOM after a few cycles.
   */
  fun release() {
    if (released) return
    released = true

    val tracker = faceTracker
    faceTracker = null
    try {
      tracker?.close()
    } catch (_: Throwable) {
    }

    val h = handler
    if (h != null && Looper.myLooper() != h.looper) {
      val posted = try {
        h.post { releaseGl() }
      } catch (_: IllegalStateException) {
        false
      }
      if (!posted) {
        // Capture looper is gone; its EGL context dies with it. Clear refs
        // so we do not keep orphan Kotlin wrappers across the next camera.
        dropGlRefs()
      }
    } else {
      releaseGl()
    }
  }

  private fun releaseGl() {
    try {
      gl?.release()
    } catch (_: Throwable) {
    }
    try {
      yuvConverter?.release()
    } catch (_: Throwable) {
    }
    dropGlRefs()
  }

  private fun dropGlRefs() {
    gl = null
    yuvConverter = null
    handler = null
  }

  fun stats(attached: Boolean): Map<String, Any?> = mapOf(
    "attached" to attached,
    "error" to glError,
    "enabled" to (enabled && !throttled && !glFailed),
    "faceDetected" to lastFaceValid,
    "width" to lastWidth,
    "height" to lastHeight,
    "framesProcessed" to framesProcessed,
    "framesPassedThrough" to framesPassedThrough,
    "gpuMillis" to gpuMillis,
  )

  private fun matrixToGl(src: Matrix, dst: FloatArray) {
    val v = FloatArray(9)
    src.getValues(v)
    dst[0] = v[0]; dst[1] = v[3]; dst[2] = 0f; dst[3] = 0f
    dst[4] = v[1]; dst[5] = v[4]; dst[6] = 0f; dst[7] = 0f
    dst[8] = 0f;   dst[9] = 0f;   dst[10] = 1f; dst[11] = 0f
    dst[12] = v[2]; dst[13] = v[5]; dst[14] = 0f; dst[15] = 1f
  }

  private companion object {
    const val OVERRUN_LIMIT = 30
  }
}

private fun OrbitBeautyParams.withFace(face: OrbitBeautyFacePose): OrbitBeautyParams = copy(
  faceValid = face.valid,
  cheekLeftX = face.cheekLeftX,
  cheekLeftY = face.cheekLeftY,
  cheekRightX = face.cheekRightX,
  cheekRightY = face.cheekRightY,
  cheekRadius = face.cheekRadius,
  jawLeftX = face.jawLeftX,
  jawLeftY = face.jawLeftY,
  jawRightX = face.jawRightX,
  jawRightY = face.jawRightY,
  jawRadius = face.jawRadius,
  faceCenterX = face.faceCenterX,
  eyeLeftX = face.eyeLeftX,
  eyeLeftY = face.eyeLeftY,
  eyeRightX = face.eyeRightX,
  eyeRightY = face.eyeRightY,
  eyeRadius = face.eyeRadius,
  lipCenterX = face.lipCenterX,
  lipCenterY = face.lipCenterY,
  lipRadiusWide = face.lipRadiusWide,
  lipRadiusTall = face.lipRadiusTall,
)
