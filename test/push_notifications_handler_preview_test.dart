import 'package:dan_z_i_n_g/backend/push_notifications/push_notifications_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview PushNotificationsHandler', (tester) async {
    await pumpWidgetPreview(
      tester,
      PushNotificationsHandler(child: const Text('Preview content')),
    );

    expect(find.byType(PushNotificationsHandler), findsOneWidget);
  });
}
