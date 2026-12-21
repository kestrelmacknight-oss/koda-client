// lib/core/desktop_notifier_stub.dart
//
// Selected by desktop_notifier.dart's conditional export wherever
// local_notifier can't even be imported -- web today. home_screen.dart
// only calls this from behind its own isDesktop check (already false
// on web), so this never actually runs there; it exists purely so
// that call site has something web-safe to import.
Future<void> showDesktopNotification({required String title, required String body}) async {}
