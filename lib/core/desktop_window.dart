// lib/core/desktop_window.dart
//
// window_manager itself (not just its usage) leaks dart:io from its
// own source -- see platform.dart's header for the same issue. Any
// code that needs window_manager's API goes through this facade
// instead of importing the package directly, so a web build (where
// dart:io doesn't exist at all) never has to parse it. Call sites
// stay gated behind isDesktop regardless; the stub exists only so
// they have something web-safe to import and call.
export 'desktop_window_stub.dart' if (dart.library.io) 'desktop_window_io.dart';
