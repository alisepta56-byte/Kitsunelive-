import 'package:flutter/foundation.dart';

/// A makeup colour, as the shaders want it: linear 0..1 components, no
/// platform type.
///
/// `dart:ui`'s `Color` is deliberately not used. This value travels over a
/// method channel into GLSL and Metal, where it is three floats either way,
/// and keeping it that way means the tests can run on the Dart VM without a
/// binding.
///
/// Two shades with the same components are equal whatever they are called, so
/// a look does not stop matching itself because the colour it holds was built
/// from a hex value instead of picked from the named set.
@immutable
class OrbitMakeupShade {
  const OrbitMakeupShade({
    required this.label,
    required this.red,
    required this.green,
    required this.blue,
  });

  /// From a `0xRRGGBB` literal, so a brand palette can be dropped in as it is
  /// written in the design.
  factory OrbitMakeupShade.hex(int rgb, {String label = 'Custom'}) =>
      OrbitMakeupShade(
        label: label,
        red: ((rgb >> 16) & 0xFF) / 255,
        green: ((rgb >> 8) & 0xFF) / 255,
        blue: (rgb & 0xFF) / 255,
      );

  /// Display name, so a swatch picker does not need its own table.
  final String label;

  final double red;
  final double green;
  final double blue;

  // --- lips ---------------------------------------------------------------
  // Lip colour is applied as a colour replacement that keeps the frame's own
  // luminance, so these are the *hue* of a lipstick rather than how dark it
  // will land. Depth comes from `lipTint`.

  /// Barely-there brown pink. The one that reads as "no makeup" makeup.
  static const nude = OrbitMakeupShade(
    label: 'Nude',
    red: 0.80,
    green: 0.52,
    blue: 0.48,
  );

  /// Cool pink. The safe daytime lip on most skin tones.
  static const rose = OrbitMakeupShade(
    label: 'Rose',
    red: 0.88,
    green: 0.38,
    blue: 0.45,
  );

  /// Warm orange pink, for a light, fresh look.
  static const peach = OrbitMakeupShade(
    label: 'Peach',
    red: 0.98,
    green: 0.55,
    blue: 0.45,
  );

  /// Bright orange red. Reads well under warm room light.
  static const coral = OrbitMakeupShade(
    label: 'Coral',
    red: 0.96,
    green: 0.42,
    blue: 0.38,
  );

  /// True red. The stage lip: strongest on camera, least forgiving of a
  /// mistracked mouth.
  static const ruby = OrbitMakeupShade(
    label: 'Ruby',
    red: 0.78,
    green: 0.10,
    blue: 0.18,
  );

  /// Muted brick red, the matte version of [ruby].
  static const brick = OrbitMakeupShade(
    label: 'Brick',
    red: 0.66,
    green: 0.20,
    blue: 0.16,
  );

  /// Deep pink red. The bridal and evening lip.
  static const berry = OrbitMakeupShade(
    label: 'Berry',
    red: 0.62,
    green: 0.12,
    blue: 0.28,
  );

  /// Dark cool red. Holds its colour in a dim room where red goes brown.
  static const plum = OrbitMakeupShade(
    label: 'Plum',
    red: 0.48,
    green: 0.12,
    blue: 0.30,
  );

  /// Dusty pink brown, between [nude] and [rose].
  static const mauve = OrbitMakeupShade(
    label: 'Mauve',
    red: 0.66,
    green: 0.38,
    blue: 0.48,
  );

  // --- cheeks -------------------------------------------------------------
  // Blush is screened onto the skin rather than replacing it, so these are
  // light on purpose: a saturated colour screened over a cheek does not read
  // as blush, it reads as sunburn.

  /// The default blush. Light cool pink.
  static const softPink = OrbitMakeupShade(
    label: 'Soft Pink',
    red: 1.00,
    green: 0.62,
    blue: 0.68,
  );

  /// Warm blush, for tungsten rooms and gold looks.
  static const apricot = OrbitMakeupShade(
    label: 'Apricot',
    red: 1.00,
    green: 0.70,
    blue: 0.55,
  );

  /// Deeper cheek colour, still light enough to screen.
  static const warmRose = OrbitMakeupShade(
    label: 'Warm Rose',
    red: 0.98,
    green: 0.55,
    blue: 0.62,
  );

  /// The lip shades, in the order a swatch row should show them.
  static const lipShades = <OrbitMakeupShade>[
    nude,
    rose,
    peach,
    coral,
    mauve,
    brick,
    ruby,
    berry,
    plum,
  ];

  /// The cheek shades, in the order a swatch row should show them.
  static const blushShades = <OrbitMakeupShade>[
    softPink,
    apricot,
    warmRose,
    peach,
  ];

  /// Clamped components, which is what [toMap] ships. A shade built from a
  /// wide-gamut design token cannot push the shader out of range.
  Map<String, double> toMap(String prefix) => {
        '${prefix}R': red.clamp(0.0, 1.0).toDouble(),
        '${prefix}G': green.clamp(0.0, 1.0).toDouble(),
        '${prefix}B': blue.clamp(0.0, 1.0).toDouble(),
      };

  OrbitMakeupShade copyWith({
    String? label,
    double? red,
    double? green,
    double? blue,
  }) =>
      OrbitMakeupShade(
        label: label ?? this.label,
        red: red ?? this.red,
        green: green ?? this.green,
        blue: blue ?? this.blue,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrbitMakeupShade &&
          other.red == red &&
          other.green == green &&
          other.blue == blue;

  @override
  int get hashCode => Object.hash(red, green, blue);

  @override
  String toString() => 'OrbitMakeupShade($label, '
      '${red.toStringAsFixed(2)}, '
      '${green.toStringAsFixed(2)}, '
      '${blue.toStringAsFixed(2)})';
}
