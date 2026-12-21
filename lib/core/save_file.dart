// lib/core/save_file.dart
//
// Writing a picked save-path to disk needs dart:io's File, which
// doesn't exist on web -- same issue as platform.dart's own split.
// Any code that wants to save in-memory bytes to a user-chosen
// location goes through this facade instead of combining
// FilePicker.platform.saveFile with File directly.
export 'save_file_stub.dart' if (dart.library.io) 'save_file_io.dart';
