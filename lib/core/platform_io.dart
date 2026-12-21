// lib/core/platform_io.dart
//
// The real, dart:io-backed implementation behind platform.dart's
// conditional export -- selected on every platform that actually has
// dart:io (desktop and mobile alike). See platform.dart for why this
// file must never be imported directly.

import 'dart:io' show Platform;

bool get isDesktop => Platform.isWindows || Platform.isMacOS || Platform.isLinux;
bool get isMobile => Platform.isAndroid || Platform.isIOS;
bool get isIOS => Platform.isIOS;
bool get isAndroid => Platform.isAndroid;
bool get isWindows => Platform.isWindows;
bool get isMacOS => Platform.isMacOS;
bool get isLinux => Platform.isLinux;
String get operatingSystem => Platform.operatingSystem;
