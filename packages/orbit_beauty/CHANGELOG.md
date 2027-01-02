# Changelog

## 0.3.1

Package refresh for pub.dev. Same makeup pack and knobs as 0.3.0 — no API
changes. Bump so host apps can pin `^0.3.1` against the current release.

## 0.3.0

A full makeup pack: lips, eyes, contour and highlight, placed from landmarks,
plus five looks built out of them.

Nothing is breaking. Every existing profile and knob behaves as it did, and a
host that never touches the new knobs sees the same picture.

- **New knobs** on `OrbitBeautySettings`: `lipTint`, `lipGloss`, `eyeDefine`,
  `eyeBrighten`, `contour` and `highlight`, each clamped like the existing
  ones, and each doing nothing while no face is tracked.
- **New looks**: `softMakeup`, `glamMakeup`, `bridalGlow`, `glassSkin` and
  `nightGlam`. Tuned to read on a phone screen at streaming bitrates rather
  than to be tasteful in a screenshot — makeup nobody can see is not makeup.
  `OrbitBeautyProfile.isMakeup` marks them, since they need tracking and cost
  the detector.
- **`OrbitMakeupShade`** — nine lip shades, four cheek shades, and
  `OrbitMakeupShade.hex` for a brand palette. `rosy` now takes its colour from
  `blushShade` instead of a constant in the shader, so a warm look can carry a
  warm blush; `warmGold` does.
- **Lip colour keeps the frame's own light** instead of filling the mouth, so
  the shadow at the lip line and the highlight on the lower lip survive. Teeth
  are excluded by being bright and colourless.
- **Eye definition only deepens what is already dark** — lashes, liner, brows,
  the rim of the iris — and is held off skin, so it defines the eye instead of
  smudging shadow around it. Eye brightening only lifts what is bright and
  colourless, which is the white of the eye.
- **Everything is placed from distances between landmarks**, not from the
  frame's axes, so a tilted head is made up along the same axis as an upright
  one. Mouth and eye geometry is new on both platforms: ML Kit's mouth and eye
  points on Android, the `outerLips` and eye regions on iOS.
- Blush placement is now round in real terms rather than stretched by the
  frame's shape, which is a small change to how `rosy` lands on a wide frame.
- No new passes and no new textures: the makeup is branches in the shader that
  was already running.

## 0.2.1

Fixes for the filter going quiet after the camera restarts, and an honest
reason when it cannot attach.

- **Fixed: the look silently dropping after a mute, a lens switch or a
  resolution change.** LiveKit stops capture on mute and brings the camera back
  under a new track id, and it does not always rebuild the processor when it
  does. The id captured at `init` was then either stale or gone, so every
  retune went to a track that no longer existed — `setProfile` returned as if
  it had worked and nothing changed on screen. The processor now holds the
  track, reads its current id on each call, and re-attaches when the id has
  moved. `stats()` answers from the live id too, instead of returning null
  after a teardown.
- **Attach retries for a second before giving up.** A camera that has just
  reopened registers with flutter_webrtc a moment after Dart has the track, so
  the first attach of a restart could lose a race it had no way to see.
- **Named the failure where flutter_webrtc's `sharedSingleton` points at a
  detached plugin instance.** Its track registry is empty and always will be,
  which used to surface as the same "none registered" as a stopped camera. The
  two need different fixes, so they now read differently.

## 0.2.0

Ten host-ready looks, five new knobs, and a fix for filters that silently never
attached.

**Breaking.** `OrbitBeautyProfile.pinkishWhite` and `.rosy` are gone; the set is
now `off`, `natural`, `softGlow`, `pinkBlush`, `coolWhite`, `warmGold`,
`clearHd`, `fairSoft`, `nightLive`, `vibrant`. `pinkBlush` is the closest
replacement for both. Each profile now carries a `label` for pickers.

- **New knobs** on `OrbitBeautySettings`: `thinFace`, `glow`, `contrast`,
  `vibrance`, `lowLight`, each clamped like the existing ones.
- **Face slimming** driven by the same landmarks as the blush. Moves sample
  positions rather than stretching, and bites between the cheek and the chin
  where the jaw is widest. Zero in every preset — it is a slider hosts opt
  into, not part of a look.
- **Fixed: the filter silently failing to attach on Android.** The track lookup
  went only through `getLocalTrack`, which misses when the id Dart holds and
  the id flutter_webrtc registered have drifted apart. It now falls back to the
  only local video track when there is one, and names the ids it did find.
- **Fixed: `stats()` returning null when something was wrong**, which is the
  case where stats matter most. It now answers whenever there is a track,
  carries an `error` explaining why the filter is not running, and exposes
  `isStalled` for a filter that attached but never saw a frame.
- Face detection is skipped entirely for looks that need no face, along with
  the texture readback that feeds it on Android.
- Face poses are published as one immutable value instead of field by field,
  so the warp can no longer read a jaw and a cheek from different detections.

## 0.1.0

First release. Face-aware GPU beauty filters for LiveKit / `flutter_webrtc`
camera tracks.

- **`OrbitBeautyProfile`** — `natural`, `pinkishWhite`, `coolWhite`, `rosy`,
  `off`. Each resolves to a full `OrbitBeautySettings`; `copyWith` exposes
  `smooth`, `whiten`, `rosy`, `sharpen` and `temperature` individually.
- **`OrbitBeautyProcessor`** — a LiveKit `TrackProcessor`, so a camera track
  picks the filter up from `CameraCaptureOptions` with no other wiring.
  Retunable and switchable mid-call.
- **Face landmarks** place the rosy blush on the cheeks. iOS uses Vision,
  Android uses ML Kit; both run ~12 Hz off the capture thread with EMA
  smoothing, and fall back to a skin-wide blush when no face is found.
- **Selective smoothing** rather than a plain blur: only low-amplitude detail
  is removed, so blemishes go while eyes, lashes and lips stay sharp. Effects
  are masked to skin by chroma, which behaves the same across skin tones and
  lighting.
- **Strength caps** on `smooth` and `whiten` below their nominal maximum, so
  the flattened, greyed-out look is not reachable from the public API.
- **Per-frame GPU budget** with sustained-overrun detection. A throttling
  device drops back to the unfiltered camera instead of losing frame rate.
- **Fail-soft everywhere**: no GPU, no shader, a non-texture frame or a screen
  share all forward the original frame. Nothing here can fail a call.
- iOS 13+ via Metal compute and `MPSImageGaussianBlur`; Android 24+ via
  OpenGL ES 2.0 on the capture thread's existing EGL context.
- Metal shaders are compiled at run time, so consuming apps do not need
  Xcode's Metal Toolchain component to build.
