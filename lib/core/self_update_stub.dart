// lib/core/self_update_stub.dart
//
// Selected by self_update.dart's conditional export wherever dart:io
// (File/Directory/Process/exit) doesn't exist -- web today. A web
// build has no installer to download and run at all; the browser
// itself is what gets updated, on refresh, by whatever's deployed.
// canSelfUpdate always reports false, so update_nudge.dart's
// browser-download fallback path is what runs there instead.

enum SelfUpdateStep { downloading, verifying, launching }

class SelfUpdateException implements Exception {
  final String message;
  SelfUpdateException(this.message);
  @override
  String toString() => message;
}

class SelfUpdate {
  SelfUpdate._();

  static bool canSelfUpdate({required String? platformDownloadUrl, required String? platformSha256}) =>
      false;

  static Future<void> downloadAndLaunch(
    String url,
    String expectedSha256, {
    required void Function(SelfUpdateStep step, double? progress) onProgress,
  }) async {
    throw SelfUpdateException('Self-update is not available in the browser.');
  }
}
