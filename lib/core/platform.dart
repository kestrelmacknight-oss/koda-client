// lib/core/platform.dart
//
// desktop_multi_window and window_manager only ship platform
// implementations for Windows/macOS/Linux -- calling either on
// Android/iOS throws MissingPluginException, so any code path that uses
// them (or other desktop-only affordances like screen-source picking)
// must be gated behind this check.
//
// This used to import dart:io's Platform directly, guarded only by a
// runtime `!kIsWeb &&` check -- which doesn't help, since dart:io
// doesn't exist as a library on web at all, so merely importing it
// fails the web build before any runtime check ever gets a chance to
// run. The conditional export below picks the dart:io-backed
// implementation (platform_io.dart) on every platform that actually
// has dart:io -- desktop and mobile alike -- and a harmless stub
// (platform_stub.dart) on web, chosen at compile time, so the web
// build never has to parse dart:io in the first place.
export 'platform_stub.dart' if (dart.library.io) 'platform_io.dart';
