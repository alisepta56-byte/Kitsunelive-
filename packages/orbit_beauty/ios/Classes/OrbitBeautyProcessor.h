#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// One look, as it arrives from Dart. Passed whole rather than as a dozen
/// arguments so adding a knob does not mean touching every call site.
typedef struct {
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
  float lipShadeR;
  float lipShadeG;
  float lipShadeB;
  float blushShadeR;
  float blushShadeG;
  float blushShadeB;
} OrbitBeautyLook;

/// One filtered camera track.
///
/// Registers on flutter_webrtc's per-track VideoProcessingAdapter, so frames
/// are rewritten between capture and encode: the local preview and every
/// remote viewer see the same picture.
@interface OrbitBeautyProcessor : NSObject

/// Whether a Metal device and the shader library are available. Checked
/// before attaching, so an unsupported device never inserts itself into the
/// capture path.
+ (BOOL)isSupported;

- (instancetype)initWithTrackId:(NSString *)trackId;

@property(nonatomic, readonly) NSString *trackId;
@property(atomic, assign) BOOL enabled;

- (void)updateLook:(OrbitBeautyLook)look
            budget:(int)budgetMillis NS_SWIFT_NAME(update(look:budget:));

/// Inserts into the capture path. NO when the track is gone or Metal failed.
- (BOOL)attach;
- (void)detach;

/// Why the last [attach] returned NO. Nil once attached.
@property(nonatomic, readonly, nullable) NSString *lastError;

- (NSDictionary<NSString *, id> *)stats;

@end

NS_ASSUME_NONNULL_END
