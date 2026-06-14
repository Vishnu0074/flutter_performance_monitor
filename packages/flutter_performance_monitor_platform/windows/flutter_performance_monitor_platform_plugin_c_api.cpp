#include "include/flutter_performance_monitor_platform/flutter_performance_monitor_platform_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "flutter_performance_monitor_platform_plugin.h"

void FlutterPerformanceMonitorPlatformPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  flutter_performance_monitor_platform::FlutterPerformanceMonitorPlatformPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
