import Flutter
import UIKit
import Darwin

public class FlutterPerformanceMonitorPlatformPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "flutter_performance_monitor_platform",
      binaryMessenger: registrar.messenger()
    )
    let instance = FlutterPerformanceMonitorPlatformPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getMemoryMb":
      result(getMemoryMb())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func getMemoryMb() -> Double? {
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(
      MemoryLayout<mach_task_basic_info>.size / MemoryLayout<integer_t>.size
    )

    let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
        task_info(
          mach_task_self_,
          task_flavor_t(MACH_TASK_BASIC_INFO),
          $0,
          &count
        )
      }
    }

    guard kerr == KERN_SUCCESS else {
      return nil
    }

    let residentBytes = Double(info.resident_size)
    return residentBytes / (1024.0 * 1024.0)
  }
}
