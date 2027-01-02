#ifndef OrbitBeautyShaders_h
#define OrbitBeautyShaders_h

/// Metal Shading Language source, compiled at run time.
///
/// Shipping a .metal file would make every app that depends on this package
/// need Xcode's Metal Toolchain component installed just to build, which is a
/// support burden with no upside. Compiling from source costs one pass of a
/// few tens of milliseconds when the first filtered track starts, and nothing
/// after that.
///
/// The maths is kept deliberately in step with the GLSL in
/// OrbitBeautyShaders.kt: the two platforms have to produce the same face from
/// the same settings, so any change here belongs in both files.
static NSString *const kOrbitBeautyMetalSource = @R"METAL(
#include <metal_stdlib>
using namespace metal;

// Scalars first, then the float2s, so the two-component fields land on their
// eight byte boundary the same way in the Objective-C mirror of this struct.
struct OrbitBeautyUniforms {
  float smooth;
  float whiten;
  float rosy;
  float sharpen;
  float temperature;
  float glow;
  float contrast;
  float vibrance;
  float lowLight;
  float thinFace;
  float lipTint;
  float lipGloss;
  float eyeDefine;
  float eyeBrighten;
  float contour;
  float highlight;
  // Three scalars rather than a float3: a float3 aligns to sixteen bytes and
  // the Objective-C mirror would need padding nobody would remember to keep.
  float lipShadeR;
  float lipShadeG;
  float lipShadeB;
  float blushShadeR;
  float blushShadeG;
  float blushShadeB;
  float faceValid;
  float cheekRadius;
  float jawRadius;
  float eyeRadius;
  float faceCenterX;
  float aspect;
  float2 cheekLeft;
  float2 cheekRight;
  float2 jawLeft;
  float2 jawRight;
  float2 eyeLeft;
  float2 eyeRight;
  float2 lipCenter;
  // Half width across the mouth, then half height along the face.
  float2 lipRadius;
};

constant float3 kLuma = float3(0.299f, 0.587f, 0.114f);

// Rec. 601 video range, which is what the camera hands over as 420v/420f.
static inline float3 yuvToRgb(float y, float2 cbcr) {
  float yy = (y - 0.0625f) * 1.164f;
  float cb = cbcr.x - 0.5f;
  float cr = cbcr.y - 0.5f;
  return float3(
    yy + 1.596f * cr,
    yy - 0.392f * cb - 0.813f * cr,
    yy + 2.017f * cb);
}

static inline float3 rgbToYuv(float3 rgb) {
  float y  = 0.257f * rgb.r + 0.504f * rgb.g + 0.098f * rgb.b + 0.0625f;
  float cb = -0.148f * rgb.r - 0.291f * rgb.g + 0.439f * rgb.b + 0.5f;
  float cr = 0.439f * rgb.r - 0.368f * rgb.g - 0.071f * rgb.b + 0.5f;
  return float3(y, cb, cr);
}

// Chroma rather than RGB: it separates tone from brightness, so one range
// covers a face in shade and the same face in sun, pale skin and dark skin.
static inline float skinMask(float3 rgb) {
  float y  = dot(rgb, kLuma);
  float cb = (rgb.b - y) * 0.564f;
  float cr = (rgb.r - y) * 0.713f;

  float inCb = smoothstep(-0.22f, -0.14f, cb) * (1.0f - smoothstep(0.0f, 0.06f, cb));
  float inCr = smoothstep(0.01f, 0.05f, cr) * (1.0f - smoothstep(0.16f, 0.22f, cr));
  float inY  = smoothstep(0.06f, 0.16f, y) * (1.0f - smoothstep(0.94f, 1.0f, y));
  return clamp(inCb * inCr * inY, 0.0f, 1.0f);
}

static inline float saturationOf(float3 rgb) {
  return max(max(rgb.r, rgb.g), rgb.b) - min(min(rgb.r, rgb.g), rgb.b);
}

// UV to face space: both axes in fractions of the frame's width, so a radius
// taken from the face's own width covers the same distance vertically as it
// does horizontally whatever shape the frame is.
static inline float2 toFace(float2 v, float aspect) {
  return float2(v.x, v.y / max(aspect, 1e-4f));
}

// Soft round mask: flat through the middle, gone by radius. Every makeup pass
// is placed with one of these rather than with a hard region, because the edge
// of a brush stroke is the part a viewer would notice.
static inline float blob(float2 uv, float2 center, float radius, float aspect) {
  float r = length(toFace(uv - center, aspect)) / max(radius, 1e-4f);
  return 1.0f - smoothstep(0.45f, 1.0f, r);
}

// The same, along the segment a to b. Used for the nose bridge, which is a
// line rather than a spot.
static inline float ridge(float2 uv, float2 a, float2 b, float radius, float aspect) {
  float2 pa = toFace(uv - a, aspect);
  float2 ba = toFace(b - a, aspect);
  float t = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6f), 0.0f, 1.0f);
  float d = length(pa - ba * t) / max(radius, 1e-4f);
  return 1.0f - smoothstep(0.35f, 1.0f, d);
}

// How hard one jaw point pulls at this pixel. Zero at the edge of its reach
// and flat at the centre, so the warp has no boundary to see.
static inline float pull(float2 uv, float2 center, float radius, float aspect) {
  float2 d = (uv - center) * float2(aspect, 1.0f);
  float r = length(d) / max(radius, 1e-4f);
  if (r >= 1.0f) return 0.0f;
  float t = 1.0f - r;
  return t * t;
}

// Face slimming.
//
// Sampling outward from the jaw moves what is there inward, which narrows the
// silhouette. The direction is taken from the face axis rather than assumed,
// because a front camera hands over a mirrored frame and a fixed sign would
// widen the face on one of the two.
static inline float2 slim(float2 uv, constant OrbitBeautyUniforms& u) {
  if (u.faceValid < 0.5f || u.thinFace <= 0.0f) return uv;

  float amount = u.thinFace * u.jawRadius * 0.30f;
  float left = pull(uv, u.jawLeft, u.jawRadius, u.aspect) * sign(u.jawLeft.x - u.faceCenterX);
  float right = pull(uv, u.jawRight, u.jawRadius, u.aspect) * sign(u.jawRight.x - u.faceCenterX);
  return float2(uv.x + (left + right) * amount, uv.y);
}

kernel void orbit_nv12_to_rgba(
    texture2d<float, access::sample> lumaIn   [[texture(0)]],
    texture2d<float, access::sample> chromaIn [[texture(1)]],
    texture2d<float, access::write>  rgbaOut  [[texture(2)]],
    uint2 gid [[thread_position_in_grid]]) {
  if (gid.x >= rgbaOut.get_width() || gid.y >= rgbaOut.get_height()) return;

  constexpr sampler s(filter::linear, address::clamp_to_edge, coord::normalized);
  float2 uv = (float2(gid) + 0.5f) / float2(rgbaOut.get_width(), rgbaOut.get_height());

  float y = lumaIn.sample(s, uv).r;
  // The chroma plane is half size; sampling in normalised coordinates with a
  // linear filter gives the interpolation for free.
  float2 cbcr = chromaIn.sample(s, uv).rg;
  rgbaOut.write(float4(saturate(yuvToRgb(y, cbcr)), 1.0f), gid);
}

kernel void orbit_beauty(
    texture2d<float, access::sample> srcIn     [[texture(0)]],
    texture2d<float, access::sample> blurIn    [[texture(1)]],
    texture2d<float, access::write>  lumaOut   [[texture(2)]],
    texture2d<float, access::write>  chromaOut [[texture(3)]],
    constant OrbitBeautyUniforms& u            [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]) {
  const uint w = lumaOut.get_width();
  const uint h = lumaOut.get_height();
  if (gid.x >= w || gid.y >= h) return;

  constexpr sampler s(filter::linear, address::clamp_to_edge, coord::normalized);
  float2 uv = slim((float2(gid) + 0.5f) / float2(w, h), u);

  float3 src  = srcIn.sample(s, uv).rgb;
  float3 blur = blurIn.sample(s, uv).rgb;
  float skin  = skinMask(src);

  // Selective smoothing: only the low-amplitude part of the detail layer is
  // removed, so blemishes and noise go while eyes, lashes and lips stay. A
  // plain blur at this strength is what makes a filtered face look plastic.
  float3 detail = src - blur;
  float amp = max(max(abs(detail.r), abs(detail.g)), abs(detail.b));
  float low = 1.0f - smoothstep(0.045f, 0.16f, amp);
  float3 color = src - detail * (u.smooth * low * skin);

  // Detail restored off the skin mask, which is where the features are.
  color += detail * (u.sharpen * (1.0f - skin));

  // A gamma lift held to the dark end by a luma weight, so a face in a dim
  // room comes up while a lamp behind it keeps its highlights. Runs before the
  // skin lift: expose the picture first, flatter it second.
  if (u.lowLight > 0.0f) {
    float3 base = saturate(color);
    float3 lifted = pow(base, float3(1.0f / (1.0f + 0.9f * u.lowLight)));
    float shadow = 1.0f - smoothstep(0.25f, 0.75f, dot(base, kLuma));
    color = mix(color, lifted, shadow);
  }

  if (u.whiten > 0.0f) {
    // A gamma lift, not a linear add: shadows open while highlights stay put
    // instead of clipping to white.
    float wgt = u.whiten * skin;
    float3 lifted = pow(saturate(color), float3(1.0f - 0.45f * wgt));
    // Skin lifted without losing yellow turns sallow, so blue comes up
    // slightly faster than the rest.
    lifted.b = min(1.0f, lifted.b * (1.0f + 0.06f * wgt));
    lifted.r = min(1.0f, lifted.r * (1.0f - 0.01f * wgt));
    color = lifted;
  }

  // Makeup geometry, taken from distances between landmarks rather than from
  // the frame's axes, so a tilted head places the colour the same way an
  // upright one does.
  float2 eyeMid = (u.eyeLeft + u.eyeRight) * 0.5f;
  float2 axis = eyeMid - u.lipCenter;           // mouth to eyes: up the face
  float2 midLine = u.lipCenter + axis * 0.5f;   // nose height, on the centre line
  bool madeUp = u.faceValid > 0.5f;

  // Outward from the centre line through the cheek is the hollow under the
  // cheekbone, which is where a contour brush goes. Multiplied rather than laid
  // on top, so it deepens the tone it finds instead of greying it, and warm
  // rather than neutral, because a grey shadow on skin reads as dirt.
  if (madeUp && u.contour > 0.0f) {
    float2 cl = u.cheekLeft + (u.cheekLeft - midLine) * 0.40f;
    float2 cr = u.cheekRight + (u.cheekRight - midLine) * 0.40f;
    float w = max(blob(uv, cl, u.cheekRadius * 0.80f, u.aspect),
                  blob(uv, cr, u.cheekRadius * 0.80f, u.aspect));
    color *= mix(float3(1.0f), float3(0.80f, 0.70f, 0.66f), u.contour * w * skin * 0.85f);
  }

  if (u.rosy > 0.0f) {
    float placement = 1.0f;
    if (madeUp) {
      placement = max(blob(uv, u.cheekLeft, u.cheekRadius, u.aspect),
                      blob(uv, u.cheekRight, u.cheekRadius, u.aspect));
    }
    float amount = u.rosy * skin * placement * 0.35f;
    float3 blush = float3(u.blushShadeR, u.blushShadeG, u.blushShadeB);
    // Screen rather than mix, so the colour sits on the skin instead of
    // replacing it and washing out the tone underneath.
    color = 1.0f - (1.0f - color) * (1.0f - blush * amount);
  }

  if (madeUp && u.highlight > 0.0f) {
    float2 hl = mix(u.cheekLeft, u.eyeLeft, 0.45f);
    float2 hr = mix(u.cheekRight, u.eyeRight, 0.45f);
    float w = max(blob(uv, hl, u.cheekRadius * 0.55f, u.aspect),
                  blob(uv, hr, u.cheekRadius * 0.55f, u.aspect));
    // And down the nose bridge, from between the eyes to the tip.
    w = max(w, ridge(uv, eyeMid - axis * 0.05f, u.lipCenter + axis * 0.45f,
                     u.eyeRadius * 0.40f, u.aspect));
    color = 1.0f - (1.0f - color) *
                       (1.0f - float3(1.0f, 0.98f, 0.94f) * (u.highlight * w * skin * 0.28f));
  }

  if (madeUp && (u.lipTint > 0.0f || u.lipGloss > 0.0f)) {
    // An ellipse the face orients: its axis comes from the landmarks, so the
    // mouth stays covered when the head tilts.
    float2 axisFace = toFace(axis, u.aspect);
    float2 up = axisFace / max(length(axisFace), 1e-4f);
    float2 across = float2(-up.y, up.x);
    float2 d = toFace(uv - u.lipCenter, u.aspect);
    float r = length(float2(dot(d, across) / max(u.lipRadius.x, 1e-4f),
                            dot(d, up) / max(u.lipRadius.y, 1e-4f)));
    float region = 1.0f - smoothstep(0.70f, 1.0f, r);
    if (region > 0.0f) {
      float3 base = saturate(color);
      float lum = dot(base, kLuma);
      // Teeth are the bright, colourless part of a mouth. Colour laid over
      // them is the tell that gives a cheap lipstick filter away.
      float teeth = smoothstep(0.55f, 0.78f, lum) *
                    (1.0f - smoothstep(0.10f, 0.22f, saturationOf(base)));
      float lips = region * (1.0f - teeth);
      // The shade supplies the colour, the frame keeps its own light: lip
      // texture, the shadow at the lip line and the highlight on it all
      // survive, which a flat fill destroys.
      float3 shade = float3(u.lipShadeR, u.lipShadeG, u.lipShadeB);
      float3 tinted = saturate(shade * (0.30f + 1.05f * lum));
      color = mix(color, tinted, u.lipTint * lips * 0.92f);
      if (u.lipGloss > 0.0f) {
        // Sheen only where the lip already catches light, so it moves with the
        // mouth instead of sitting on top of it.
        float sheen = pow(saturate(lum * 1.2f), 5.0f) * lips * u.lipGloss * 0.55f;
        color = 1.0f - (1.0f - color) * (1.0f - float3(sheen));
      }
    }
  }

  if (madeUp && (u.eyeDefine > 0.0f || u.eyeBrighten > 0.0f)) {
    float eyes = max(blob(uv, u.eyeLeft, u.eyeRadius, u.aspect),
                     blob(uv, u.eyeRight, u.eyeRadius, u.aspect));
    // Neither platform's detector hands over brow points, so the brow is a
    // band a fixed fraction of the eye-to-mouth axis above the eye. That is
    // stable across faces and identical on both platforms, which matters more
    // here than the last few pixels of accuracy.
    float brows = max(blob(uv, u.eyeLeft + axis * 0.18f, u.eyeRadius * 0.85f, u.aspect),
                      blob(uv, u.eyeRight + axis * 0.18f, u.eyeRadius * 0.85f, u.aspect));
    float3 base = saturate(color);
    float lum = dot(base, kLuma);

    if (u.eyeDefine > 0.0f) {
      // Only what is already dark, and not skin: lashes, liner, brows and the
      // rim of the iris. The lid between them keeps its brightness, so this
      // defines the eye rather than smudging shadow around it.
      float dark = 1.0f - smoothstep(0.10f, 0.52f, lum);
      color *= 1.0f - u.eyeDefine * max(eyes, brows) * dark * (1.0f - skin * 0.80f) * 0.55f;
    }

    if (u.eyeBrighten > 0.0f) {
      // The white of the eye: bright and colourless. Lifting it and pulling
      // the red out of it is what makes a tired face read as rested.
      float white = smoothstep(0.30f, 0.62f, lum) *
                    (1.0f - smoothstep(0.12f, 0.28f, saturationOf(base)));
      float3 lifted = min(mix(color, float3(lum), 0.55f) * 1.18f + 0.03f, float3(1.0f));
      color = mix(color, lifted, u.eyeBrighten * eyes * white);
    }
  }

  // The blur is already the low frequency copy of the frame, so its highlights
  // are a bloom for free. Screened on top, that is the soft box look.
  if (u.glow > 0.0f) {
    float3 bright = max(blur - 0.62f, 0.0f) * 2.63f;
    color = 1.0f - (1.0f - color) * (1.0f - bright * (u.glow * 0.55f));
  }

  // Kept small deliberately. Whatever this produces the encoder has to carry,
  // and crushed blacks spend bitrate on detail nobody sees.
  if (u.contrast > 0.0f) {
    color = (color - 0.5f) * (1.0f + u.contrast * 0.6f) + 0.5f;
  }

  // Saturation pushed hardest where there is least, and held back on skin.
  // That puts the colour into lips, eyes and clothing rather than turning the
  // face ruddy, which is what a flat saturation control does.
  if (u.vibrance > 0.0f) {
    float3 base = saturate(color);
    float lum = dot(base, kLuma);
    float sat = max(max(base.r, base.g), base.b) - min(min(base.r, base.g), base.b);
    float boost = u.vibrance * (1.0f - sat) * (1.0f - skin * 0.75f);
    color = mix(float3(lum), base, 1.0f + boost * 1.2f);
  }

  if (u.temperature != 0.0f) {
    float t = u.temperature * 0.08f;
    color.r = saturate(color.r + t);
    color.b = saturate(color.b - t);
  }

  float3 yuv = rgbToYuv(saturate(color));
  lumaOut.write(float4(yuv.x, 0, 0, 1), gid);

  // One chroma sample covers a 2x2 luma block, so only the top-left thread of
  // each block writes it. Averaging the block would be more correct and is not
  // worth a second pass; the encoder resamples chroma again anyway.
  if ((gid.x & 1u) == 0u && (gid.y & 1u) == 0u) {
    chromaOut.write(float4(yuv.y, yuv.z, 0, 1), uint2(gid.x >> 1, gid.y >> 1));
  }
}
)METAL";

#endif /* OrbitBeautyShaders_h */
