// lib/core/desktop_window_stub.dart
//
// Selected by desktop_window.dart's conditional export wherever
// window_manager can't even be imported -- web today. main.dart only
// ever calls initDesktopWindow() inside its own `if (isDesktop)`
// block, which is already false on web, so this never actually runs
// there; it exists purely so that block still has something web-safe
// to import and call.
Future<void> initDesktopWindow() async {}
