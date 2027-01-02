import 'package:flutter/foundation.dart';

import 'orbit_beauty_makeup.dart';

/// Named looks, in the order a picker should show them.
///
/// Each resolves to a full [OrbitBeautySettings]. The presets are the starting
/// point, not the limit: [OrbitBeautySettings.copyWith] keeps every knob
/// reachable, which is how a host tunes smoothing or slimming on top of a look
/// without leaving it.
///
/// The last five are the makeup pack. They paint lips, eyes, contour and
/// highlight from face landmarks, so unlike the grades above them they need a
/// tracked face to show anything — see [OrbitBeautyProfile.isMakeup].
enum OrbitBeautyProfile {
  /// No GPU pass at all. The camera frame is forwarded untouched.
  off('Off'),

  /// Barely there. Reads as a good camera rather than a filter, which is what
  /// most calls want and what a long stream can sit behind.
  natural('Natural'),

  /// Soft skin with a gentle bloom in the highlights. The flattering,
  /// slightly dreamy look, kept short of hazy.
  softGlow('Soft Glow'),

  /// Colour on the cheeks, placed by landmarks when a face is found.
  pinkBlush('Pink Blush'),

  /// Fair and cool, for daylight and white LED rooms where warm skin reads
  /// orange.
  coolWhite('Cool White'),

  /// Warm and golden, for evening and tungsten rooms.
  warmGold('Warm Gold'),

  /// Detail and contrast with smoothing pulled right back. Suits hosts who
  /// want to look sharp rather than soft — usually, though not only, men.
  clearHd('Clear HD'),

  /// Whitening as the main event, capped well below where skin goes flat.
  fairSoft('Fair Soft'),

  /// Lifts shadows for a dim room, leaning on the smoothing pass to hold back
  /// the sensor noise that comes up with them.
  nightLive('Night Live'),

  /// Saturation pushed on lips, eyes and clothing while skin is held back, so
  /// the picture has punch without the face going ruddy.
  vibrant('Vibrant'),

  /// Everyday makeup: a nude lip, a little cheek colour, eyes lifted, and
  /// shaping light enough that nobody looks for it.
  softMakeup('Soft Makeup'),

  /// The full face. Bold lip, defined eyes, contour and highlight — the look
  /// for a host on camera all evening.
  glamMakeup('Glam Makeup'),

  /// Fair, dewy and lit from the cheekbones, with a deep pink lip. Built for
  /// event streams where the room is bright and the skin should read soft.
  bridalGlow('Bridal Glow'),

  /// Wet-look skin: heavy softening, strong bloom and highlight, glossy lip,
  /// no contour. Flatters most on a front camera held close.
  glassSkin('Glass Skin'),

  /// Makeup that survives a dim room. Shadows come up first, then a deep lip
  /// and heavy eye definition, which is what stops a low-light face going
  /// flat.
  nightGlam('Night Glam');

  const OrbitBeautyProfile(this.label);

  /// Display name, so a picker does not need its own switch.
  final String label;

  /// Whether this look paints makeup from landmarks.
  ///
  /// Worth showing in a UI: these looks fade out when tracking is lost, and
  /// they cost the face detector, so a picker may want them in their own row.
  bool get isMakeup => switch (this) {
        softMakeup ||
        glamMakeup ||
        bridalGlow ||
        glassSkin ||
        nightGlam =>
          true,
        _ => false,
      };
}

/// Every tunable the GPU pipeline reads, plus the guard rails around them.
///
/// All strengths are 0..1 and are clamped in [effective], so a caller cannot
/// push the filter into the plastic, blown-out look that makes beauty filters
/// obvious.
@immutable
class OrbitBeautySettings {
  const OrbitBeautySettings({
    this.profile = OrbitBeautyProfile.natural,
    this.smooth = 0.30,
    this.whiten = 0.10,
    this.rosy = 0.04,
    this.sharpen = 0.22,
    this.temperature = 0.0,
    this.glow = 0.0,
    this.contrast = 0.05,
    this.vibrance = 0.05,
    this.lowLight = 0.0,
    this.thinFace = 0.0,
    this.lipTint = 0.0,
    this.lipGloss = 0.0,
    this.eyeDefine = 0.0,
    this.eyeBrighten = 0.0,
    this.contour = 0.0,
    this.highlight = 0.0,
    this.blemish = 0.26,
    this.darkFactor = 0.70,
    this.blurRadius = 1.5,
    this.lipShade = OrbitMakeupShade.rose,
    this.blushShade = OrbitMakeupShade.softPink,
    this.frameBudgetMillis = 12,
  });

  /// Resolves a preset.
  ///
  /// The grades are deliberately below what [effective] allows. A default that
  /// flatters everyone is worth more than one that flatters a demo, and the
  /// sliders are there for hosts who want more. The makeup looks are the
  /// exception: makeup nobody can see is not makeup, so those are tuned to
  /// read on a phone screen at streaming bitrates.
  ///
  /// [thinFace] is zero everywhere on purpose. Slimming needs a detected face
  /// and it is the one effect viewers notice when it is wrong, so it is opt-in
  /// rather than part of a look.
  factory OrbitBeautySettings.of(OrbitBeautyProfile profile) {
    switch (profile) {
      case OrbitBeautyProfile.off:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.off,
          smooth: 0,
          whiten: 0,
          rosy: 0,
          sharpen: 0,
          contrast: 0,
          vibrance: 0,
        );
      case OrbitBeautyProfile.natural:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.natural,
          smooth: 0.38,
          whiten: 0.14,
          rosy: 0.06,
          sharpen: 0.28,
          contrast: 0.08,
          vibrance: 0.08,
          glow: 0.06,
        );
      case OrbitBeautyProfile.softGlow:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.softGlow,
          smooth: 0.58,
          whiten: 0.24,
          rosy: 0.12,
          // Detail is pulled back with the glow: putting edges back on top of a
          // bloom fights it and reads as a halo.
          sharpen: 0.16,
          temperature: 0.08,
          glow: 0.40,
          contrast: 0.02,
          vibrance: 0.10,
        );
      case OrbitBeautyProfile.pinkBlush:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.pinkBlush,
          smooth: 0.46,
          whiten: 0.20,
          rosy: 0.48,
          sharpen: 0.22,
          temperature: 0.12,
          glow: 0.14,
          contrast: 0.05,
          vibrance: 0.12,
        );
      case OrbitBeautyProfile.coolWhite:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.coolWhite,
          smooth: 0.48,
          whiten: 0.42,
          rosy: 0.06,
          sharpen: 0.24,
          temperature: -0.22,
          glow: 0.14,
          contrast: 0.08,
          vibrance: 0.08,
        );
      case OrbitBeautyProfile.warmGold:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.warmGold,
          smooth: 0.46,
          whiten: 0.20,
          rosy: 0.18,
          sharpen: 0.20,
          temperature: 0.36,
          glow: 0.20,
          contrast: 0.09,
          vibrance: 0.16,
          blushShade: OrbitMakeupShade.apricot,
        );
      case OrbitBeautyProfile.clearHd:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.clearHd,
          // Enough to take off shine and blemishes, not enough to soften a
          // beard or stubble into a smudge.
          smooth: 0.22,
          whiten: 0.08,
          rosy: 0.02,
          sharpen: 0.58,
          contrast: 0.30,
          vibrance: 0.12,
          glow: 0.04,
        );
      case OrbitBeautyProfile.fairSoft:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.fairSoft,
          smooth: 0.50,
          whiten: 0.52,
          rosy: 0.12,
          sharpen: 0.20,
          temperature: 0.05,
          glow: 0.14,
          contrast: 0.05,
          vibrance: 0.05,
        );
      case OrbitBeautyProfile.nightLive:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.nightLive,
          // Lifting shadows lifts the noise in them too, so this look leans on
          // the smoothing pass harder than its brightness alone would need.
          smooth: 0.55,
          whiten: 0.20,
          rosy: 0.08,
          sharpen: 0.22,
          temperature: 0.06,
          glow: 0.12,
          contrast: 0.12,
          vibrance: 0.14,
          lowLight: 0.58,
        );
      case OrbitBeautyProfile.vibrant:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.vibrant,
          smooth: 0.36,
          whiten: 0.14,
          rosy: 0.12,
          sharpen: 0.38,
          temperature: 0.05,
          glow: 0.08,
          contrast: 0.20,
          vibrance: 0.48,
        );
      case OrbitBeautyProfile.softMakeup:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.softMakeup,
          smooth: 0.45,
          whiten: 0.20,
          rosy: 0.24,
          sharpen: 0.20,
          temperature: 0.05,
          glow: 0.12,
          contrast: 0.05,
          vibrance: 0.08,
          lipTint: 0.38,
          lipGloss: 0.18,
          eyeDefine: 0.24,
          eyeBrighten: 0.26,
          contour: 0.18,
          highlight: 0.22,
          lipShade: OrbitMakeupShade.nude,
          blushShade: OrbitMakeupShade.softPink,
        );
      case OrbitBeautyProfile.glamMakeup:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.glamMakeup,
          smooth: 0.55,
          whiten: 0.26,
          rosy: 0.40,
          // Held back: the eye and lip passes add their own local contrast,
          // and sharpening on top of them turns lash lines into a fringe.
          sharpen: 0.18,
          temperature: 0.04,
          glow: 0.20,
          contrast: 0.10,
          vibrance: 0.18,
          lipTint: 0.80,
          lipGloss: 0.45,
          eyeDefine: 0.55,
          eyeBrighten: 0.45,
          contour: 0.40,
          highlight: 0.45,
          lipShade: OrbitMakeupShade.ruby,
          blushShade: OrbitMakeupShade.warmRose,
        );
      case OrbitBeautyProfile.bridalGlow:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.bridalGlow,
          smooth: 0.60,
          whiten: 0.42,
          rosy: 0.30,
          sharpen: 0.14,
          temperature: 0.08,
          glow: 0.35,
          contrast: 0.04,
          vibrance: 0.12,
          lipTint: 0.58,
          lipGloss: 0.35,
          eyeDefine: 0.36,
          eyeBrighten: 0.40,
          contour: 0.24,
          highlight: 0.55,
          lipShade: OrbitMakeupShade.berry,
          blushShade: OrbitMakeupShade.warmRose,
        );
      case OrbitBeautyProfile.glassSkin:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.glassSkin,
          smooth: 0.65,
          whiten: 0.30,
          rosy: 0.18,
          sharpen: 0.12,
          glow: 0.45,
          contrast: 0.0,
          vibrance: 0.10,
          lipTint: 0.32,
          lipGloss: 0.60,
          eyeDefine: 0.16,
          eyeBrighten: 0.30,
          // Dewy skin and a contour shadow are opposite ideas; shaping here
          // would only fight the bloom.
          contour: 0.0,
          highlight: 0.50,
          lipShade: OrbitMakeupShade.coral,
          blushShade: OrbitMakeupShade.peach,
        );
      case OrbitBeautyProfile.nightGlam:
        return const OrbitBeautySettings(
          profile: OrbitBeautyProfile.nightGlam,
          smooth: 0.50,
          whiten: 0.20,
          rosy: 0.28,
          sharpen: 0.20,
          temperature: 0.06,
          glow: 0.16,
          contrast: 0.12,
          vibrance: 0.18,
          lowLight: 0.55,
          lipTint: 0.70,
          lipGloss: 0.40,
          eyeDefine: 0.50,
          eyeBrighten: 0.40,
          contour: 0.30,
          highlight: 0.30,
          // Red goes brown once the shadow lift has been through it; a cool
          // deep shade keeps its colour in a dim room.
          lipShade: OrbitMakeupShade.plum,
          blushShade: OrbitMakeupShade.warmRose,
        );
    }
  }

  final OrbitBeautyProfile profile;

  /// Skin softening. Edge-aware, so it removes blemishes without erasing the
  /// pore texture that keeps a face looking like a face.
  final double smooth;

  /// Brightness lift on skin only, with the yellow cast pulled down.
  final double whiten;

  /// Colour added to the cheeks. Placed by landmarks when a face is found,
  /// and spread across the skin mask when one is not. [blushShade] picks the
  /// colour.
  final double rosy;

  /// Detail put back after smoothing, weighted to eyes, brows and lips.
  final double sharpen;

  /// White balance, -1 cool to +1 warm.
  final double temperature;

  /// Bloom in the highlights. Bright areas bleed into their surroundings, the
  /// soft-box effect, which flatters skin and hides texture the smoothing
  /// pass left behind.
  final double glow;

  /// Contrast around mid grey. Small numbers only: the encoder has to carry
  /// whatever this produces, and crushed blacks cost bitrate for nothing.
  final double contrast;

  /// Saturation, weighted away from skin so lips, eyes and clothing gain
  /// colour while the face does not turn ruddy.
  final double vibrance;

  /// Shadow lift for a dim room. Raises the bottom of the range without
  /// touching highlights, so a backlit face comes up and a lamp behind it does
  /// not blow out.
  final double lowLight;

  /// Face slimming. Pulls the jaw line in toward the centre of the face using
  /// the detected landmarks; does nothing while no face is found, so it fades
  /// out rather than warping the background when tracking drops.
  final double thinFace;

  /// Lipstick, in [lipShade]. Replaces the colour of the mouth while keeping
  /// the frame's own light and shade, so lip texture and the highlight on it
  /// survive. Teeth are excluded by their brightness, which is what keeps this
  /// from looking painted on. Needs a tracked face.
  final double lipTint;

  /// Sheen on the lips, placed where they already catch the light. Reads as
  /// gloss rather than as a fixed blob because it follows the frame.
  final double lipGloss;

  /// Lashes, liner and brows deepened. Only pixels that are already dark are
  /// touched, so this defines the eye instead of smudging shadow around it.
  final double eyeDefine;

  /// The white of the eye lifted and de-reddened, and the iris brought up with
  /// it. The single effect that most makes a tired face read as rested.
  final double eyeBrighten;

  /// Shading in the hollow under the cheekbone, warm rather than grey. Reads
  /// as bone structure; overdone it reads as dirt, hence the low cap.
  final double contour;

  /// Sheen on the cheekbones and down the nose bridge. The other half of
  /// contouring: shape comes from the two together.
  final double highlight;
  final double blemish;
  final double darkFactor;
  final double blurRadius;

  /// The lipstick colour [lipTint] applies.
  final OrbitMakeupShade lipShade;

  /// Cheek colour for [rosy]. Screened onto skin, so light shades work and
  /// saturated ones read as sunburn.
  final OrbitMakeupShade blushShade;

  /// Per-frame GPU budget. Frames that would overrun it are passed through
  /// untouched rather than delayed, so the call keeps its frame rate under
  /// thermal throttling.
  final int frameBudgetMillis;

  /// Whether anything would actually be drawn.
  bool get isActive =>
      profile != OrbitBeautyProfile.off &&
      (smooth > 0 ||
          whiten > 0 ||
          rosy > 0 ||
          sharpen > 0 ||
          temperature != 0 ||
          glow > 0 ||
          contrast > 0 ||
          vibrance > 0 ||
          lowLight > 0 ||
          thinFace > 0 ||
          hasMakeup);

  /// Whether any landmark-placed makeup is on.
  ///
  /// These effects are the reason the face detector runs, and they do nothing
  /// while no face is tracked, so a UI can use this to explain why a look went
  /// quiet when the host turned away.
  bool get hasMakeup =>
      lipTint > 0 ||
      lipGloss > 0 ||
      eyeDefine > 0 ||
      eyeBrighten > 0 ||
      contour > 0 ||
      highlight > 0;

  /// Whether the look needs a tracked face to land where it should.
  /// Whether this look needs a tracked face for landmark makeup / slim.
  /// Rosy blush alone does **not** — it falls back to the skin-wide mask so
  /// Soft Glow / Pink Blush do not pay for ML Kit / Vision every frame.
  bool get needsFace => hasMakeup || thinFace > 0;

  /// The clamped values the native side receives.
  ///
  /// The caps are not arbitrary. [smooth] and [whiten] stop below 1.0 because
  /// an edge-aware blur still flattens a face at full strength and the lift
  /// greys out dark skin, neither of which is recoverable downstream.
  /// [thinFace] stops well short because past roughly half strength the warp
  /// starts bending whatever is behind the jaw along with it. [contour] is the
  /// tightest of the makeup knobs: a shadow that deep stops reading as bone
  /// structure and starts reading as a smudge.
  OrbitBeautySettings get effective => OrbitBeautySettings(
        profile: profile,
        smooth: _clamp(smooth, 1.0),
        whiten: _clamp(whiten, 0.90),
        rosy: _clamp(rosy, 0.80),
        sharpen: _clamp(sharpen, 1.0),
        temperature: temperature.clamp(-1.0, 1.0).toDouble(),
        glow: _clamp(glow, 0.70),
        contrast: _clamp(contrast, 0.50),
        vibrance: _clamp(vibrance, 0.70),
        lowLight: _clamp(lowLight, 0.80),
        thinFace: _clamp(thinFace, 0.60),
        lipTint: _clamp(lipTint, 0.90),
        lipGloss: _clamp(lipGloss, 0.80),
        eyeDefine: _clamp(eyeDefine, 0.70),
        eyeBrighten: _clamp(eyeBrighten, 0.70),
        contour: _clamp(contour, 0.60),
        highlight: _clamp(highlight, 0.70),
        blemish: blemish.clamp(0.16, 0.40).toDouble(),
        darkFactor: darkFactor.clamp(0.40, 1.0).toDouble(),
        blurRadius: blurRadius.clamp(0.5, 3.0).toDouble(),
        lipShade: lipShade,
        blushShade: blushShade,
        frameBudgetMillis: frameBudgetMillis.clamp(4, 33),
      );

  static double _clamp(double v, double max) => v.clamp(0.0, max).toDouble();

  OrbitBeautySettings copyWith({
    OrbitBeautyProfile? profile,
    double? smooth,
    double? whiten,
    double? rosy,
    double? sharpen,
    double? temperature,
    double? glow,
    double? contrast,
    double? vibrance,
    double? lowLight,
    double? thinFace,
    double? lipTint,
    double? lipGloss,
    double? eyeDefine,
    double? eyeBrighten,
    double? contour,
    double? highlight,
    double? blemish,
    double? darkFactor,
    double? blurRadius,
    OrbitMakeupShade? lipShade,
    OrbitMakeupShade? blushShade,
    int? frameBudgetMillis,
  }) =>
      OrbitBeautySettings(
        profile: profile ?? this.profile,
        smooth: smooth ?? this.smooth,
        whiten: whiten ?? this.whiten,
        rosy: rosy ?? this.rosy,
        sharpen: sharpen ?? this.sharpen,
        temperature: temperature ?? this.temperature,
        glow: glow ?? this.glow,
        contrast: contrast ?? this.contrast,
        vibrance: vibrance ?? this.vibrance,
        lowLight: lowLight ?? this.lowLight,
        thinFace: thinFace ?? this.thinFace,
        lipTint: lipTint ?? this.lipTint,
        lipGloss: lipGloss ?? this.lipGloss,
        eyeDefine: eyeDefine ?? this.eyeDefine,
        eyeBrighten: eyeBrighten ?? this.eyeBrighten,
        contour: contour ?? this.contour,
        highlight: highlight ?? this.highlight,
        blemish: blemish ?? this.blemish,
        darkFactor: darkFactor ?? this.darkFactor,
        blurRadius: blurRadius ?? this.blurRadius,
        lipShade: lipShade ?? this.lipShade,
        blushShade: blushShade ?? this.blushShade,
        frameBudgetMillis: frameBudgetMillis ?? this.frameBudgetMillis,
      );

  Map<String, dynamic> toMap() {
    final e = effective;
    return {
      'profile': e.profile.name,
      'smooth': e.smooth,
      'whiten': e.whiten,
      'rosy': e.rosy,
      'sharpen': e.sharpen,
      'temperature': e.temperature,
      'glow': e.glow,
      'contrast': e.contrast,
      'vibrance': e.vibrance,
      'lowLight': e.lowLight,
      'thinFace': e.thinFace,
      'lipTint': e.lipTint,
      'lipGloss': e.lipGloss,
      'eyeDefine': e.eyeDefine,
      'eyeBrighten': e.eyeBrighten,
      'contour': e.contour,
      'highlight': e.highlight,
      'blemish': e.blemish,
      'darkFactor': e.darkFactor,
      'blurRadius': e.blurRadius,
      ...e.lipShade.toMap('lipShade'),
      ...e.blushShade.toMap('blushShade'),
      'frameBudgetMillis': e.frameBudgetMillis,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrbitBeautySettings &&
          other.profile == profile &&
          other.smooth == smooth &&
          other.whiten == whiten &&
          other.rosy == rosy &&
          other.sharpen == sharpen &&
          other.temperature == temperature &&
          other.glow == glow &&
          other.contrast == contrast &&
          other.vibrance == vibrance &&
          other.lowLight == lowLight &&
          other.thinFace == thinFace &&
          other.lipTint == lipTint &&
          other.lipGloss == lipGloss &&
          other.eyeDefine == eyeDefine &&
          other.eyeBrighten == eyeBrighten &&
          other.contour == contour &&
          other.highlight == highlight &&
          other.lipShade == lipShade &&
          other.blushShade == blushShade &&
          other.frameBudgetMillis == frameBudgetMillis;

  @override
  int get hashCode => Object.hashAll([
        profile,
        smooth,
        whiten,
        rosy,
        sharpen,
        temperature,
        glow,
        contrast,
        vibrance,
        lowLight,
        thinFace,
        lipTint,
        lipGloss,
        eyeDefine,
        eyeBrighten,
        contour,
        highlight,
        lipShade,
        blushShade,
        frameBudgetMillis,
      ]);

  @override
  String toString() => 'OrbitBeautySettings(${profile.name}, '
      'smooth: $smooth, whiten: $whiten, rosy: $rosy, '
      'sharpen: $sharpen, temp: $temperature, glow: $glow, '
      'contrast: $contrast, vibrance: $vibrance, lowLight: $lowLight, '
      'thinFace: $thinFace, lipTint: $lipTint (${lipShade.label}), '
      'lipGloss: $lipGloss, eyeDefine: $eyeDefine, '
      'eyeBrighten: $eyeBrighten, contour: $contour, '
      'highlight: $highlight, blush: ${blushShade.label}, '
      'budget: ${frameBudgetMillis}ms)';
}
