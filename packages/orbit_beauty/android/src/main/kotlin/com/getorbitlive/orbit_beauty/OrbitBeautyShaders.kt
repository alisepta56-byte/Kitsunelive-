package com.getorbitlive.orbit_beauty

/**
 * The GLSL for the beauty pass.
 *
 * ES 2.0 rather than 3.0 on purpose: nothing here needs a newer shading
 * language, and 2.0 reaches every device flutter_webrtc runs on.
 */
internal object OrbitBeautyShaders {

  const val VERTEX = """
attribute vec4 aPos;
attribute vec2 aTex;
uniform mat4 uTexMatrix;
varying vec2 vTex;
void main() {
  gl_Position = aPos;
  vTex = (uTexMatrix * vec4(aTex, 0.0, 1.0)).xy;
}
"""

  /**
   * Camera frames arrive as an external texture whose orientation lives in a
   * transform matrix. Resolving both into a plain 2D texture once means every
   * later pass can sample normally and read neighbouring pixels, which an
   * external sampler with a skewed matrix cannot do reliably.
   */
  const val FRAG_OES_TO_2D = """
#extension GL_OES_EGL_image_external : require
precision mediump float;
uniform samplerExternalOES uTex;
varying vec2 vTex;
void main() {
  gl_FragColor = texture2D(uTex, vTex);
}
"""

  /** Same copy for devices that hand over a regular 2D texture. */
  const val FRAG_2D_TO_2D = """
precision mediump float;
uniform sampler2D uTex;
varying vec2 vTex;
void main() {
  gl_FragColor = texture2D(uTex, vTex);
}
"""

  /**
   * One axis of a 9-tap Gaussian, run twice. Separating it turns 81 samples
   * per pixel into 18, which is the difference between fitting the frame
   * budget and not.
   */
  const val FRAG_BLUR = """
precision mediump float;
uniform sampler2D uTex;
uniform vec2 uStep;
varying vec2 vTex;
void main() {
  vec4 sum = texture2D(uTex, vTex) * 0.2270270270;
  vec2 o1 = uStep * 1.3846153846;
  vec2 o2 = uStep * 3.2307692308;
  sum += texture2D(uTex, vTex + o1) * 0.3162162162;
  sum += texture2D(uTex, vTex - o1) * 0.3162162162;
  sum += texture2D(uTex, vTex + o2) * 0.0702702703;
  sum += texture2D(uTex, vTex - o2) * 0.0702702703;
  gl_FragColor = sum;
}
"""

  /**
   * Everything the look is made of, in one pass.
   *
   * The smoothing is a selective (surface) blur, not a plain blur: the
   * difference between the frame and its blur is the detail layer, and only
   * the low-amplitude part of it — blemishes, sensor noise, uneven tone — is
   * removed. Strong edges such as eyes, lashes, lips and nostrils have a large
   * difference and survive untouched. That is what keeps a filtered face from
   * looking like plastic, and it is why strength alone is not enough.
   *
   * Every effect is multiplied by a skin mask derived from chroma, so hair,
   * clothing and background are left alone.
   *
   * The makeup passes — contour, blush, highlight, lips and eyes — are placed
   * from landmarks instead, in the order a face is actually made up: shape
   * first, colour on top of it, features last. Each one is gated on tracking,
   * because a lip colour where the mouth was a moment ago is worse than no
   * lip colour at all.
   */
  const val FRAG_BEAUTY = """
// The face warp offsets texture coordinates by a fraction of a percent of the
// frame. At mediump that lands inside one quantisation step on a 1080-wide
// texture and the slimming comes out as visible steps rather than a curve.
#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;
#else
precision mediump float;
#endif

uniform sampler2D uSrc;
uniform sampler2D uBlur;
uniform vec2 uTexel;
uniform float uAspect;

uniform float uSmooth;
uniform float uWhiten;
uniform float uRosy;
uniform float uSharpen;
uniform float uTemperature;
uniform float uGlow;
uniform float uContrast;
uniform float uVibrance;
uniform float uLowLight;
uniform float uThinFace;

uniform float uLipTint;
uniform float uLipGloss;
uniform float uEyeDefine;
uniform float uEyeBrighten;
uniform float uContour;
uniform float uHighlight;
uniform float uBlemish;
uniform float uDarkFactor;
uniform vec3 uLipShade;
uniform vec3 uBlushShade;

// Cheek centres in texture space and the radius they fade over. When no face
// was found the caller sets uFaceValid to 0 and rosy spreads over all skin.
uniform vec2 uCheekL;
uniform vec2 uCheekR;
uniform float uCheekRadius;
uniform float uFaceValid;

// Jaw line, for slimming: the two points the warp pulls in from, how far its
// influence reaches, and the axis it pulls toward.
uniform vec2 uJawL;
uniform vec2 uJawR;
uniform float uJawRadius;
uniform float uFaceCenterX;

// Eyes and mouth, for the makeup passes. Radii are fractions of the frame
// width; the lip pair is the half width across the mouth and the half height
// along the face, in that order.
uniform vec2 uEyeL;
uniform vec2 uEyeR;
uniform float uEyeRadius;
uniform vec2 uLipCenter;
uniform vec2 uLipRadius;

varying vec2 vTex;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

// How close a pixel is to skin, 0..1, from its position in YCbCr. Chroma is
// used rather than RGB because it separates tone from brightness, so the same
// range covers a face in shade and the same face in sunlight, and covers pale
// and dark skin alike.
float skinMask(vec3 rgb) {
  float y  = dot(rgb, LUMA);
  float cb = (rgb.b - y) * 0.564;
  float cr = (rgb.r - y) * 0.713;

  float inCb = smoothstep(-0.28, -0.18, cb) * (1.0 - smoothstep(0.03, 0.10, cb));
  float inCr = smoothstep(-0.03, 0.02, cr) * (1.0 - smoothstep(0.20, 0.28, cr));
  // Very dark and blown-out pixels carry no usable chroma; excluding them
  // keeps the mask off shadows and specular highlights.
  float inY  = smoothstep(0.03, 0.10, y) * (1.0 - smoothstep(0.94, 1.0, y));
  return pow(clamp(inCb * inCr * inY, 0.0, 1.0), 0.6);
}

float saturation(vec3 rgb) {
  return max(max(rgb.r, rgb.g), rgb.b) - min(min(rgb.r, rgb.g), rgb.b);
}

// UV to face space: both axes in fractions of the frame's width, so a radius
// taken from the face's own width covers the same distance vertically as it
// does horizontally whatever shape the frame is.
vec2 toFace(vec2 v) {
  return vec2(v.x, v.y / max(uAspect, 1e-4));
}

// Soft round mask: flat through the middle, gone by radius. Every makeup pass
// is placed with one of these rather than with a hard region, because the edge
// of a brush stroke is the part a viewer would notice.
float blob(vec2 uv, vec2 center, float radius) {
  float r = length(toFace(uv - center)) / max(radius, 1e-4);
  return 1.0 - smoothstep(0.45, 1.0, r);
}

// The same, along the segment a to b. Used for the nose bridge, which is a
// line rather than a spot.
float ridge(vec2 uv, vec2 a, vec2 b, float radius) {
  vec2 pa = toFace(uv - a);
  vec2 ba = toFace(b - a);
  float t = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6), 0.0, 1.0);
  float d = length(pa - ba * t) / max(radius, 1e-4);
  return 1.0 - smoothstep(0.35, 1.0, d);
}

// How hard one jaw point pulls at this pixel. Zero at the edge of its reach
// and flat at the centre, so the warp has no boundary to see.
float pull(vec2 uv, vec2 center, float radius) {
  vec2 d = (uv - center) * vec2(uAspect, 1.0);
  float r = length(d) / max(radius, 1e-4);
  if (r >= 1.0) return 0.0;
  float t = 1.0 - r;
  return t * t;
}

// Face slimming.
//
// Sampling outward from the jaw moves what is there inward, which narrows the
// silhouette. The direction is taken from the face axis rather than assumed,
// because a front camera hands over a mirrored frame and a fixed sign would
// widen the face on one of the two.
//
// Only the sample position moves; nothing is stretched to fill, so an
// untracked frame simply reads the pixel it always would have.
vec2 slim(vec2 uv) {
  if (uFaceValid < 0.5 || uThinFace <= 0.0) return uv;

  float amount = uThinFace * uJawRadius * 0.30;
  float left  = pull(uv, uJawL, uJawRadius) * sign(uJawL.x - uFaceCenterX);
  float right = pull(uv, uJawR, uJawRadius) * sign(uJawR.x - uFaceCenterX);
  return vec2(uv.x + (left + right) * amount, uv.y);
}

void main() {
  vec2 uv = slim(vTex);

  vec3 src  = texture2D(uSrc, uv).rgb;
  vec3 blur = texture2D(uBlur, uv).rgb;
  float skin = skinMask(src);

  // --- selective smoothing -------------------------------------------------
  vec3 detail = src - blur;
  float amp = max(max(abs(detail.r), abs(detail.g)), abs(detail.b));
  // Below ~0.045 is blemish and noise; above ~0.16 is a real edge. Between the
  // two the weight rolls off so there is no visible boundary.
  float darkAmp = max(max(-detail.r, -detail.g), -detail.b);
  float hi = mix(0.16, uBlemish, uSmooth);
  float lo = mix(0.045, 0.06, uSmooth);
  float low = 1.0 - smoothstep(lo, hi, max(amp - darkAmp, darkAmp * uDarkFactor));
  vec3 color = src - detail * (uSmooth * low * skin);
  color = mix(color, blur, clamp(skin * low * 0.5, 0.0, 0.85));

  // --- put detail back where the eye looks ---------------------------------
  // Applied off the skin mask, so it lands on eyes, brows and lips: the
  // features that make a face read as sharp after the skin has been softened.
  float edge = 1.0 - skin;
  color += detail * (uSharpen * edge);

  // --- low light -----------------------------------------------------------
  // A gamma lift held to the dark end by a luma weight, so a face in a dim
  // room comes up while a lamp behind it keeps its highlights. Runs before the
  // skin lift: expose the picture first, flatter it second.
  if (uLowLight > 0.0) {
    vec3 base = clamp(color, 0.0, 1.0);
    vec3 lifted = pow(base, vec3(1.0 / (1.0 + 0.9 * uLowLight)));
    float shadow = 1.0 - smoothstep(0.25, 0.75, dot(base, LUMA));
    color = mix(color, lifted, shadow);
  }

  // --- whitening -----------------------------------------------------------
  // A gamma lift rather than a linear add, so shadows open up while highlights
  // stay put instead of clipping to white.
  if (uWhiten > 0.0) {
    float w = uWhiten * skin;
    vec3 lifted = pow(clamp(color, 0.0, 1.0), vec3(1.0 - 0.45 * w));
    // Skin that is lifted without losing yellow turns sallow, so the blue
    // channel comes up slightly faster than the rest.
    lifted.b = min(1.0, lifted.b * (1.0 + 0.06 * w));
    lifted.r = min(1.0, lifted.r * (1.0 - 0.01 * w));
    color = mix(color, lifted, 1.0);
  }

  // --- makeup geometry -----------------------------------------------------
  // Taken from distances between landmarks rather than from the frame's axes,
  // so a tilted head places the colour the same way an upright one does.
  vec2 eyeMid = (uEyeL + uEyeR) * 0.5;
  vec2 axis = eyeMid - uLipCenter;          // mouth to eyes: up the face
  vec2 midLine = uLipCenter + axis * 0.5;   // nose height, on the centre line
  bool madeUp = uFaceValid > 0.5;

  // --- contour -------------------------------------------------------------
  // Outward from the centre line through the cheek is the hollow under the
  // cheekbone, which is where a contour brush goes. Multiplied rather than
  // laid on top, so it deepens the tone it finds instead of greying it, and
  // warm rather than neutral, because a grey shadow on skin reads as dirt.
  if (madeUp && uContour > 0.0) {
    vec2 cl = uCheekL + (uCheekL - midLine) * 0.40;
    vec2 cr = uCheekR + (uCheekR - midLine) * 0.40;
    float w = max(blob(uv, cl, uCheekRadius * 0.80), blob(uv, cr, uCheekRadius * 0.80));
    color *= mix(vec3(1.0), vec3(0.80, 0.70, 0.66), uContour * w * skin * 0.85);
  }

  // --- rosy ----------------------------------------------------------------
  if (uRosy > 0.0) {
    float placement = 1.0;
    if (madeUp) {
      placement = max(blob(uv, uCheekL, uCheekRadius), blob(uv, uCheekR, uCheekRadius));
    }
    float amount = uRosy * skin * placement * 0.35;
    // Screen rather than mix, so the colour sits on top of the skin instead of
    // replacing it and washing out the underlying tone.
    color = 1.0 - (1.0 - color) * (1.0 - uBlushShade * amount);
  }

  // --- highlight -----------------------------------------------------------
  if (madeUp && uHighlight > 0.0) {
    vec2 hl = mix(uCheekL, uEyeL, 0.45);
    vec2 hr = mix(uCheekR, uEyeR, 0.45);
    float w = max(blob(uv, hl, uCheekRadius * 0.55), blob(uv, hr, uCheekRadius * 0.55));
    // And down the nose bridge, from between the eyes to the tip.
    w = max(w, ridge(uv, eyeMid - axis * 0.05, uLipCenter + axis * 0.45, uEyeRadius * 0.40));
    color = 1.0 - (1.0 - color) * (1.0 - vec3(1.0, 0.98, 0.94) * (uHighlight * w * skin * 0.28));
  }

  // --- lips ----------------------------------------------------------------
  if (madeUp && (uLipTint > 0.0 || uLipGloss > 0.0)) {
    // An ellipse the face orients: its axis comes from the landmarks, so the
    // mouth stays covered when the head tilts.
    vec2 axisFace = toFace(axis);
    vec2 up = axisFace / max(length(axisFace), 1e-4);
    vec2 across = vec2(-up.y, up.x);
    vec2 d = toFace(uv - uLipCenter);
    float r = length(vec2(dot(d, across) / max(uLipRadius.x, 1e-4),
                          dot(d, up) / max(uLipRadius.y, 1e-4)));
    float region = 1.0 - smoothstep(0.70, 1.0, r);
    if (region > 0.0) {
      vec3 base = clamp(color, 0.0, 1.0);
      float lum = dot(base, LUMA);
      // Teeth are the bright, colourless part of a mouth. Colour laid over
      // them is the tell that gives a cheap lipstick filter away.
      float teeth = smoothstep(0.55, 0.78, lum) *
                    (1.0 - smoothstep(0.10, 0.22, saturation(base)));
      float lips = region * (1.0 - teeth);
      // The shade supplies the colour, the frame keeps its own light: lip
      // texture, the shadow at the lip line and the highlight on it all
      // survive, which a flat fill destroys.
      vec3 tinted = clamp(uLipShade * (0.30 + 1.05 * lum), 0.0, 1.0);
      color = mix(color, tinted, uLipTint * lips * 0.92);
      if (uLipGloss > 0.0) {
        // Sheen only where the lip already catches light, so it moves with the
        // mouth instead of sitting on top of it.
        float sheen = pow(clamp(lum * 1.2, 0.0, 1.0), 5.0) * lips * uLipGloss * 0.55;
        color = 1.0 - (1.0 - color) * (1.0 - vec3(sheen));
      }
    }
  }

  // --- eyes ----------------------------------------------------------------
  if (madeUp && (uEyeDefine > 0.0 || uEyeBrighten > 0.0)) {
    float eyes = max(blob(uv, uEyeL, uEyeRadius), blob(uv, uEyeR, uEyeRadius));
    // Neither platform's detector hands over brow points, so the brow is a
    // band a fixed fraction of the eye-to-mouth axis above the eye. That is
    // stable across faces and identical on both platforms, which matters more
    // here than the last few pixels of accuracy.
    float brows = max(blob(uv, uEyeL + axis * 0.18, uEyeRadius * 0.85),
                      blob(uv, uEyeR + axis * 0.18, uEyeRadius * 0.85));
    vec3 base = clamp(color, 0.0, 1.0);
    float lum = dot(base, LUMA);

    if (uEyeDefine > 0.0) {
      // Only what is already dark, and not skin: lashes, liner, brows and the
      // rim of the iris. The lid between them keeps its brightness, so this
      // defines the eye rather than smudging shadow around it.
      float dark = 1.0 - smoothstep(0.10, 0.52, lum);
      color *= 1.0 - uEyeDefine * max(eyes, brows) * dark * (1.0 - skin * 0.80) * 0.55;
    }

    if (uEyeBrighten > 0.0) {
      // The white of the eye: bright and colourless. Lifting it and pulling
      // the red out of it is what makes a tired face read as rested.
      float white = smoothstep(0.30, 0.62, lum) *
                    (1.0 - smoothstep(0.12, 0.28, saturation(base)));
      vec3 lifted = min(mix(color, vec3(lum), 0.55) * 1.18 + 0.03, vec3(1.0));
      color = mix(color, lifted, uEyeBrighten * eyes * white);
    }
  }

  // --- glow ----------------------------------------------------------------
  // The blur is already the low frequency copy of the frame, so its highlights
  // are a bloom for free. Screened on top, that is the soft box look: bright
  // areas bleed into what is next to them and skin texture settles down.
  if (uGlow > 0.0) {
    vec3 bright = max(blur - 0.62, 0.0) * 2.63;
    color = 1.0 - (1.0 - color) * (1.0 - bright * (uGlow * 0.55));
  }

  // --- contrast ------------------------------------------------------------
  // Kept small deliberately. Whatever this produces the encoder has to carry,
  // and crushed blacks spend bitrate on detail nobody sees.
  if (uContrast > 0.0) {
    color = (color - 0.5) * (1.0 + uContrast * 0.6) + 0.5;
    color = pow(clamp(color, 0.0, 1.0), vec3(1.0 + uContrast * 0.38));
  }

  // --- vibrance ------------------------------------------------------------
  // Saturation pushed hardest where there is least, and held back on skin.
  // That puts the colour into lips, eyes and clothing rather than turning the
  // face ruddy, which is what a flat saturation control does.
  if (uVibrance > 0.0) {
    vec3 base = clamp(color, 0.0, 1.0);
    float lum = dot(base, LUMA);
    float sat = max(max(base.r, base.g), base.b) - min(min(base.r, base.g), base.b);
    float boost = uVibrance * (1.0 - sat) * (1.0 - skin * 0.75);
    color = mix(vec3(lum), base, 1.0 + boost * 1.2);
  }

  // --- white balance -------------------------------------------------------
  if (uTemperature != 0.0) {
    float t = uTemperature * 0.08;
    color.r = clamp(color.r + t, 0.0, 1.0);
    color.b = clamp(color.b - t, 0.0, 1.0);
  }

  gl_FragColor = vec4(clamp(color, 0.0, 1.0), 1.0);
}
"""
}
