#include "cubism_plugin.h"
#include "cubism_bridge.h"

#include <iostream>
#include <memory>

namespace {
std::unique_ptr<CubismBridge> g_bridge;
}

void CubismPluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  g_bridge = std::make_unique<CubismBridge>();
  g_bridge->Initialize();
  // MethodChannel to be added in a later sprint
}
