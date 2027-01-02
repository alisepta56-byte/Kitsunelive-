#import "OrbitBeautyFaceTracker.h"

#import <CoreFoundation/CoreFoundation.h>
#import <Vision/Vision.h>

/// Mutable inside this file so the tracker can build and blend poses; the
/// header keeps every field read-only for everyone else.
@interface OrbitBeautyFacePose ()
@property(nonatomic, assign) BOOL valid;
@property(nonatomic, assign) float cheekLeftX;
@property(nonatomic, assign) float cheekLeftY;
@property(nonatomic, assign) float cheekRightX;
@property(nonatomic, assign) float cheekRightY;
@property(nonatomic, assign) float cheekRadius;
@property(nonatomic, assign) float jawLeftX;
@property(nonatomic, assign) float jawLeftY;
@property(nonatomic, assign) float jawRightX;
@property(nonatomic, assign) float jawRightY;
@property(nonatomic, assign) float jawRadius;
@property(nonatomic, assign) float faceCenterX;
@property(nonatomic, assign) float eyeLeftX;
@property(nonatomic, assign) float eyeLeftY;
@property(nonatomic, assign) float eyeRightX;
@property(nonatomic, assign) float eyeRightY;
@property(nonatomic, assign) float eyeRadius;
@property(nonatomic, assign) float lipCenterX;
@property(nonatomic, assign) float lipCenterY;
@property(nonatomic, assign) float lipRadiusWide;
@property(nonatomic, assign) float lipRadiusTall;
@end

@implementation OrbitBeautyFacePose

- (instancetype)init {
  self = [super init];
  if (self) {
    // The neutral pose a caller sees before the first detection, and after
    // tracking is given up. `valid` is NO, so the shader ignores all of it.
    _cheekLeftX = 0.35f;
    _cheekLeftY = 0.55f;
    _cheekRightX = 0.65f;
    _cheekRightY = 0.55f;
    _cheekRadius = 0.18f;
    _jawLeftX = 0.32f;
    _jawLeftY = 0.68f;
    _jawRightX = 0.68f;
    _jawRightY = 0.68f;
    _jawRadius = 0.20f;
    _faceCenterX = 0.5f;
    _eyeLeftX = 0.42f;
    _eyeLeftY = 0.42f;
    _eyeRightX = 0.58f;
    _eyeRightY = 0.42f;
    _eyeRadius = 0.05f;
    _lipCenterX = 0.5f;
    _lipCenterY = 0.62f;
    _lipRadiusWide = 0.09f;
    _lipRadiusTall = 0.04f;
  }
  return self;
}

/// Component-wise blend, for smoothing one detection into the last.
- (OrbitBeautyFacePose *)blendToward:(OrbitBeautyFacePose *)target amount:(float)t {
  OrbitBeautyFacePose *out = [[OrbitBeautyFacePose alloc] init];
  out.valid = YES;
#define ORBIT_BLEND(field) out.field = self.field + (target.field - self.field) * t
  ORBIT_BLEND(cheekLeftX);
  ORBIT_BLEND(cheekLeftY);
  ORBIT_BLEND(cheekRightX);
  ORBIT_BLEND(cheekRightY);
  ORBIT_BLEND(cheekRadius);
  ORBIT_BLEND(jawLeftX);
  ORBIT_BLEND(jawLeftY);
  ORBIT_BLEND(jawRightX);
  ORBIT_BLEND(jawRightY);
  ORBIT_BLEND(jawRadius);
  ORBIT_BLEND(faceCenterX);
  ORBIT_BLEND(eyeLeftX);
  ORBIT_BLEND(eyeLeftY);
  ORBIT_BLEND(eyeRightX);
  ORBIT_BLEND(eyeRightY);
  ORBIT_BLEND(eyeRadius);
  ORBIT_BLEND(lipCenterX);
  ORBIT_BLEND(lipCenterY);
  ORBIT_BLEND(lipRadiusWide);
  ORBIT_BLEND(lipRadiusTall);
#undef ORBIT_BLEND
  return out;
}

@end

@interface OrbitBeautyFaceTracker ()
/// Published to the capture thread. Atomic for the pointer swap; what it
/// points at never changes once published.
@property(atomic, strong) OrbitBeautyFacePose *pose;
@end

@implementation OrbitBeautyFaceTracker {
  dispatch_queue_t _queue;
  VNDetectFaceLandmarksRequest *_request;

  /// Smoothing state — only touched on _queue.
  OrbitBeautyFacePose *_smoothed;

  NSTimeInterval _lastSubmit;
  int _misses;
  BOOL _closed;
}

/// ~12 Hz. Faster than this spends CPU without making the blush feel more
/// attached; slower and a head turn leaves the colour behind for a beat.
static const NSTimeInterval kMinInterval = 1.0 / 12.0;

/// Misses before the pose is cleared. At 12 Hz this is about half a second,
/// long enough to cover a blink or a glance away without a flash.
static const int kMissLimit = 6;

/// Blend toward a new detection. Low enough to kill single-frame jitter, high
/// enough that a real head turn arrives within two detections.
static const float kEma = 0.40f;

/// Distance between two image-space UV points, in fractions of the frame's
/// width on both axes. Every radius the shader reads is measured this way, so
/// one number covers the same distance vertically as it does horizontally.
static float orbitSpan(CGPoint a, CGPoint b, float aspect) {
  const double dx = a.x - b.x;
  const double dy = (a.y - b.y) / MAX(aspect, 1e-4f);
  return (float)sqrt(dx * dx + dy * dy);
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _queue = dispatch_queue_create("com.getorbitlive.orbit_beauty.face",
                                   DISPATCH_QUEUE_SERIAL);
    _request = [[VNDetectFaceLandmarksRequest alloc] init];
    // One face is what a selfie filter cares about; asking for more just
    // costs time when someone walks through the background.
    if (@available(iOS 13.0, *)) {
      _request.revision = VNDetectFaceLandmarksRequestRevision3;
    }
    self.pose = [[OrbitBeautyFacePose alloc] init];
  }
  return self;
}

- (void)close {
  _closed = YES;
  dispatch_sync(_queue, ^{
    self->_request = nil;
  });
}

- (void)invalidate {
  self.pose = [[OrbitBeautyFacePose alloc] init];
  _smoothed = nil;
  _misses = 0;
}

- (OrbitBeautyFacePose *)currentPose {
  return self.pose;
}

- (void)submitPixelBuffer:(CVPixelBufferRef)buffer rotationDegrees:(int)rotation {
  if (_closed || buffer == NULL) return;

  const NSTimeInterval now = CFAbsoluteTimeGetCurrent();
  if (now - _lastSubmit < kMinInterval) return;
  _lastSubmit = now;

  // Retain across the hop. The capture thread owns the original and will
  // release it as soon as onFrame returns; without this retain Vision would
  // read freed memory.
  CVPixelBufferRetain(buffer);

  const float aspect =
      (float)CVPixelBufferGetWidth(buffer) / (float)MAX(CVPixelBufferGetHeight(buffer), (size_t)1);

  // Orientation is deliberately .up: the Metal path writes the buffer as-is
  // and leaves rotation as metadata, so landmarks must be in buffer UV space,
  // not upright display space. Vision still finds a sideways face; the box
  // just comes back already in the coordinates the shader samples.
  (void)rotation;

  dispatch_async(_queue, ^{
    if (self->_closed) {
      CVPixelBufferRelease(buffer);
      return;
    }

    VNImageRequestHandler *handler =
        [[VNImageRequestHandler alloc] initWithCVPixelBuffer:buffer
                                                 orientation:kCGImagePropertyOrientationUp
                                                     options:@{}];
    NSError *error = nil;
    const BOOL ok = [handler performRequests:@[ self->_request ] error:&error];
    CVPixelBufferRelease(buffer);

    if (!ok) {
      [self noteMiss];
      return;
    }

    VNFaceObservation *best = nil;
    for (VNFaceObservation *face in self->_request.results) {
      if (best == nil || face.confidence > best.confidence) best = face;
    }
    if (best == nil || best.landmarks == nil) {
      [self noteMiss];
      return;
    }

    OrbitBeautyFacePose *measured = [self poseFromFace:best aspect:aspect];
    if (measured == nil) {
      [self noteMiss];
      return;
    }

    // Smoothed toward the new reading rather than snapped to it. Detection
    // jitters by a pixel or two between frames, and on the slimming warp that
    // shows up as the jaw line breathing.
    OrbitBeautyFacePose *next = self->_smoothed
                                    ? [self->_smoothed blendToward:measured amount:kEma]
                                    : measured;
    self->_smoothed = next;
    self->_misses = 0;
    self.pose = next;
  });
}

- (void)noteMiss {
  if (++_misses >= kMissLimit) {
    self.pose = [[OrbitBeautyFacePose alloc] init];
    _smoothed = nil;
  }
}

/// Builds a pose from one observation, or nil when too few landmarks came back
/// to place anything sensibly.
- (nullable OrbitBeautyFacePose *)poseFromFace:(VNFaceObservation *)face
                                        aspect:(float)aspect {
  VNFaceLandmarks2D *landmarks = face.landmarks;
  CGRect box = face.boundingBox;

  // Vision exposes eyes / nose / lips, not dedicated cheek regions. The cheek
  // is estimated as a point between the eye and the mouth, nudged outward —
  // the same construction ML Kit's LEFT_CHEEK / RIGHT_CHEEK approximate, and
  // stable enough for a soft blush.
  CGPoint leftEye, rightEye, mouth, nose;
  const BOOL eL = [self averageOfRegion:landmarks.leftEye box:box point:&leftEye];
  const BOOL eR = [self averageOfRegion:landmarks.rightEye box:box point:&rightEye];
  const BOOL lips = [self averageOfRegion:landmarks.outerLips box:box point:&mouth];
  const BOOL n = [self averageOfRegion:landmarks.nose box:box point:&nose];
  if (!(eL && eR && (lips || n))) return nil;
  if (!lips) {
    mouth = CGPointMake(nose.x, fmin(0.95, nose.y + 0.12));
  }

  CGPoint left = CGPointMake(leftEye.x * 0.55 + mouth.x * 0.45,
                             leftEye.y * 0.35 + mouth.y * 0.65);
  CGPoint right = CGPointMake(rightEye.x * 0.55 + mouth.x * 0.45,
                              rightEye.y * 0.35 + mouth.y * 0.65);
  left.x = fmax(0.02, left.x - 0.03);
  right.x = fmin(0.98, right.x + 0.03);

  const float faceWidth = (float)box.size.width;

  // Jaw line. The box is axis aligned, so its sides track the silhouette and
  // its lower edge sits near the chin. The widest part of the jaw is between
  // the cheeks and the chin, not at either, which is where the warp has to
  // bite for the result to read as a slimmer face and not a pointed one.
  //
  // Vision's box has its origin at the lower left, so the chin is at the box
  // origin once y is flipped into top-left UV.
  const float chinY = (float)(1.0 - box.origin.y);
  const float cheekY = (float)((left.y + right.y) * 0.5);
  const float jawY = fminf(0.995f, cheekY + (chinY - cheekY) * 0.55f);
  // Pulled a little inside the box so the pull peaks on the contour rather
  // than beyond it, where half its reach would be spent on the background.
  const float inset = faceWidth * 0.08f;

  OrbitBeautyFacePose *pose = [[OrbitBeautyFacePose alloc] init];
  pose.valid = YES;
  pose.cheekLeftX = (float)left.x;
  pose.cheekLeftY = (float)left.y;
  pose.cheekRightX = (float)right.x;
  pose.cheekRightY = (float)right.y;
  pose.cheekRadius = fmaxf(0.10f, fminf(0.28f, faceWidth * 0.38f));
  pose.jawLeftX = (float)box.origin.x + inset;
  pose.jawLeftY = jawY;
  pose.jawRightX = (float)(box.origin.x + box.size.width) - inset;
  pose.jawRightY = jawY;
  pose.jawRadius = fmaxf(0.08f, fminf(0.30f, faceWidth * 0.42f));
  pose.faceCenterX = (float)(box.origin.x + box.size.width * 0.5);

  // Eyes and mouth, for the makeup passes.
  pose.eyeLeftX = (float)leftEye.x;
  pose.eyeLeftY = (float)leftEye.y;
  pose.eyeRightX = (float)rightEye.x;
  pose.eyeRightY = (float)rightEye.y;
  // Eye half width, taken from the distance between the eyes rather than from
  // the eye region itself: the region's extent shrinks when the lid closes,
  // and eye makeup that breathes with a blink is worse than one that is a
  // pixel or two wide. Enough to cover the lashes.
  pose.eyeRadius = fmaxf(0.015f, fminf(0.14f, orbitSpan(leftEye, rightEye, aspect) * 0.32f));

  pose.lipCenterX = (float)mouth.x;
  pose.lipCenterY = (float)mouth.y;
  // The furthest lip point from the centre of the mouth is its corner, which
  // is exactly the radius the tint wants, plus a little so it does not stop
  // short of them. Without the region there is only the box to go on.
  const float lipReach = lips ? [self reachOfRegion:landmarks.outerLips
                                                box:box
                                             center:mouth
                                             aspect:aspect] * 1.05f
                              : faceWidth * 0.22f;
  pose.lipRadiusWide = fmaxf(0.02f, fminf(0.30f, lipReach));
  // Mouth width to lip height is close to constant across faces, and it is the
  // one lip dimension neither platform's detector measures, so it is taken
  // from the width on both.
  pose.lipRadiusTall = pose.lipRadiusWide * 0.46f;
  return pose;
}

/// How far the furthest point of a region sits from [center], in the same
/// fractions-of-the-frame-width space every radius uses.
- (float)reachOfRegion:(VNFaceLandmarkRegion2D *)region
                   box:(CGRect)box
                center:(CGPoint)center
                aspect:(float)aspect {
  if (region == nil || region.pointCount == 0) return 0;

  const CGPoint *points = region.normalizedPoints;
  float reach = 0;
  for (NSUInteger i = 0; i < region.pointCount; i++) {
    const double ix = box.origin.x + points[i].x * box.size.width;
    const double iy = box.origin.y + points[i].y * box.size.height;
    // Vision image space to texture UV (top-left origin), as elsewhere.
    const CGPoint p = CGPointMake(ix, 1.0 - iy);
    reach = fmaxf(reach, orbitSpan(p, center, aspect));
  }
  return reach;
}

/// Averages a landmark region into an upright, top-left UV.
- (BOOL)averageOfRegion:(VNFaceLandmarkRegion2D *)region
                    box:(CGRect)box
                  point:(CGPoint *)out {
  if (region == nil || region.pointCount == 0) return NO;

  const CGPoint *points = region.normalizedPoints;
  double sx = 0, sy = 0;
  for (NSUInteger i = 0; i < region.pointCount; i++) {
    // Region points are normalised to the face bounding box, origin
    // lower-left of that box.
    const double ix = box.origin.x + points[i].x * box.size.width;
    const double iy = box.origin.y + points[i].y * box.size.height;
    sx += ix;
    sy += iy;
  }
  const double nx = sx / region.pointCount;
  const double ny = sy / region.pointCount;
  // Vision image space → texture UV (top-left origin).
  *out = CGPointMake(nx, 1.0 - ny);
  return YES;
}

@end
