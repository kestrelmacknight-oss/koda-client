// lib/core/self_update.dart
//
// Downloading and launching a desktop installer needs dart:io's
// File/Directory/Process/exit, none of which exist on web -- same
// issue as platform.dart's own split. Picks the real implementation
// wherever dart:io exists (desktop and mobile alike, though mobile's
// canSelfUpdate is already false -- Windows only) and a stub on web.
export 'self_update_stub.dart' if (dart.library.io) 'self_update_io.dart';
