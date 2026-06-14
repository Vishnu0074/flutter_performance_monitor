#include "include/flutter_performance_monitor_platform/flutter_performance_monitor_platform_plugin.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <sys/utsname.h>

#include <cstring>

#include "flutter_performance_monitor_platform_plugin_private.h"

#define FLUTTER_PERFORMANCE_MONITOR_PLATFORM_PLUGIN(obj) \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), flutter_performance_monitor_platform_plugin_get_type(), \
                              FlutterPerformanceMonitorPlatformPlugin))

struct _FlutterPerformanceMonitorPlatformPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(FlutterPerformanceMonitorPlatformPlugin, flutter_performance_monitor_platform_plugin, g_object_get_type())

// Called when a method call is received from Flutter.
static void flutter_performance_monitor_platform_plugin_handle_method_call(
    FlutterPerformanceMonitorPlatformPlugin* self,
    FlMethodCall* method_call) {
  g_autoptr(FlMethodResponse) response = nullptr;

  const gchar* method = fl_method_call_get_name(method_call);

  if (strcmp(method, "getMemoryMb") == 0) {
    g_autoptr(FlValue) null_value = fl_value_new_null();
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(null_value));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
}

FlMethodResponse* get_platform_version() {
  struct utsname uname_data = {};
  uname(&uname_data);
  g_autofree gchar *version = g_strdup_printf("Linux %s", uname_data.version);
  g_autoptr(FlValue) result = fl_value_new_string(version);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static void flutter_performance_monitor_platform_plugin_dispose(GObject* object) {
  G_OBJECT_CLASS(flutter_performance_monitor_platform_plugin_parent_class)->dispose(object);
}

static void flutter_performance_monitor_platform_plugin_class_init(FlutterPerformanceMonitorPlatformPluginClass* klass) {
  G_OBJECT_CLASS(klass)->dispose = flutter_performance_monitor_platform_plugin_dispose;
}

static void flutter_performance_monitor_platform_plugin_init(FlutterPerformanceMonitorPlatformPlugin* self) {}

static void method_call_cb(FlMethodChannel* channel, FlMethodCall* method_call,
                           gpointer user_data) {
  FlutterPerformanceMonitorPlatformPlugin* plugin = FLUTTER_PERFORMANCE_MONITOR_PLATFORM_PLUGIN(user_data);
  flutter_performance_monitor_platform_plugin_handle_method_call(plugin, method_call);
}

void flutter_performance_monitor_platform_plugin_register_with_registrar(FlPluginRegistrar* registrar) {
  FlutterPerformanceMonitorPlatformPlugin* plugin = FLUTTER_PERFORMANCE_MONITOR_PLATFORM_PLUGIN(
      g_object_new(flutter_performance_monitor_platform_plugin_get_type(), nullptr));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel =
      fl_method_channel_new(fl_plugin_registrar_get_messenger(registrar),
                            "flutter_performance_monitor_platform",
                            FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel, method_call_cb,
                                            g_object_ref(plugin),
                                            g_object_unref);

  g_object_unref(plugin);
}
