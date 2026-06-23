#include "cubism_bridge.h"

#include <iostream>

CubismBridge::CubismBridge() {}

CubismBridge::~CubismBridge() {
  Shutdown();
}

bool CubismBridge::Initialize() {
  if (initialized_) return true;
  std::cout << "[Cubism] Native Ready." << std::endl;
  initialized_ = true;
  return true;
}

void CubismBridge::Shutdown() {
  if (!initialized_) return;
  std::cout << "[Cubism] Shutdown." << std::endl;
  initialized_ = false;
}

bool CubismBridge::IsInitialized() const {
  return initialized_;
}
