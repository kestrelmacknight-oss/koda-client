// lib/core/desktop_notifier.dart
//
// local_notifier itself (not just its usage) leaks dart:io from its
// own source -- see platform.dart's header for the same issue. Any
// code that needs a native OS notification goes through this facade
// instead of importing the package directly, so a web build never
// has to parse it. Call sites stay gated behind isDesktop regardless;
// the stub exists only so they have something web-safe to import.
export 'desktop_notifier_stub.dart' if (dart.library.io) 'desktop_notifier_io.dart';
