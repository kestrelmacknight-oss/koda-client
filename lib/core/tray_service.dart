// lib/core/tray_service.dart
//
// Persistent system tray icon + close-to-tray behavior
// (Windows/macOS/Linux only -- see platform.dart's isDesktop). Picks
// the real window_manager/tray_manager-backed implementation
// wherever dart:io exists (desktop and mobile alike, though mobile
// never actually calls in -- isDesktop is false there too) and a
// harmless stub on web, which can't import either plugin at all --
// both leak dart:io from their own source, same reasoning as
// platform.dart's own split.
export 'tray_service_stub.dart' if (dart.library.io) 'tray_service_io.dart';
