#import "OrbitBeautyProcessor.h"
#import "OrbitBeautyFaceTracker.h"
#import "OrbitBeautyShaders.h"

#import <CoreVideo/CoreVideo.h>
#import <Metal/Metal.h>
#import <MetalPerformanceShaders/MetalPerformanceShaders.h>
#import <WebRTC/WebRTC.h>
#import <mach/mach_time.h>

#import <flutter_webrtc/FlutterWebRTCPlugin.h>
#import <flutter_webrtc/LocalVideoTrack.h>
#import <flutter_webrtc/VideoProcessingAdapter.h>

/// Mirrors OrbitBeautyUniforms in OrbitBeautyShaders.h, field for field. The
/// scalars come first there for the same reason they do here: it puts the
/// two-component fields on an eight byte boundary under both compilers.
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
  float faceValid;
  float cheekRadius;
  float jawRadius;
  float eyeRadius;
  float faceCenterX;
  float aspect;
  vector_float2 cheekLeft;
  vector_float2 cheekRight;
  vector_float2 jawLeft;
  vector_float2 jawRight;
  vector_float2 eyeLeft;
  vector_float2 eyeRight;
  vector_float2 lipCenter;
  vector_float2 lipRadius;
} OrbitBeautyUniforms;

// Twenty-eight floats then eight pairs. If a field is added on one side only,
// the shader reads the wrong bytes and the look comes out subtly wrong rather
// than failing, which is a long afternoon to track down.
_Static_assert(sizeof(OrbitBeautyUniforms) == 176, "uniform layout drifted from the shader");

/// A sustained overrun, not a single slow frame, turns the filter off.
static const int kOverrunLimit = 30;

@interface OrbitBeautyProcessor () <ExternalVideoProcessingDelegate>
@end

@implementation OrbitBeautyProcessor {
  id<MTLDevice> _device;
  id<MTLCommandQueue> _queue;
  id<MTLComputePipelineState> _convertPipeline;
  id<MTLComputePipelineState> _beautyPipeline;
  MPSImageGaussianBlur *_blur;
  CVMetalTextureCacheRef _textureCache;
  CVPixelBufferPoolRef _pool;

  id<MTLTexture> _rgba;
  id<MTLTexture> _blurred;
  size_t _poolWidth;
  size_t _poolHeight;

  OrbitBeautyUniforms _uniforms;
  OrbitBeautyLook _look;
  int _budgetMillis;
  int _consecutiveOverruns;
  BOOL _throttled;
  BOOL _metalFailed;
  BOOL _attached;

  uint64_t _framesProcessed;
  uint64_t _framesPassedThrough;
  int _lastWidth;
  int _lastHeight;
  double _gpuMillis;
  double _nanosPerTick;

  OrbitBeautyFaceTracker *_faceTracker;
}

+ (BOOL)isSupported {
  return MTLCreateSystemDefaultDevice() != nil;
}

- (instancetype)initWithTrackId:(NSString *)trackId {
  self = [super init];
  if (self) {
    _trackId = [trackId copy];
    _enabled = YES;
    _budgetMillis = 12;
    _uniforms.cheekRadius = 0.22f;
    _uniforms.eyeRadius = 0.05f;
    _uniforms.lipRadius = (vector_float2){0.09f, 0.04f};

    mach_timebase_info_data_t tb;
    mach_timebase_info(&tb);
    _nanosPerTick = (double)tb.numer / (double)tb.denom;

    _faceTracker = [[OrbitBeautyFaceTracker alloc] init];
    [self setUpMetal];
  }
  return self;
}

- (void)dealloc {
  [self teardown];
}

- (void)setUpMetal {
  _device = MTLCreateSystemDefaultDevice();
  if (_device == nil) {
    _metalFailed = YES;
    return;
  }
  _queue = [_device newCommandQueue];

  NSError *error = nil;
  MTLCompileOptions *options = [[MTLCompileOptions alloc] init];
  // Every operation here is a blend or a smoothstep on values already clamped
  // to 0..1, so relaxed IEEE semantics cost nothing and let the compiler use
  // the fast math paths.
  options.fastMathEnabled = YES;
  id<MTLLibrary> library = [_device newLibraryWithSource:kOrbitBeautyMetalSource
                                                 options:options
                                                   error:&error];
  if (library == nil) {
    NSLog(@"[OrbitBeauty] shader compilation failed: %@", error);
    _metalFailed = YES;
    return;
  }

  id<MTLFunction> convert = [library newFunctionWithName:@"orbit_nv12_to_rgba"];
  id<MTLFunction> beauty = [library newFunctionWithName:@"orbit_beauty"];
  if (convert == nil || beauty == nil) {
    _metalFailed = YES;
    return;
  }
  _convertPipeline = [_device newComputePipelineStateWithFunction:convert error:&error];
  _beautyPipeline = [_device newComputePipelineStateWithFunction:beauty error:&error];
  if (_convertPipeline == nil || _beautyPipeline == nil) {
    _metalFailed = YES;
    return;
  }

  // Roughly the 9-tap Gaussian the GL path runs, which is what keeps the two
  // platforms looking the same.
  _blur = [[MPSImageGaussianBlur alloc] initWithDevice:_device sigma:2.0f];
  _blur.edgeMode = MPSImageEdgeModeClamp;

  if (CVMetalTextureCacheCreate(kCFAllocatorDefault, NULL, _device, NULL, &_textureCache) != kCVReturnSuccess) {
    _metalFailed = YES;
  }
}

- (void)updateLook:(OrbitBeautyLook)look budget:(int)budgetMillis {
  _look = look;
  _uniforms.smooth = look.smooth;
  _uniforms.whiten = look.whiten;
  _uniforms.rosy = look.rosy;
  _uniforms.sharpen = look.sharpen;
  _uniforms.temperature = look.temperature;
  _uniforms.glow = look.glow;
  _uniforms.contrast = look.contrast;
  _uniforms.vibrance = look.vibrance;
  _uniforms.lowLight = look.lowLight;
  _uniforms.thinFace = look.thinFace;
  _uniforms.lipTint = look.lipTint;
  _uniforms.lipGloss = look.lipGloss;
  _uniforms.eyeDefine = look.eyeDefine;
  _uniforms.eyeBrighten = look.eyeBrighten;
  _uniforms.contour = look.contour;
  _uniforms.highlight = look.highlight;
  _uniforms.lipShadeR = look.lipShadeR;
  _uniforms.lipShadeG = look.lipShadeG;
  _uniforms.lipShadeB = look.lipShadeB;
  _uniforms.blushShadeR = look.blushShadeR;
  _uniforms.blushShadeG = look.blushShadeG;
  _uniforms.blushShadeB = look.blushShadeB;
  _budgetMillis = budgetMillis;
  // A retune deserves a fresh verdict; the old one may have been about a
  // heavier look than the one now in place.
  _consecutiveOverruns = 0;
  _throttled = NO;
}

#pragma mark - Attach

/// Finds flutter_webrtc's wrapper for this track.
///
/// The id Dart holds does not always match the registry key — a track
/// restarted for a camera switch can leave the two out of step. Rather than
/// lose the filter over a bookkeeping mismatch, a miss falls back to the only
/// local video track when there is exactly one, which is the case for every
/// call that has a single camera published.
- (LocalVideoTrack *)track {
  FlutterWebRTCPlugin *plugin = [FlutterWebRTCPlugin sharedSingleton];
  if (plugin == nil) {
    _lastError = @"flutter_webrtc plugin not initialised yet";
    return nil;
  }

  id local = plugin.localTracks[self.trackId];
  if ([local isKindOfClass:[LocalVideoTrack class]]) {
    _lastError = nil;
    return (LocalVideoTrack *)local;
  }
  if (local != nil) {
    _lastError = [NSString stringWithFormat:@"track %@ is %@, not video",
                                            self.trackId, [local class]];
    return nil;
  }

  NSMutableArray<LocalVideoTrack *> *videoTracks = [NSMutableArray array];
  for (id candidate in plugin.localTracks.allValues) {
    if ([candidate isKindOfClass:[LocalVideoTrack class]]) {
      [videoTracks addObject:candidate];
    }
  }
  if (videoTracks.count == 1) {
    NSLog(@"[OrbitBeauty] track %@ not registered; using the only local video track",
          self.trackId);
    _lastError = nil;
    return videoTracks.firstObject;
  }

  _lastError = videoTracks.count == 0
                   ? [NSString stringWithFormat:@"no local video track for %@ (none registered)",
                                                self.trackId]
                   : [NSString stringWithFormat:@"no local video track for %@ (have %@)",
                                                self.trackId, plugin.localTracks.allKeys];
  return nil;
}

- (BOOL)attach {
  if (_attached) return YES;
  if (_metalFailed) {
    _lastError = @"Metal unavailable";
    return NO;
  }
  LocalVideoTrack *track = [self track];
  if (track == nil) {
    NSLog(@"[OrbitBeauty] attach failed: %@", _lastError);
    return NO;
  }
  [track addProcessing:self];
  _attached = YES;
  _lastError = nil;
  return YES;
}

- (void)detach {
  if (!_attached) return;
  _attached = NO;
  [[self track] removeProcessing:self];
  // Only once the adapter has let go, so no frame can be mid-flight through
  // the pipeline while its resources are released.
  [self teardown];
}

- (void)teardown {
  [_faceTracker close];
  _faceTracker = nil;
  _rgba = nil;
  _blurred = nil;
  if (_pool) {
    CVPixelBufferPoolRelease(_pool);
    _pool = NULL;
  }
  if (_textureCache) {
    CVMetalTextureCacheFlush(_textureCache, 0);
    CFRelease(_textureCache);
    _textureCache = NULL;
  }
}

#pragma mark - ExternalVideoProcessingDelegate

- (RTCVideoFrame *)onFrame:(RTCVideoFrame *)frame {
  if (!self.enabled || _throttled || _metalFailed) {
    if (self.enabled && (_throttled || _metalFailed)) _framesPassedThrough++;
    return frame;
  }
  if (![frame.buffer isKindOfClass:[RTCCVPixelBuffer class]]) {
    _framesPassedThrough++;
    return frame;
  }

  CVPixelBufferRef input = ((RTCCVPixelBuffer *)frame.buffer).pixelBuffer;
  const OSType format = CVPixelBufferGetPixelFormatType(input);
  // Only the two biplanar 4:2:0 formats the camera actually produces. Anything
  // else (BGRA from a screen share, for one) goes through untouched rather
  // than being guessed at.
  if (format != kCVPixelFormatType_420YpCbCr8BiPlanarFullRange &&
      format != kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange) {
    _framesPassedThrough++;
    return frame;
  }

  const uint64_t started = mach_absolute_time();
  const size_t width = CVPixelBufferGetWidth(input);
  const size_t height = CVPixelBufferGetHeight(input);

  // Only landmark makeup / slimming need a face. Rosy blush alone used to
  // trip this too and burned Vision every frame; without a face, rosy falls
  // back to the skin-wide mask (fine for grades).
  if (_look.thinFace > 0.0f || _look.lipTint > 0.0f ||
      _look.lipGloss > 0.0f || _look.eyeDefine > 0.0f || _look.eyeBrighten > 0.0f ||
      _look.contour > 0.0f || _look.highlight > 0.0f) {
    int rotationDegrees = 0;
    switch (frame.rotation) {
      case RTCVideoRotation_90:  rotationDegrees = 90; break;
      case RTCVideoRotation_180: rotationDegrees = 180; break;
      case RTCVideoRotation_270: rotationDegrees = 270; break;
      default: break;
    }
    [_faceTracker submitPixelBuffer:input rotationDegrees:rotationDegrees];
    [self applyFacePose:_faceTracker.currentPose];
  } else {
    if (_faceTracker.currentPose.valid) [_faceTracker invalidate];
    _uniforms.faceValid = 0.0f;
  }

  CVPixelBufferRef output = [self dequeueOutputWidth:width height:height format:format];
  if (output == NULL) {
    _framesPassedThrough++;
    return frame;
  }

  const BOOL ok = [self renderFrom:input to:output width:width height:height];
  if (!ok) {
    CVPixelBufferRelease(output);
    _framesPassedThrough++;
    return frame;
  }

  const double elapsed = (mach_absolute_time() - started) * _nanosPerTick / 1e6;
  _gpuMillis = _gpuMillis == 0 ? elapsed : _gpuMillis * 0.9 + elapsed * 0.1;
  _framesProcessed++;
  _lastWidth = (int)width;
  _lastHeight = (int)height;
  if (elapsed > _budgetMillis) {
    if (++_consecutiveOverruns >= kOverrunLimit) _throttled = YES;
  } else {
    _consecutiveOverruns = 0;
  }

  RTCCVPixelBuffer *buffer = [[RTCCVPixelBuffer alloc] initWithPixelBuffer:output];
  CVPixelBufferRelease(output);
  return [[RTCVideoFrame alloc] initWithBuffer:buffer
                                      rotation:frame.rotation
                                   timeStampNs:frame.timeStampNs];
}

#pragma mark - Face

- (void)applyFacePose:(OrbitBeautyFacePose *)pose {
  if (pose == nil || !pose.valid) {
    _uniforms.faceValid = 0.0f;
    return;
  }
  _uniforms.faceValid = 1.0f;
  _uniforms.cheekLeft = (vector_float2){pose.cheekLeftX, pose.cheekLeftY};
  _uniforms.cheekRight = (vector_float2){pose.cheekRightX, pose.cheekRightY};
  _uniforms.cheekRadius = pose.cheekRadius;
  _uniforms.jawLeft = (vector_float2){pose.jawLeftX, pose.jawLeftY};
  _uniforms.jawRight = (vector_float2){pose.jawRightX, pose.jawRightY};
  _uniforms.jawRadius = pose.jawRadius;
  _uniforms.faceCenterX = pose.faceCenterX;
  _uniforms.eyeLeft = (vector_float2){pose.eyeLeftX, pose.eyeLeftY};
  _uniforms.eyeRight = (vector_float2){pose.eyeRightX, pose.eyeRightY};
  _uniforms.eyeRadius = pose.eyeRadius;
  _uniforms.lipCenter = (vector_float2){pose.lipCenterX, pose.lipCenterY};
  _uniforms.lipRadius = (vector_float2){pose.lipRadiusWide, pose.lipRadiusTall};
}

#pragma mark - Metal

- (CVPixelBufferRef)dequeueOutputWidth:(size_t)width height:(size_t)height format:(OSType)format {
  if (_pool == NULL || _poolWidth != width || _poolHeight != height) {
    if (_pool) CVPixelBufferPoolRelease(_pool);
    _pool = NULL;

    NSDictionary *attrs = @{
      (id)kCVPixelBufferPixelFormatTypeKey : @(format),
      (id)kCVPixelBufferWidthKey : @(width),
      (id)kCVPixelBufferHeightKey : @(height),
      (id)kCVPixelBufferMetalCompatibilityKey : @YES,
      (id)kCVPixelBufferIOSurfacePropertiesKey : @{},
    };
    // A small pool rather than a fresh allocation per frame: the encoder holds
    // buffers for a short while, and churning IOSurfaces at 30 fps shows up as
    // both jitter and memory growth.
    NSDictionary *poolAttrs = @{(id)kCVPixelBufferPoolMinimumBufferCountKey : @(4)};
    if (CVPixelBufferPoolCreate(kCFAllocatorDefault,
                                (__bridge CFDictionaryRef)poolAttrs,
                                (__bridge CFDictionaryRef)attrs,
                                &_pool) != kCVReturnSuccess) {
      _pool = NULL;
      return NULL;
    }
    _poolWidth = width;
    _poolHeight = height;
  }

  CVPixelBufferRef buffer = NULL;
  if (CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, _pool, &buffer) != kCVReturnSuccess) {
    return NULL;
  }
  return buffer;
}

- (id<MTLTexture>)textureFrom:(CVPixelBufferRef)buffer
                        plane:(size_t)plane
                       format:(MTLPixelFormat)format {
  const size_t width = CVPixelBufferGetWidthOfPlane(buffer, plane);
  const size_t height = CVPixelBufferGetHeightOfPlane(buffer, plane);
  CVMetalTextureRef ref = NULL;
  if (CVMetalTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _textureCache, buffer, NULL,
                                                format, width, height, plane,
                                                &ref) != kCVReturnSuccess) {
    return nil;
  }
  id<MTLTexture> texture = CVMetalTextureGetTexture(ref);
  CFRelease(ref);
  return texture;
}

- (BOOL)renderFrom:(CVPixelBufferRef)input
                to:(CVPixelBufferRef)output
             width:(size_t)width
            height:(size_t)height {
  id<MTLTexture> srcLuma = [self textureFrom:input plane:0 format:MTLPixelFormatR8Unorm];
  id<MTLTexture> srcChroma = [self textureFrom:input plane:1 format:MTLPixelFormatRG8Unorm];
  id<MTLTexture> dstLuma = [self textureFrom:output plane:0 format:MTLPixelFormatR8Unorm];
  id<MTLTexture> dstChroma = [self textureFrom:output plane:1 format:MTLPixelFormatRG8Unorm];
  if (!srcLuma || !srcChroma || !dstLuma || !dstChroma) return NO;

  if (_rgba == nil || _rgba.width != width || _rgba.height != height) {
    MTLTextureDescriptor *desc =
        [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm
                                                           width:width
                                                          height:height
                                                       mipmapped:NO];
    desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    desc.storageMode = MTLStorageModePrivate;
    _rgba = [_device newTextureWithDescriptor:desc];
    _blurred = [_device newTextureWithDescriptor:desc];
    if (_rgba == nil || _blurred == nil) return NO;
  }

  // Lets the warp measure distance in round pixels rather than in a rectangle
  // stretched by the frame's shape.
  _uniforms.aspect = (float)width / (float)height;

  id<MTLCommandBuffer> commands = [_queue commandBuffer];
  if (commands == nil) return NO;

  const MTLSize threads = MTLSizeMake(16, 16, 1);
  const MTLSize groups = MTLSizeMake((width + threads.width - 1) / threads.width,
                                     (height + threads.height - 1) / threads.height, 1);

  id<MTLComputeCommandEncoder> convert = [commands computeCommandEncoder];
  [convert setComputePipelineState:_convertPipeline];
  [convert setTexture:srcLuma atIndex:0];
  [convert setTexture:srcChroma atIndex:1];
  [convert setTexture:_rgba atIndex:2];
  [convert dispatchThreadgroups:groups threadsPerThreadgroup:threads];
  [convert endEncoding];

  [_blur encodeToCommandBuffer:commands sourceTexture:_rgba destinationTexture:_blurred];

  id<MTLComputeCommandEncoder> beauty = [commands computeCommandEncoder];
  [beauty setComputePipelineState:_beautyPipeline];
  [beauty setTexture:_rgba atIndex:0];
  [beauty setTexture:_blurred atIndex:1];
  [beauty setTexture:dstLuma atIndex:2];
  [beauty setTexture:dstChroma atIndex:3];
  [beauty setBytes:&_uniforms length:sizeof(_uniforms) atIndex:0];
  [beauty dispatchThreadgroups:groups threadsPerThreadgroup:threads];
  [beauty endEncoding];

  [commands commit];
  // The frame is handed straight to the encoder when this returns, so the GPU
  // has to be done with it. The wait is the frame cost, and it is what the
  // budget measures.
  [commands waitUntilCompleted];
  return commands.error == nil;
}

#pragma mark - Stats

- (NSDictionary<NSString *, id> *)stats {
  return @{
    @"attached" : @(_attached),
    @"error" : _lastError ?: [NSNull null],
    @"enabled" : @(self.enabled && !_throttled && !_metalFailed),
    @"faceDetected" : @(_uniforms.faceValid > 0.5f),
    @"width" : @(_lastWidth),
    @"height" : @(_lastHeight),
    @"framesProcessed" : @(_framesProcessed),
    @"framesPassedThrough" : @(_framesPassedThrough),
    @"gpuMillis" : @(_gpuMillis),
  };
}

@end
