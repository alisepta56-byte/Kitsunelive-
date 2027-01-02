#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Where the face is, in texture UV space (origin top-left, matching the Metal
/// write path).
///
/// Immutable, and swapped in whole. The capture thread reads twenty numbers
/// that have to describe one detection: published field by field, it could see
/// a jaw from the previous reading paired with a cheek from the current one,
/// and the slimming warp would twitch every time the two disagreed.
///
/// Jaw sides are image left and image right rather than the subject's, because
/// the warp needs to know which way is outward on screen and a front camera
/// mirrors the frame.
///
/// Radii are fractions of the frame's *width* on both axes, which is how the
/// shader measures too, so one number means the same size in either direction.
@interface OrbitBeautyFacePose : NSObject

@property(nonatomic, readonly) BOOL valid;
@property(nonatomic, readonly) float cheekLeftX;
@property(nonatomic, readonly) float cheekLeftY;
@property(nonatomic, readonly) float cheekRightX;
@property(nonatomic, readonly) float cheekRightY;
@property(nonatomic, readonly) float cheekRadius;
@property(nonatomic, readonly) float jawLeftX;
@property(nonatomic, readonly) float jawLeftY;
@property(nonatomic, readonly) float jawRightX;
@property(nonatomic, readonly) float jawRightY;
@property(nonatomic, readonly) float jawRadius;
@property(nonatomic, readonly) float faceCenterX;

/// Eyes and mouth, for the makeup passes.
@property(nonatomic, readonly) float eyeLeftX;
@property(nonatomic, readonly) float eyeLeftY;
@property(nonatomic, readonly) float eyeRightX;
@property(nonatomic, readonly) float eyeRightY;
@property(nonatomic, readonly) float eyeRadius;
@property(nonatomic, readonly) float lipCenterX;
@property(nonatomic, readonly) float lipCenterY;
@property(nonatomic, readonly) float lipRadiusWide;
@property(nonatomic, readonly) float lipRadiusTall;

@end

/// Vision face landmarks, throttled and smoothed.
///
/// Designed so the capture thread never waits on Vision: it retains a pixel
/// buffer, hands it to a serial queue, and keeps using the last pose until a
/// fresher one arrives. A few missed detections keep the last pose alive so a
/// blink or a brief turn does not make the blush pop off and on.
@interface OrbitBeautyFaceTracker : NSObject

- (instancetype)init;

/// Schedules a detection if the throttle allows. Safe to call every frame.
- (void)submitPixelBuffer:(CVPixelBufferRef)buffer rotationDegrees:(int)rotation;

/// Latest pose. One atomic pointer read; safe on the hot path.
- (OrbitBeautyFacePose *)currentPose;

- (void)invalidate;
- (void)close;

@end

NS_ASSUME_NONNULL_END
