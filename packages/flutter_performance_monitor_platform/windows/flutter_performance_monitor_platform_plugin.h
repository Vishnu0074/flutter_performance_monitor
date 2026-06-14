#ifndef FLUTTER_PLUGIN_FLUTTER_PERFORMANCE_MONITOR_PLATFORM_PLUGIN_H_
#define FLUTTER_PLUGIN_FLUTTER_PERFORMANCE_MONITOR_PLATFORM_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace flutter_performance_monitor_platform {

class FlutterPerformanceMonitorPlatformPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  FlutterPerformanceMonitorPlatformPlugin();

  virtual ~FlutterPerformanceMonitorPlatformPlugin();

  // Disallow copy and assign.
  FlutterPerformanceMonitorPlatformPlugin(const FlutterPerformanceMonitorPlatformPlugin&) = delete;
  FlutterPerformanceMonitorPlatformPlugin& operator=(const FlutterPerformanceMonitorPlatformPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace flutter_performance_monitor_platform

#endif  // FLUTTER_PLUGIN_FLUTTER_PERFORMANCE_MONITOR_PLATFORM_PLUGIN_H_
