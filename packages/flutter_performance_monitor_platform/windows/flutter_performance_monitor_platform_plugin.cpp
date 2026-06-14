#include "flutter_performance_monitor_platform_plugin.h"

// This must be included before many other Windows headers.
#include <windows.h>

// For getPlatformVersion; remove unless needed for your plugin implementation.
#include <VersionHelpers.h>

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <sstream>

namespace flutter_performance_monitor_platform {

// static
void FlutterPerformanceMonitorPlatformPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "flutter_performance_monitor_platform",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<FlutterPerformanceMonitorPlatformPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

FlutterPerformanceMonitorPlatformPlugin::FlutterPerformanceMonitorPlatformPlugin() {}

FlutterPerformanceMonitorPlatformPlugin::~FlutterPerformanceMonitorPlatformPlugin() {}

void FlutterPerformanceMonitorPlatformPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (method_call.method_name().compare("getMemoryMb") == 0) {
    result->Success();
  } else {
    result->NotImplemented();
  }
}

}  // namespace flutter_performance_monitor_platform
