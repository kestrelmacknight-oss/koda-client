// lib/core/save_file_stub.dart
//
// Selected by save_file.dart's conditional export wherever dart:io's
// File can't be used to write the result -- web today. Browsers can
// trigger a download of in-memory bytes, but file_picker's own
// cross-platform saveFile(bytes:) support is inconsistent enough
// across the versions this project has pinned (see save_file_io.dart's
// header) that it isn't safe to lean on here without a real build to
// verify against. Always reports "not saved" for now; callers show
// their own "not available in the browser yet" message on web --
// this is a known, deliberately scoped-out gap for the first web
// release (CSV/ICS export, saving a downloaded attachment), not an
// oversight.
import 'dart:typed_data';

Future<bool> saveBytesToDisk({required String fileName, required Uint8List bytes}) async => false;
