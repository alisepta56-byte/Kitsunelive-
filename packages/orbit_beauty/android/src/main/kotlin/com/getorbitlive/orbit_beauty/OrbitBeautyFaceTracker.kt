package com.getorbitlive.orbit_beauty

import android.graphics.Matrix
import android.graphics.Rect
import android.opengl.GLES20
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.Face
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetector
import com.google.mlkit.vision.face.FaceDetectorOptions
import com.google.mlkit.vision.face.FaceLandmark
import org.webrtc.VideoFrame
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicReference
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

/**
 * Where the face is, in texture UV space (origin top-left).
 *
 * Cheeks carry the blush and, with the eyes, the contour and highlight; the
 * jaw points and [faceCenterX] carry the slimming warp; the eyes and the mouth
 * carry the rest of the makeup. Jaw sides are image left and image right
 * rather than the subject's, because the warp needs to know which way is
 * outward on screen and a front camera mirrors the frame.
 *
 * Radii are fractions of the frame's *width* on both axes, which is how the
 * shader measures too, so one number means the same size in either direction.
 */
internal data class OrbitBeautyFacePose(
  val valid: Boolean = false,
  val cheekLeftX: Float = 0.35f,
  val cheekLeftY: Float = 0.55f,
  val cheekRightX: Float = 0.65f,
  val cheekRightY: Float = 0.55f,
  val cheekRadius: Float = 0.18f,
  val jawLeftX: Float = 0.32f,
  val jawLeftY: Float = 0.68f,
  val jawRightX: Float = 0.68f,
  val jawRightY: Float = 0.68f,
  val jawRadius: Float = 0.20f,
  val faceCenterX: Float = 0.5f,
  val eyeLeftX: Float = 0.42f,
  val eyeLeftY: Float = 0.42f,
  val eyeRightX: Float = 0.58f,
  val eyeRightY: Float = 0.42f,
  val eyeRadius: Float = 0.05f,
  val lipCenterX: Float = 0.5f,
  val lipCenterY: Float = 0.62f,
  val lipRadiusWide: Float = 0.09f,
  val lipRadiusTall: Float = 0.04f,
) {
  /** Component-wise blend, for smoothing one detection into the last. */
  fun blend(target: OrbitBeautyFacePose, t: Float): OrbitBeautyFacePose {
    fun f(a: Float, b: Float) = a + (b - a) * t
    return OrbitBeautyFacePose(
      valid = true,
      cheekLeftX = f(cheekLeftX, target.cheekLeftX),
      cheekLeftY = f(cheekLeftY, target.cheekLeftY),
      cheekRightX = f(cheekRightX, target.cheekRightX),
      cheekRightY = f(cheekRightY, target.cheekRightY),
      cheekRadius = f(cheekRadius, target.cheekRadius),
      jawLeftX = f(jawLeftX, target.jawLeftX),
      jawLeftY = f(jawLeftY, target.jawLeftY),
      jawRightX = f(jawRightX, target.jawRightX),
      jawRightY = f(jawRightY, target.jawRightY),
      jawRadius = f(jawRadius, target.jawRadius),
      faceCenterX = f(faceCenterX, target.faceCenterX),
      eyeLeftX = f(eyeLeftX, target.eyeLeftX),
      eyeLeftY = f(eyeLeftY, target.eyeLeftY),
      eyeRightX = f(eyeRightX, target.eyeRightX),
      eyeRightY = f(eyeRightY, target.eyeRightY),
      eyeRadius = f(eyeRadius, target.eyeRadius),
      lipCenterX = f(lipCenterX, target.lipCenterX),
      lipCenterY = f(lipCenterY, target.lipCenterY),
      lipRadiusWide = f(lipRadiusWide, target.lipRadiusWide),
      lipRadiusTall = f(lipRadiusTall, target.lipRadiusTall),
    )
  }
}

/**
 * ML Kit face landmarks, throttled and smoothed.
 *
 * The capture thread only does the (unavoidable) texture→I420 readback and a
 * cheap downscale; detection runs on a single background thread. A frame or
 * two of lag on the blush is invisible; blocking the capturer would not be.
 */
internal class OrbitBeautyFaceTracker {

  private val detector: FaceDetector = FaceDetection.getClient(
    FaceDetectorOptions.Builder()
      .setLandmarkMode(FaceDetectorOptions.LANDMARK_MODE_ALL)
      .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
      .setContourMode(FaceDetectorOptions.CONTOUR_MODE_NONE)
      .setMinFaceSize(0.15f)
      .build(),
  )

  private val executor: ExecutorService = Executors.newSingleThreadExecutor { r ->
    Thread(r, "orbit-beauty-face").apply { isDaemon = true }
  }

  private val pose = AtomicReference(OrbitBeautyFacePose())
  private val busy = AtomicBoolean(false)
  private var lastSubmitMs = 0L

  private var smoothed: OrbitBeautyFacePose? = null
  private var misses = 0

  fun currentPose(): OrbitBeautyFacePose = pose.get()

  /**
   * Schedules a detection when the throttle and the previous job allow.
   * Must be called on the capture / GL thread because [VideoFrame.TextureBuffer.toI420]
   * needs the texture's EGL context to be current.
   */
  fun submit(buffer: VideoFrame.TextureBuffer, rotationDegrees: Int) {
    val now = SystemClock.elapsedRealtime()
    if (now - lastSubmitMs < MIN_INTERVAL_MS) return
    if (!busy.compareAndSet(false, true)) return
    lastSubmitMs = now

    val i420 = try {
      buffer.toI420()
    } catch (_: Throwable) {
      busy.set(false)
      return
    }
    if (i420 == null) {
      busy.set(false)
      return
    }

    val snapshot = try {
      snapshotDownscaled(i420, MAX_EDGE)
    } catch (_: Throwable) {
      null
    } finally {
      i420.release()
    }

    if (snapshot == null) {
      busy.set(false)
      return
    }

    executor.execute {
      try {
        detect(snapshot, rotationDegrees)
      } finally {
        busy.set(false)
      }
    }
  }

  fun invalidate() {
    pose.set(OrbitBeautyFacePose())
    smoothed = null
    misses = 0
  }

  fun close() {
    invalidate()
    executor.shutdownNow()
    try {
      detector.close()
    } catch (_: Throwable) {
    }
  }

  private fun detect(snap: YuvSnapshot, rotationDegrees: Int) {
    val image = InputImage.fromByteArray(
      snap.nv21,
      snap.width,
      snap.height,
      rotationDegrees,
      InputImage.IMAGE_FORMAT_NV21,
    )

    val faces: List<Face> = try {
      Tasks.await(detector.process(image))
    } catch (_: Throwable) {
      noteMiss()
      return
    }

    val face = faces.maxByOrNull { it.boundingBox.width() * it.boundingBox.height() }
    if (face == null) {
      noteMiss()
      return
    }

    val measured = poseFromFace(face, snap.width, snap.height, rotationDegrees) ?: run {
      noteMiss()
      return
    }

    // Smoothed toward the new reading rather than snapped to it. Detection
    // jitters by a pixel or two between frames, and on the slimming warp that
    // shows up as the jaw line breathing.
    val next = smoothed?.blend(measured, EMA) ?: measured
    smoothed = next
    misses = 0
    pose.set(next)
  }

  private fun noteMiss() {
    if (++misses >= MISS_LIMIT) {
      pose.set(OrbitBeautyFacePose())
      smoothed = null
    }
  }

  /**
   * ML Kit returns landmark positions in the upright image after applying
   * [rotationDegrees]. The GLES beauty pass samples the upright texture the
   * OES→2D copy produced, so the same upright UV is what the shader wants.
   */
  private fun poseFromFace(
    face: Face,
    width: Int,
    height: Int,
    rotationDegrees: Int,
  ): OrbitBeautyFacePose? {
    val uw: Int
    val uh: Int
    when (rotationDegrees) {
      90, 270 -> { uw = height; uh = width }
      else -> { uw = width; uh = height }
    }

    fun landmark(type: Int): Pair<Float, Float>? {
      val lm = face.getLandmark(type) ?: return null
      return (lm.position.x / uw) to (lm.position.y / uh)
    }

    // Distance in fractions of the frame width on both axes, matching how the
    // shader measures. Every makeup radius is derived from one of these rather
    // than from the bounding box, so it scales with the face and not with how
    // much room ML Kit left around it.
    fun span(a: Pair<Float, Float>, b: Pair<Float, Float>): Float {
      val dx = a.first - b.first
      val dy = (a.second - b.second) * uh / uw
      return hypot(dx, dy)
    }

    val leftEye = landmark(FaceLandmark.LEFT_EYE)
    val rightEye = landmark(FaceLandmark.RIGHT_EYE)
    val mouthLeft = landmark(FaceLandmark.MOUTH_LEFT)
    val mouthRight = landmark(FaceLandmark.MOUTH_RIGHT)
    val mouthBottom = landmark(FaceLandmark.MOUTH_BOTTOM)

    var left = landmark(FaceLandmark.LEFT_CHEEK)
    var right = landmark(FaceLandmark.RIGHT_CHEEK)

    if (left == null || right == null) {
      val mouth = mouthBottom
        ?: run {
          if (mouthLeft != null && mouthRight != null) {
            ((mouthLeft.first + mouthRight.first) * 0.5f) to
              ((mouthLeft.second + mouthRight.second) * 0.5f)
          } else {
            landmark(FaceLandmark.NOSE_BASE)?.let { it.first to min(0.95f, it.second + 0.12f) }
          }
        }
      if (leftEye == null || rightEye == null || mouth == null) return null

      if (left == null) {
        val x = max(0.02f, leftEye.first * 0.55f + mouth.first * 0.45f - 0.02f)
        val y = leftEye.second * 0.35f + mouth.second * 0.65f
        left = x to y
      }
      if (right == null) {
        val x = min(0.98f, rightEye.first * 0.55f + mouth.first * 0.45f + 0.02f)
        val y = rightEye.second * 0.35f + mouth.second * 0.65f
        right = x to y
      }
    }

    val box: Rect = face.boundingBox
    val faceWidth = box.width().toFloat() / uw
    val faceHeight = box.height().toFloat() / uh
    val radius = max(0.10f, min(0.28f, faceWidth * 0.38f))

    // Eyes and mouth for the makeup passes. When ML Kit did not return one of
    // them the point is taken from the box at the proportions of an average
    // face: makeup placed from proportions is a little soft, and better than a
    // look that switches itself off for a frame.
    val eyeL = leftEye
      ?: ((box.left.toFloat() / uw + faceWidth * 0.30f) to
        (box.top.toFloat() / uh + faceHeight * 0.42f))
    val eyeR = rightEye
      ?: ((box.left.toFloat() / uw + faceWidth * 0.70f) to
        (box.top.toFloat() / uh + faceHeight * 0.42f))
    // Eye half width, from the distance between the eyes rather than from the
    // eye itself, which ML Kit does not measure. Enough to cover the lashes.
    val eyeRadius = max(0.015f, min(0.14f, span(eyeL, eyeR) * 0.32f))

    val lipCenter: Pair<Float, Float>
    val lipWide: Float
    if (mouthLeft != null && mouthRight != null) {
      val cornerMid = ((mouthLeft.first + mouthRight.first) * 0.5f) to
        ((mouthLeft.second + mouthRight.second) * 0.5f)
      // The corners sit on the lip line, which is not the middle of a mouth:
      // the body of it is a little way toward the lower lip.
      lipCenter = if (mouthBottom != null) {
        (cornerMid.first + (mouthBottom.first - cornerMid.first) * 0.18f) to
          (cornerMid.second + (mouthBottom.second - cornerMid.second) * 0.18f)
      } else {
        cornerMid
      }
      // A little past the corners, so the tint does not stop short of them.
      lipWide = span(mouthLeft, mouthRight) * 0.58f
    } else {
      lipCenter = (box.exactCenterX() / uw) to (box.top.toFloat() / uh + faceHeight * 0.75f)
      lipWide = faceWidth * 0.22f
    }
    val lipRadiusWide = max(0.02f, min(0.30f, lipWide))

    // Jaw line. The box is axis aligned, so its sides track the silhouette and
    // its bottom sits near the chin. The widest part of the jaw is between the
    // cheeks and the chin, not at either, which is where the warp has to bite
    // for the result to read as a slimmer face and not a pointed one.
    val centerX = box.exactCenterX() / uw
    val bottom = box.bottom.toFloat() / uh
    val cheekY = (left.second + right.second) * 0.5f
    val jawY = min(0.995f, cheekY + (bottom - cheekY) * 0.55f)
    // Pulled a little inside the box so the pull peaks on the contour rather
    // than beyond it, where half its reach would be spent on the background.
    val inset = faceWidth * 0.08f

    return OrbitBeautyFacePose(
      valid = true,
      cheekLeftX = left.first,
      cheekLeftY = left.second,
      cheekRightX = right.first,
      cheekRightY = right.second,
      cheekRadius = radius,
      jawLeftX = box.left.toFloat() / uw + inset,
      jawLeftY = jawY,
      jawRightX = box.right.toFloat() / uw - inset,
      jawRightY = jawY,
      jawRadius = max(0.08f, min(0.30f, faceWidth * 0.42f)),
      faceCenterX = centerX,
      eyeLeftX = eyeL.first,
      eyeLeftY = eyeL.second,
      eyeRightX = eyeR.first,
      eyeRightY = eyeR.second,
      eyeRadius = eyeRadius,
      lipCenterX = lipCenter.first,
      lipCenterY = lipCenter.second,
      lipRadiusWide = lipRadiusWide,
      // Mouth width to lip height is close to constant across faces, and it
      // is the one lip dimension neither platform's detector measures, so it
      // is taken from the width on both.
      lipRadiusTall = lipRadiusWide * 0.46f,
    )
  }

  private class YuvSnapshot(val nv21: ByteArray, val width: Int, val height: Int)

  /**
   * Copies an I420 frame into a downscaled NV21. Nearest-neighbour is enough
   * for landmarks: ML Kit wants a face, not a pretty picture, and the copy
   * has to finish on the capture thread.
   */
  private fun snapshotDownscaled(i420: VideoFrame.I420Buffer, maxEdge: Int): YuvSnapshot {
    val srcW = i420.width
    val srcH = i420.height
    val scale = min(1f, maxEdge.toFloat() / max(srcW, srcH))
    val dstW = max(2, ((srcW * scale).toInt() and 1.inv()))
    val dstH = max(2, ((srcH * scale).toInt() and 1.inv()))

    val ySrc = i420.dataY
    val uSrc = i420.dataU
    val vSrc = i420.dataV
    val yStride = i420.strideY
    val uStride = i420.strideU
    val vStride = i420.strideV

    val nv21 = ByteArray(dstW * dstH + dstW * dstH / 2)
    for (y in 0 until dstH) {
      val sy = (y * srcH) / dstH
      val dstRow = y * dstW
      val srcRow = sy * yStride
      for (x in 0 until dstW) {
        val sx = (x * srcW) / dstW
        nv21[dstRow + x] = ySrc.get(srcRow + sx)
      }
    }
    val chromaDst = dstW * dstH
    val dstChromaH = dstH / 2
    val dstChromaW = dstW / 2
    for (y in 0 until dstChromaH) {
      val sy = (y * (srcH / 2)) / dstChromaH
      for (x in 0 until dstChromaW) {
        val sx = (x * (srcW / 2)) / dstChromaW
        val dst = chromaDst + y * dstW + x * 2
        nv21[dst] = vSrc.get(sy * vStride + sx)
        nv21[dst + 1] = uSrc.get(sy * uStride + sx)
      }
    }
    return YuvSnapshot(nv21, dstW, dstH)
  }

  private companion object {
    const val MIN_INTERVAL_MS = 80L
    const val MISS_LIMIT = 6
    const val EMA = 0.40f
    const val MAX_EDGE = 320
  }
}
