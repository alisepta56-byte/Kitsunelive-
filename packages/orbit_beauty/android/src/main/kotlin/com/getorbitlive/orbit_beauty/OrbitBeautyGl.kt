package com.getorbitlive.orbit_beauty

import android.opengl.GLES11Ext
import android.opengl.GLES20
import android.util.Log
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer

/** A colour texture with the framebuffer that renders into it. */
internal class GlTarget(var width: Int, var height: Int) {
  var texture = 0
    private set
  var framebuffer = 0
    private set

  /** Allocate or resize. Same size → no-op (avoids Mali EGL churn). */
  fun ensure(w: Int, h: Int) {
    if (texture != 0 && framebuffer != 0 && w == width && h == height) return
    release()
    width = w
    height = h

    val tex = IntArray(1)
    GLES20.glGenTextures(1, tex, 0)
    texture = tex[0]
    GLES20.glBindTexture(GLES20.GL_TEXTURE_2D, texture)
    GLES20.glTexImage2D(
      GLES20.GL_TEXTURE_2D, 0, GLES20.GL_RGBA, w, h, 0,
      GLES20.GL_RGBA, GLES20.GL_UNSIGNED_BYTE, null,
    )
    GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D, GLES20.GL_TEXTURE_MIN_FILTER, GLES20.GL_LINEAR)
    GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D, GLES20.GL_TEXTURE_MAG_FILTER, GLES20.GL_LINEAR)
    // Clamping matters for the blur: wrapping would pull the opposite edge of
    // the frame into the taps and leave a bright seam down the sides.
    GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D, GLES20.GL_TEXTURE_WRAP_S, GLES20.GL_CLAMP_TO_EDGE)
    GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D, GLES20.GL_TEXTURE_WRAP_T, GLES20.GL_CLAMP_TO_EDGE)

    val fbo = IntArray(1)
    GLES20.glGenFramebuffers(1, fbo, 0)
    framebuffer = fbo[0]
    GLES20.glBindFramebuffer(GLES20.GL_FRAMEBUFFER, framebuffer)
    GLES20.glFramebufferTexture2D(
      GLES20.GL_FRAMEBUFFER, GLES20.GL_COLOR_ATTACHMENT0,
      GLES20.GL_TEXTURE_2D, texture, 0,
    )
    GLES20.glBindFramebuffer(GLES20.GL_FRAMEBUFFER, 0)
  }

  fun release() {
    if (framebuffer != 0) {
      GLES20.glDeleteFramebuffers(1, intArrayOf(framebuffer), 0)
      framebuffer = 0
    }
    if (texture != 0) {
      GLES20.glDeleteTextures(1, intArrayOf(texture), 0)
      texture = 0
    }
  }
}

internal class GlProgram(vertex: String, fragment: String) {
  /// What the driver said when it refused. Null when the program linked.
  var error: String? = null
    private set

  val id: Int = link(vertex, fragment)
  private val locations = HashMap<String, Int>()

  fun uniform(name: String): Int =
    locations.getOrPut("u:$name") { GLES20.glGetUniformLocation(id, name) }

  fun attrib(name: String): Int =
    locations.getOrPut("a:$name") { GLES20.glGetAttribLocation(id, name) }

  fun release() {
    if (id != 0) GLES20.glDeleteProgram(id)
  }

  private fun link(vs: String, fs: String): Int {
    val v = compile(GLES20.GL_VERTEX_SHADER, vs)
    val f = compile(GLES20.GL_FRAGMENT_SHADER, fs)
    if (v == 0 || f == 0) return 0
    val p = GLES20.glCreateProgram()
    GLES20.glAttachShader(p, v)
    GLES20.glAttachShader(p, f)
    GLES20.glLinkProgram(p)
    // The shaders are only referenced by the program now, so the driver can
    // drop them as soon as it is done linking.
    GLES20.glDeleteShader(v)
    GLES20.glDeleteShader(f)

    val status = IntArray(1)
    GLES20.glGetProgramiv(p, GLES20.GL_LINK_STATUS, status, 0)
    if (status[0] != GLES20.GL_TRUE) {
      error = "link: ${GLES20.glGetProgramInfoLog(p)}"
      Log.e(TAG, error!!)
      GLES20.glDeleteProgram(p)
      return 0
    }
    return p
  }

  private fun compile(type: Int, source: String): Int {
    val s = GLES20.glCreateShader(type)
    GLES20.glShaderSource(s, source)
    GLES20.glCompileShader(s)
    val status = IntArray(1)
    GLES20.glGetShaderiv(s, GLES20.GL_COMPILE_STATUS, status, 0)
    if (status[0] != GLES20.GL_TRUE) {
      // Without this the driver's message is thrown away and a one-character
      // mistake in a shader looks exactly like a device that cannot run the
      // filter at all.
      val kind = if (type == GLES20.GL_VERTEX_SHADER) "vertex" else "fragment"
      error = "$kind: ${GLES20.glGetShaderInfoLog(s)}"
      Log.e(TAG, error!!)
      GLES20.glDeleteShader(s)
      return 0
    }
    return s
  }

  private companion object {
    const val TAG = "OrbitBeauty"
  }
}

/**
 * The beauty pass.
 *
 * Runs entirely on whichever EGL context is current on the calling thread.
 * For camera frames that is the capture thread's context, the one that owns
 * the incoming texture — so there is no context to create, make current, or
 * share, and no chance of stealing the context out from under the capturer.
 */
internal class OrbitBeautyGl {

  private var oesToTex: GlProgram? = null
  private var texToTex: GlProgram? = null
  private var blur: GlProgram? = null
  private var beauty: GlProgram? = null

  private val source = GlTarget(0, 0)
  private val blurPass1 = GlTarget(0, 0)
  private val blurPass2 = GlTarget(0, 0)
  // Round-robin outputs so an in-flight WebRTC frame keeps a stable texture
  // while we render the next. Never detach/delete per frame — that was the
  // Mali `eglp_winsys_populate_image_templates` spam (25 FBO+tex / sec).
  private val outputs = Array(OUTPUT_SLOTS) { GlTarget(0, 0) }
  private var outputSlot = 0

  private var quad: FloatBuffer? = null
  private var uv: FloatBuffer? = null
  private var ready = false

  val isReady get() = ready

  /// Why [initialize] failed, for the caller to report. Null when it worked.
  var error: String? = null
    private set

  fun initialize(): Boolean {
    if (ready) return true

    quad = floats(floatArrayOf(-1f, -1f, 1f, -1f, -1f, 1f, 1f, 1f))
    uv = floats(floatArrayOf(0f, 0f, 1f, 0f, 0f, 1f, 1f, 1f))

    oesToTex = GlProgram(OrbitBeautyShaders.VERTEX, OrbitBeautyShaders.FRAG_OES_TO_2D)
    texToTex = GlProgram(OrbitBeautyShaders.VERTEX, OrbitBeautyShaders.FRAG_2D_TO_2D)
    blur = GlProgram(OrbitBeautyShaders.VERTEX, OrbitBeautyShaders.FRAG_BLUR)
    beauty = GlProgram(OrbitBeautyShaders.VERTEX, OrbitBeautyShaders.FRAG_BEAUTY)

    val programs = listOf(oesToTex, texToTex, blur, beauty)
    ready = programs.all { (it?.id ?: 0) != 0 }
    if (!ready) {
      error = programs.firstNotNullOfOrNull { it?.error } ?: "shader setup failed"
      release()
    }
    return ready
  }

  /**
   * Renders one frame and returns the pooled texture id holding the result,
   * or 0 if the pass could not run.
   *
   * Ownership stays with this [OrbitBeautyGl]. Callers must **not**
   * `glDeleteTextures` the id — recycle happens by round-robin reuse.
   */
  fun render(
    inputTexture: Int,
    isOes: Boolean,
    texMatrix: FloatArray,
    width: Int,
    height: Int,
    params: OrbitBeautyParams,
  ): Int {
    if (!ready || width <= 0 || height <= 0) return 0

    // Half resolution for the blur. The result is only used as the low
    // frequency reference for the detail split, so the lost precision is
    // invisible while the sample count drops by four.
    val bw = maxOf(1, width / 2)
    val bh = maxOf(1, height / 2)

    source.ensure(width, height)
    blurPass1.ensure(bw, bh)
    blurPass2.ensure(bw, bh)
    val output = outputs[outputSlot]
    outputSlot = (outputSlot + 1) % OUTPUT_SLOTS
    output.ensure(width, height)

    GLES20.glDisable(GLES20.GL_BLEND)
    GLES20.glDisable(GLES20.GL_DEPTH_TEST)

    // 1 — resolve orientation and sampler type into a plain 2D texture.
    val copy = if (isOes) oesToTex!! else texToTex!!
    drawInto(source, copy) {
      bindTexture(copy, if (isOes) GLES11Ext.GL_TEXTURE_EXTERNAL_OES else GLES20.GL_TEXTURE_2D, inputTexture)
      GLES20.glUniformMatrix4fv(copy.uniform("uTexMatrix"), 1, false, texMatrix, 0)
    }

    val identity = IDENTITY

    // 2 and 3 — separable Gaussian.
    val b = blur!!
    drawInto(blurPass1, b) {
      bindTexture(b, GLES20.GL_TEXTURE_2D, source.texture)
      GLES20.glUniformMatrix4fv(b.uniform("uTexMatrix"), 1, false, identity, 0)
      GLES20.glUniform2f(b.uniform("uStep"), params.blurRadius / bw, 0f)
    }
    drawInto(blurPass2, b) {
      bindTexture(b, GLES20.GL_TEXTURE_2D, blurPass1.texture)
      GLES20.glUniformMatrix4fv(b.uniform("uTexMatrix"), 1, false, identity, 0)
      GLES20.glUniform2f(b.uniform("uStep"), 0f, params.blurRadius / bh)
    }

    // 4 — the look.
    val p = beauty!!
    drawInto(output, p) {
      GLES20.glActiveTexture(GLES20.GL_TEXTURE0)
      GLES20.glBindTexture(GLES20.GL_TEXTURE_2D, source.texture)
      GLES20.glUniform1i(p.uniform("uSrc"), 0)
      GLES20.glActiveTexture(GLES20.GL_TEXTURE1)
      GLES20.glBindTexture(GLES20.GL_TEXTURE_2D, blurPass2.texture)
      GLES20.glUniform1i(p.uniform("uBlur"), 1)
      GLES20.glActiveTexture(GLES20.GL_TEXTURE0)

      GLES20.glUniformMatrix4fv(p.uniform("uTexMatrix"), 1, false, identity, 0)
      GLES20.glUniform2f(p.uniform("uTexel"), 1f / width, 1f / height)
      // Lets the warp measure distance in round pixels rather than in a
      // rectangle stretched by the frame's shape.
      GLES20.glUniform1f(p.uniform("uAspect"), width.toFloat() / height)
      GLES20.glUniform1f(p.uniform("uSmooth"), params.smooth)
      GLES20.glUniform1f(p.uniform("uWhiten"), params.whiten)
      GLES20.glUniform1f(p.uniform("uRosy"), params.rosy)
      GLES20.glUniform1f(p.uniform("uSharpen"), params.sharpen)
      GLES20.glUniform1f(p.uniform("uTemperature"), params.temperature)
      GLES20.glUniform1f(p.uniform("uGlow"), params.glow)
      GLES20.glUniform1f(p.uniform("uContrast"), params.contrast)
      GLES20.glUniform1f(p.uniform("uVibrance"), params.vibrance)
      GLES20.glUniform1f(p.uniform("uLowLight"), params.lowLight)
      GLES20.glUniform1f(p.uniform("uThinFace"), params.thinFace)
      GLES20.glUniform1f(p.uniform("uLipTint"), params.lipTint)
      GLES20.glUniform1f(p.uniform("uLipGloss"), params.lipGloss)
      GLES20.glUniform1f(p.uniform("uEyeDefine"), params.eyeDefine)
      GLES20.glUniform1f(p.uniform("uEyeBrighten"), params.eyeBrighten)
      GLES20.glUniform1f(p.uniform("uContour"), params.contour)
      GLES20.glUniform1f(p.uniform("uHighlight"), params.highlight)
    GLES20.glUniform1f(p.uniform("uBlemish"), params.blemish)
    GLES20.glUniform1f(p.uniform("uDarkFactor"), params.darkFactor)
      GLES20.glUniform3f(
        p.uniform("uLipShade"),
        params.lipShadeR,
        params.lipShadeG,
        params.lipShadeB,
      )
      GLES20.glUniform3f(
        p.uniform("uBlushShade"),
        params.blushShadeR,
        params.blushShadeG,
        params.blushShadeB,
      )
      GLES20.glUniform2f(p.uniform("uEyeL"), params.eyeLeftX, params.eyeLeftY)
      GLES20.glUniform2f(p.uniform("uEyeR"), params.eyeRightX, params.eyeRightY)
      GLES20.glUniform1f(p.uniform("uEyeRadius"), params.eyeRadius)
      GLES20.glUniform2f(p.uniform("uLipCenter"), params.lipCenterX, params.lipCenterY)
      GLES20.glUniform2f(p.uniform("uLipRadius"), params.lipRadiusWide, params.lipRadiusTall)
      GLES20.glUniform2f(p.uniform("uCheekL"), params.cheekLeftX, params.cheekLeftY)
      GLES20.glUniform2f(p.uniform("uCheekR"), params.cheekRightX, params.cheekRightY)
      GLES20.glUniform1f(p.uniform("uCheekRadius"), params.cheekRadius)
      GLES20.glUniform2f(p.uniform("uJawL"), params.jawLeftX, params.jawLeftY)
      GLES20.glUniform2f(p.uniform("uJawR"), params.jawRightX, params.jawRightY)
      GLES20.glUniform1f(p.uniform("uJawRadius"), params.jawRadius)
      GLES20.glUniform1f(p.uniform("uFaceCenterX"), params.faceCenterX)
      GLES20.glUniform1f(p.uniform("uFaceValid"), if (params.faceValid) 1f else 0f)
    }

    GLES20.glBindFramebuffer(GLES20.GL_FRAMEBUFFER, 0)

    return output.texture
  }

  private inline fun drawInto(target: GlTarget, program: GlProgram, setup: () -> Unit) {
    GLES20.glBindFramebuffer(GLES20.GL_FRAMEBUFFER, target.framebuffer)
    GLES20.glViewport(0, 0, target.width, target.height)
    GLES20.glUseProgram(program.id)
    setup()

    val pos = program.attrib("aPos")
    val tex = program.attrib("aTex")
    GLES20.glEnableVertexAttribArray(pos)
    GLES20.glVertexAttribPointer(pos, 2, GLES20.GL_FLOAT, false, 0, quad)
    GLES20.glEnableVertexAttribArray(tex)
    GLES20.glVertexAttribPointer(tex, 2, GLES20.GL_FLOAT, false, 0, uv)
    GLES20.glDrawArrays(GLES20.GL_TRIANGLE_STRIP, 0, 4)
    GLES20.glDisableVertexAttribArray(pos)
    GLES20.glDisableVertexAttribArray(tex)
  }

  private fun bindTexture(program: GlProgram, target: Int, texture: Int) {
    GLES20.glActiveTexture(GLES20.GL_TEXTURE0)
    GLES20.glBindTexture(target, texture)
    GLES20.glUniform1i(program.uniform("uTex"), 0)
  }

  fun release() {
    source.release()
    blurPass1.release()
    blurPass2.release()
    for (o in outputs) o.release()
    outputSlot = 0
    oesToTex?.release()
    texToTex?.release()
    blur?.release()
    beauty?.release()
    oesToTex = null
    texToTex = null
    blur = null
    beauty = null
    ready = false
  }

  private fun floats(values: FloatArray): FloatBuffer =
    ByteBuffer.allocateDirect(values.size * 4)
      .order(ByteOrder.nativeOrder())
      .asFloatBuffer()
      .apply {
        put(values)
        position(0)
      }

  private companion object {
    /** Enough for encoder + preview to hold frames without overwriting. */
    const val OUTPUT_SLOTS = 4

    val IDENTITY = floatArrayOf(
      1f, 0f, 0f, 0f,
      0f, 1f, 0f, 0f,
      0f, 0f, 1f, 0f,
      0f, 0f, 0f, 1f,
    )
  }
}

/** Uniform values for one frame. */
internal data class OrbitBeautyParams(
  val smooth: Float,
  val whiten: Float,
  val rosy: Float,
  val sharpen: Float,
  val temperature: Float,
  val glow: Float = 0f,
  val contrast: Float = 0f,
  val vibrance: Float = 0f,
  val lowLight: Float = 0f,
  val thinFace: Float = 0f,
  val lipTint: Float = 0f,
  val lipGloss: Float = 0f,
  val eyeDefine: Float = 0f,
  val eyeBrighten: Float = 0f,
  val contour: Float = 0f,
  val highlight: Float = 0f,
  val blemish: Float = 0.26f,
  val darkFactor: Float = 0.70f,
  val blurRadius: Float = 1.5f,
  // Rose and soft pink, the Dart defaults. Kept here too so a look that
  // forgets to send a shade paints a plausible one rather than black.
  val lipShadeR: Float = 0.88f,
  val lipShadeG: Float = 0.38f,
  val lipShadeB: Float = 0.45f,
  val blushShadeR: Float = 1.0f,
  val blushShadeG: Float = 0.62f,
  val blushShadeB: Float = 0.68f,
  val faceValid: Boolean = false,
  val cheekLeftX: Float = 0.35f,
  val cheekLeftY: Float = 0.55f,
  val cheekRightX: Float = 0.65f,
  val cheekRightY: Float = 0.55f,
  val cheekRadius: Float = 0.22f,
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
)
