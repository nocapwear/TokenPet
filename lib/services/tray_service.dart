import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/event/app_event.dart';
import '../core/event/event_bus.dart';

/// 托盘菜单回调（仅导航需要外部注入）
void Function(int tabIndex)? onNavigateToTab;

/// 系统托盘服务
class TrayService with TrayListener {
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    try {
      final iconPath = await _generateIcon();
      debugPrint('[Tray] icon: $iconPath');

      try {
        await _tray.setIcon(iconPath);
      } catch (e) {
        debugPrint('[Tray] setIcon failed (non-fatal): $e');
      }
      await _tray.setToolTip('TokenPet Gateway');

      final menu = Menu(items: [
        MenuItem(key: 'open', label: 'Open Main', onClick: (_) => _showMain()),
        MenuItem(key: 'show_pet', label: 'Show Pet', onClick: (_) {
          EventBus.instance.publish(const ProviderOnlineEvent(provider: 'system'));
        }),
        MenuItem(key: 'hide_pet', label: 'Hide Pet', onClick: (_) {
          EventBus.instance.publish(const ProviderOfflineEvent(provider: 'system'));
        }),
        MenuItem(key: 'reset_pet', label: 'Reset Pet', onClick: (_) => _resetPet()),
        MenuItem.separator(),
        MenuItem(key: 'settings', label: 'Settings', onClick: (_) => onNavigateToTab?.call(3)),
        MenuItem.separator(),
        MenuItem(key: 'exit', label: 'Exit', onClick: (_) => _exit()),
      ]);
      await _tray.setContextMenu(menu);

      _tray.addListener(this);

      // 点 X → 隐藏到托盘
      await windowManager.setPreventClose(true);
      windowManager.addListener(_winListener);

      _initialized = true;
      debugPrint('[Tray] initialized');
    } catch (e) {
      debugPrint('[Tray] error: $e');
    }
  }

  /// 生成托盘图标 ICO（含 32x32 RGBA 图像）
  Future<String> _generateIcon() async {
    const w = 32, h = 32;
    // 32-bit BGRA pixel data
    final pixels = <int>[];
    for (int y = h - 1; y >= 0; y--) {
      for (int x = 0; x < w; x++) {
        int r = 0x4F, g = 0x7C, b = 0xFF, a = 0xFF; // blue bg
        if (x < 2 || x >= w - 2 || y < 2 || y >= h - 2) { r = 0xFF; g = 0xFF; b = 0xFF; } // white border
        if (y >= h * 3 / 4 && x >= w / 3 && x <= w * 2 / 3) { r = 0xFF; g = 0xFF; b = 0xFF; } // T crossbar
        if (y >= h / 4 && x >= w / 2 - 3 && x <= w / 2 + 3) { r = 0xFF; g = 0xFF; b = 0xFF; } // T stem
        pixels.addAll([b, g, r, a]);
      }
    }

    final imageData = Uint8List.fromList(pixels);
    const dibSize = 40;
    const andMaskSize = ((w + 31) ~/ 32) * 4 * h;
    const dataSize = dibSize + w * h * 4 + andMaskSize;

    final bb = BytesBuilder();
    // ICO header
    _w16(bb, 0);       // reserved
    _w16(bb, 1);       // type: ICO
    _w16(bb, 1);       // count: 1 image
    // ICO directory entry
    bb.add([w > 255 ? 0 : w]);   // width
    bb.add([h > 255 ? 0 : h]);   // height
    bb.add([0]);                  // palette size
    bb.add([0]);                  // reserved
    _w16(bb, 1);                 // planes
    _w16(bb, 32);                // bpp
    _w32(bb, dataSize);          // image size
    _w32(bb, 22);                // offset (6 + 16 = 22)
    // BMP DIB header + pixels + AND mask
    _w32(bb, dibSize);
    _w32(bb, w);
    _w32(bb, h * 2);    // ICO spec: height × 2 (image + AND mask)
    _w16(bb, 1);
    _w16(bb, 32);
    _w32(bb, 0);
    _w32(bb, 0);
    _w32(bb, 0); _w32(bb, 0);
    _w32(bb, 0); _w32(bb, 0);
    bb.add(imageData);
    // AND mask: all zeros (no transparency)
    bb.add(Uint8List(andMaskSize));

    final dir = Directory('${Directory.systemTemp.path}\\tokenpet');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('${dir.path}\\tray.ico');
    await file.writeAsBytes(bb.toBytes());
    return file.absolute.path;
  }

  static void _w16(BytesBuilder bb, int v) => bb.add([v & 0xFF, (v >> 8) & 0xFF]);
  static void _w32(BytesBuilder bb, int v) => bb.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);

  // ---- WindowListener（独立对象）----
  final _winListener = _WindowCloseListener();

  // ---- TrayListener ----
  @override
  void onTrayIconMouseUp() {
    debugPrint('[Tray] mouseUp → show main');
    _showMain();
  }

  @override
  void onTrayIconMouseDown() {
    debugPrint('[Tray] mouseDown');
    _showMain();
  }

  @override
  void onTrayIconRightMouseUp() {
    debugPrint('[Tray] rightMouseUp');
  }

  // ---- Actions ----
  void _resetPet() {
    debugPrint('[Tray] Reset pet position requested');
    // 后续：通过桌宠窗口 IPC 触发重置
  }

  Future<void> _showMain() async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.restore();
    EventBus.instance.publish(const WindowActivatedEvent());
  }

  Future<void> _exit() async {
    await _tray.destroy();
    await windowManager.setPreventClose(false);
    await windowManager.close();
  }

  void dispose() {
    _tray.removeListener(this);
    windowManager.removeListener(_winListener);
    _tray.destroy();
  }

  TrayManager get _tray => TrayManager.instance;
}

/// 窗口关闭 → 最小化到托盘
class _WindowCloseListener extends WindowListener {
  @override
  void onWindowClose() async {
    debugPrint('[Tray] onWindowClose triggered');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('tray_tip_shown', true);
      await windowManager.hide();
      EventBus.instance.publish(const WindowHiddenEvent());
      debugPrint('[Tray] hidden');
    } catch (e) {
      debugPrint('[Tray] hide error: $e');
    }
  }
}
