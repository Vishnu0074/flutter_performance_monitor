import Cocoa
import FlutterMacOS

public class FlutterPerformanceMonitorPlatformPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "flutter_performance_monitor_platform", binaryMessenger: registrar.messenger)
    let instance = FlutterPerformanceMonitorPlatformPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getMemoryMb":
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
