// lib/core/tray_service_stub.dart
//
// Selected by tray_service.dart's conditional export wherever
// window_manager/tray_manager can't even be imported -- web today
// (see tray_service_io.dart's header). There's no system tray or
// window chrome on the web at all, so every call here is a harmless
// no-op; main.dart and settings_screen.dart call through this facade
// either way so they don't need their own platform checks.
import 'package:shared_preferences/shared_preferences.dart';

const _closeToTrayKey = 'koda_close_to_tray';

class TrayService {
  TrayService._();
  static final TrayService instance = TrayService._();

  /// Mirrors tray_service_io.dart's default (true) even though there's
  /// no tray to close to here -- Settings > Desktop still reads this
  /// value, and it should agree with what a desktop build would show
  /// before ever toggling it, rather than silently disagreeing.
  Future<bool> getCloseToTrayEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_closeToTrayKey) ?? true;
  }

  Future<void> setCloseToTrayEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_closeToTrayKey, value);
  }

  Future<void> init() async {}
}
