import Flutter
import UIKit

public class OrbitBeautyPlugin: NSObject, FlutterPlugin {
  private var processors: [String: OrbitBeautyProcessor] = [:]

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "orbit_beauty",
                                       binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(OrbitBeautyPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    let trackId = args?["trackId"] as? String

    switch call.method {
    case "isSupported":
      result(OrbitBeautyProcessor.isSupported())

    case "attach":
      guard let trackId else {
        result(false)
        return
      }
      // Kept even when attach fails, so `stats` can report why instead of
      // going quiet, and so a later call retries the track lookup.
      let processor = processors[trackId] ?? OrbitBeautyProcessor(trackId: trackId)
      processors[trackId] = processor
      apply(args, to: processor)
      processor.enabled = true
      result(processor.attach())

    case "detach":
      if let trackId, let processor = processors.removeValue(forKey: trackId) {
        processor.detach()
      }
      result(nil)

    case "update":
      if let trackId, let processor = processors[trackId] {
        apply(args, to: processor)
      }
      result(nil)

    case "setEnabled":
      if let trackId, let processor = processors[trackId] {
        processor.enabled = args?["enabled"] as? Bool ?? true
      }
      result(nil)

    case "stats":
      // Never nil. A caller that gets nothing back cannot tell a filter that
      // is working from one that never attached.
      guard let trackId, let processor = processors[trackId] else {
        result([
          "attached": false,
          "enabled": false,
          "faceDetected": false,
          "width": 0,
          "height": 0,
          "framesProcessed": 0,
          "framesPassedThrough": 0,
          "gpuMillis": 0.0,
          "error": "not attached",
        ])
        return
      }
      result(processor.stats())

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    processors.values.forEach { $0.detach() }
    processors.removeAll()
  }

  private func apply(_ args: [String: Any]?, to processor: OrbitBeautyProcessor) {
    // Built field by field. Inlining the lookups into the initialiser made the
    // Swift type checker give up on the expression.
    var look = OrbitBeautyLook()
    look.smooth = Self.number(args, "smooth")
    look.whiten = Self.number(args, "whiten")
    look.rosy = Self.number(args, "rosy")
    look.sharpen = Self.number(args, "sharpen")
    look.temperature = Self.number(args, "temperature")
    look.glow = Self.number(args, "glow")
    look.contrast = Self.number(args, "contrast")
    look.vibrance = Self.number(args, "vibrance")
    look.lowLight = Self.number(args, "lowLight")
    look.thinFace = Self.number(args, "thinFace")
    look.lipTint = Self.number(args, "lipTint")
    look.lipGloss = Self.number(args, "lipGloss")
    look.eyeDefine = Self.number(args, "eyeDefine")
    look.eyeBrighten = Self.number(args, "eyeBrighten")
    look.contour = Self.number(args, "contour")
    look.highlight = Self.number(args, "highlight")
    // A colour is the one place where a missing value is not the same as a
    // zero: zero would be black lipstick. A caller that sends no shade — an
    // older Dart side, or a hand-rolled channel call — gets the default.
    look.lipShadeR = Self.number(args, "lipShadeR", fallback: 0.88)
    look.lipShadeG = Self.number(args, "lipShadeG", fallback: 0.38)
    look.lipShadeB = Self.number(args, "lipShadeB", fallback: 0.45)
    look.blushShadeR = Self.number(args, "blushShadeR", fallback: 1.0)
    look.blushShadeG = Self.number(args, "blushShadeG", fallback: 0.62)
    look.blushShadeB = Self.number(args, "blushShadeB", fallback: 0.68)

    let budgetValue = args?["frameBudgetMillis"] as? NSNumber
    let budget: Int32 = budgetValue?.int32Value ?? 12

    processor.update(look: look, budget: budget)
  }

  private static func number(
    _ args: [String: Any]?,
    _ key: String,
    fallback: Float = 0
  ) -> Float {
    let value = args?[key] as? NSNumber
    return value?.floatValue ?? fallback
  }
}
