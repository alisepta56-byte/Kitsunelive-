# Orbit Beauty (Flutter)

Face-aware GPU camera filters for LiveKit and `flutter_webrtc`. Fifteen
host-ready looks — smoothing, whitening, glow, colour grading, face slimming
and a full makeup pack of lips, eyes, blush, contour and highlight — that run
on the capture path, so the local preview and every remote viewer see the same
picture.

Separate from `orbit_voice` on purpose: a voice-only app should not carry a GPU
video pipeline it never runs.

## Install

```yaml
dependencies:
  orbit_beauty: ^0.3.1
```

No native toolchain, no build step, no asset copying. The Metal shaders are
compiled at run time, so apps do **not** need Xcode's Metal Toolchain component
installed to build.

## Usage

```dart
import 'package:orbit_beauty/orbit_beauty.dart';

final options = await OrbitBeauty.cameraOptions(
  OrbitBeautySettings.of(OrbitBeautyProfile.natural),
);
final track = await LocalVideoTrack.createCameraTrack(options);
```

On a device without a working GPU pipeline `cameraOptions` returns plain
options, so the same call site works everywhere.

### Looks

Fifteen presets, in the order a picker should show them. Each carries a `label`
for the UI, so app code does not need its own switch.

| Profile | For |
| --- | --- |
| `off` | No GPU pass at all. |
| `natural` | Reads as a good camera, not a filter. The default. |
| `softGlow` | Soft skin with a gentle bloom. |
| `pinkBlush` | Colour on the cheeks, placed by landmarks. |
| `coolWhite` | Fair and cool — daylight and white LED rooms. |
| `warmGold` | Warm and golden — evening and tungsten rooms. |
| `clearHd` | Detail and contrast, smoothing pulled right back. |
| `fairSoft` | Whitening as the main event, still short of flat. |
| `nightLive` | Lifts shadows for a dim room. |
| `vibrant` | Punch on lips, eyes and clothing; skin held back. |
| `softMakeup` | Everyday face: nude lip, light cheek, eyes lifted. |
| `glamMakeup` | The full face — bold lip, defined eyes, contour. |
| `bridalGlow` | Fair and dewy, lit from the cheekbones, deep pink lip. |
| `glassSkin` | Wet-look skin, glossy lip, no contour. |
| `nightGlam` | Makeup that survives a dim room. |

The last five are the makeup pack. `profile.isMakeup` tells them apart, which
is worth showing in a UI: they are placed from landmarks, so they need a
tracked face and fade out without one.

Every knob is reachable when a preset is close but not exact, which is how a
host tunes a look rather than replacing it:

```dart
OrbitBeautySettings.of(OrbitBeautyProfile.softGlow)
    .copyWith(smooth: 0.6, whiten: 0.3, thinFace: 0.25);
```

| Knob | Range | Does |
| --- | --- | --- |
| `smooth` | 0..1 | Edge-aware skin softening. |
| `whiten` | 0..1 | Brightness lift on skin, yellow pulled down. |
| `rosy` | 0..1 | Blush on the cheeks, in `blushShade`. |
| `sharpen` | 0..1 | Detail put back on eyes, brows and lips. |
| `thinFace` | 0..1 | Pulls the jaw line in. Needs a tracked face. |
| `glow` | 0..1 | Bloom in the highlights. |
| `contrast` | 0..1 | Contrast around mid grey. |
| `vibrance` | 0..1 | Saturation, weighted away from skin. |
| `lowLight` | 0..1 | Shadow lift, highlights untouched. |
| `temperature` | -1..1 | White balance, cool to warm. |

All of them are clamped below their nominal maximum — see
[Why it does not look plastic](#why-it-does-not-look-plastic).

`thinFace` is zero in every preset on purpose. It needs a detected face and it
is the one effect a viewer notices when it is wrong, so it is a slider hosts
opt into rather than something a look turns on for them.

### Makeup

Six more knobs, all placed from landmarks and all needing a tracked face.
`settings.hasMakeup` is true when any of them is on, and `needsFace` when the
look needs tracking for any reason at all.

| Knob | Range | Does |
| --- | --- | --- |
| `lipTint` | 0..1 | Lipstick in `lipShade`. Teeth excluded. |
| `lipGloss` | 0..1 | Sheen where the lips already catch light. |
| `eyeDefine` | 0..1 | Lashes, liner and brows deepened. |
| `eyeBrighten` | 0..1 | The white of the eye lifted and de-reddened. |
| `contour` | 0..1 | Warm shading in the hollow under the cheekbone. |
| `highlight` | 0..1 | Sheen on the cheekbones and down the nose. |

Colours are `OrbitMakeupShade`: nine lip shades from `nude` through `ruby` to
`plum`, four cheek shades, and `OrbitMakeupShade.hex` for a brand palette. Two
shades with the same components are equal whatever they are called, and
`lipShades` / `blushShades` are ready for a swatch row.

```dart
final glam = OrbitBeautySettings.of(OrbitBeautyProfile.glamMakeup)
    .copyWith(lipShade: OrbitMakeupShade.hex(0xC7191C, label: 'House Red'));
await OrbitBeauty.of(track)?.setSettings(glam);
```

### Retuning and toggling mid-call

```dart
final beauty = OrbitBeauty.of(track);
await beauty?.setProfile(OrbitBeautyProfile.coolWhite);
await beauty?.setSettings(settings.copyWith(smooth: 0.5)); // cheap enough for a slider
await beauty?.setEnabled(false); // detaches; costs nothing while off
```

### Checking it on device

```dart
final stats = await OrbitBeauty.of(track)?.stats();
print(stats);
```

`stats` answers as soon as there is a track, and says why when the filter is
not running rather than going quiet:

- `attached: false` with an `error` — the filter never got into the capture
  path. The message names the reason.
- `isStalled` — attached, but no frame has reached it. Usually a camera track
  rebuilt after the filter was installed; recreate the track.
- `framesProcessed` climbing — the filter is working.
- `framesPassedThrough` climbing during a call — the device is throttling.

## Why it does not look plastic

The smoothing is a selective (surface) blur, not a plain one. The frame is
split into a blurred base and a detail layer, and only the *low-amplitude* part
of the detail — blemishes, sensor noise, uneven tone — is removed. Strong edges
such as eyes, lashes, lips and nostrils have a large amplitude and pass through
untouched, and detail is then added back off the skin mask so the features stay
sharp against the softened skin.

Every effect is multiplied by a skin mask built from chroma rather than RGB,
which separates tone from brightness. One range therefore covers a face in
shade and the same face in sun, and covers pale and dark skin alike, while
leaving hair, clothing and background alone.

Rosy blush is placed on the cheeks from face landmarks (Vision on iOS, ML Kit
on Android), not painted over the whole face. Detection runs about twelve times
a second on a background thread with light smoothing, so a head turn keeps the
colour attached without jitter and without stalling the camera. When no face is
found the blush falls back to the skin mask alone — weaker, never wrong.

The makeup passes go on in the order a face is actually made up — shape, then
colour, then features — and each one is picked out of the picture rather than
pasted onto it. Lip colour replaces the hue of the mouth while keeping the
frame's own light, so the shadow at the lip line and the highlight on the lower
lip both survive; teeth are excluded by being bright and colourless, which is
the tell that gives cheap lipstick filters away. Eye definition only deepens
pixels that are *already* dark, so it lands on lashes, liner and brows instead
of smudging shadow across the lid, and eye brightening only lifts what is
bright and colourless, which is the white of the eye. Contour is warm and
multiplied into the tone it finds rather than laid over it as grey, because a
grey shadow on skin reads as dirt.

All of it is positioned from distances *between* landmarks — eye to eye, mouth
to eyes — rather than from the frame's axes, so a tilted head is made up along
the same axis as an upright one. Unlike the grades, makeup does nothing at all
while no face is tracked: colour where the mouth was a moment ago is worse than
no colour.

Face slimming works off the same landmarks. It moves sample positions rather
than stretching anything, biting hardest between the cheek and the chin, which
is where the jaw is widest — pulling at the chin instead is what gives cheap
slimming filters their pointed look. With no face tracked it does nothing at
all, so losing tracking fades the effect out instead of warping the background.

Vibrance is weighted away from the skin mask, so the colour lands on lips, eyes
and clothing instead of turning the face ruddy the way a flat saturation
control does. The low-light lift is weighted to the dark end of the range, so a
backlit face comes up while a lamp behind it keeps its highlights.

`smooth` and `whiten` are capped below 1.0. At full strength an edge-aware blur
still flattens a face and the lift greys out dark skin; neither is recoverable
downstream, and both are exactly what "filtered" looks like on a call.
`thinFace` caps lower still, because past roughly half strength the warp starts
bending whatever is behind the jaw along with it.

## Performance and failure behaviour

The pass has a per-frame budget (default 12 ms). A single slow frame is normal,
but a sustained run of overruns turns the filter off for the rest of the call
rather than dropping the frame rate — visible in `framesPassedThrough`.

Face detection only runs when the look needs it — `settings.needsFace`, which
means any makeup knob, `rosy` or `thinFace` above zero. The plain grades skip
the detector and, on Android, the texture readback that feeds it.

The makeup passes add no textures and no extra passes; they are branches in the
same shader as the rest of the look, so the whole makeup pack costs a fraction
of a millisecond more than the grade underneath it. Watch `gpuMillis` on the
oldest device you support and raise `frameBudgetMillis` rather than guessing.

Frames are forwarded untouched, never dropped and never fatal, when:

- the GPU or shader compilation is unavailable
- the frame is not a texture (Android) or not biplanar 4:2:0 (iOS) — screen
  shares take this path
- the budget is being missed consistently

## Platforms

| | Pipeline |
| --- | --- |
| iOS 13+ | Metal compute + `MPSImageGaussianBlur` + Vision landmarks |
| Android 24+ | OpenGL ES 2.0 + ML Kit face landmarks (bundled model) |

Both implementations run the same maths, so a profile looks the same on either
platform. Web is unsupported and degrades to the plain camera.

On Android, exclude unused ML Kit ABIs in the app so the APK stays lean:

```kotlin
android {
  packaging {
    jniLibs {
      excludes += setOf("**/armeabi-v7a/**", "**/x86/**", "**/x86_64/**")
    }
  }
}
```

## License

MIT. LiveKit and WebRTC are Apache-2.0; keep their notices in your app's
open-source licenses screen.
