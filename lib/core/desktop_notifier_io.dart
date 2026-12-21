// lib/core/desktop_notifier_io.dart
//
// The real local_notifier-backed implementation behind
// desktop_notifier.dart's conditional export -- see that file for why
// this one must never be imported directly (local_notifier leaks
// dart:io from its own source, same issue as tray_service_io.dart).

import 'package:local_notifier/local_notifier.dart';

Future<void> showDesktopNotification({required String title, required String body}) async {
  final notification = LocalNotification(title: title, body: body);
  notification.show();
}
