#pragma once

#include <string>

// TokenPet Native Engine - Cubism Bridge
// All future Cubism SDK capabilities are implemented here.
class CubismBridge {
 public:
  CubismBridge();
  ~CubismBridge();

  bool Initialize();
  void Shutdown();
  bool IsInitialized() const;

 private:
  bool initialized_ = false;
};
