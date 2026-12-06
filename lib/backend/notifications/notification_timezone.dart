import 'package:flutter/services.dart';

const _timeZoneChannel = MethodChannel('danzing/notification_timezone');

Future<String> localIanaTimeZone() async {
  final timeZone = await _timeZoneChannel.invokeMethod<String>(
    'getLocalIanaTimeZone',
  );
  if (timeZone == null || timeZone.isEmpty) {
    throw StateError('The device did not return its local IANA time zone.');
  }
  return timeZone;
}
