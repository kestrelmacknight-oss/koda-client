// lib/core/platform_stub.dart
//
// Selected by platform.dart's conditional export wherever dart:io
// doesn't exist at all -- web today. There's no Platform.isX to ask
// on the web, and nothing here needs one: web is never desktop,
// mobile, iOS, or Android in the sense every call site of these
// getters cares about (gating desktop-only window chrome/tray, or
// mobile-only push registration).

bool get isDesktop => false;
bool get isMobile => false;
bool get isIOS => false;
bool get isAndroid => false;
bool get isWindows => false;
bool get isMacOS => false;
bool get isLinux => false;
String get operatingSystem => 'web';
