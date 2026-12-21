// lib/core/desktop_window_io.dart
//
// The real window_manager-backed implementation behind
// desktop_window.dart's conditional export -- see that file for why
// this one must never be imported directly (window_manager leaks
// dart:io from its own source, same issue as tray_service_io.dart).

import 'package:window_manager/window_manager.dart';

Future<void> initDesktopWindow() async {
  await windowManager.ensureInitialized();
  const windowOptions = WindowOptions(center: true, title: 'Koda');
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}
