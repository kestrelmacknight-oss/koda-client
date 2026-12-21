// lib/core/save_file_io.dart
//
// The real desktop/mobile implementation behind save_file.dart's
// conditional export -- see that file for why this one must never be
// imported directly. file_picker's own saveFile(bytes:) is NOT a safe
// cross-platform substitute for this despite looking like one: as of
// the file_picker version this project pins, macOS throws
// UnsupportedError if bytes is passed at all, and Windows/Linux
// silently ignore it and only return a path -- bytes is only
// meaningful on web. So native platforms still go through the
// original pattern (get a path, then write it with dart:io's File)
// and web gets its own real implementation in save_file_stub.dart.

import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

/// Returns true if [bytes] was written to a user-chosen path, false
/// if they cancelled the save dialog.
Future<bool> saveBytesToDisk({required String fileName, required Uint8List bytes}) async {
  final path = await FilePicker.platform.saveFile(fileName: fileName);
  if (path == null) return false;
  await File(path).writeAsBytes(bytes);
  return true;
}
