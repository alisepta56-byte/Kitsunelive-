Pod::Spec.new do |s|
  s.name             = 'orbit_beauty'
  s.version          = '0.3.1'
  s.summary          = 'Orbit Beauty — face-aware GPU camera filters.'
  s.description      = 'Metal skin smoothing, whitening and rosy looks on the flutter_webrtc capture path.'
  s.homepage         = 'https://getorbitlive.com'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'Orbit Live' => 'hello@getorbitlive.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  # The filter registers on flutter_webrtc's per-track VideoProcessingAdapter,
  # so its headers have to be importable.
  s.dependency 'flutter_webrtc'
  s.frameworks = 'Metal', 'MetalPerformanceShaders', 'CoreVideo', 'Vision'
  # Metal 2 and the compute features the pipeline uses.
  s.platform = :ios, '13.0'
  s.static_framework = true
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
