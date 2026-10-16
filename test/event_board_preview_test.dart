import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dan_z_i_n_g/backend/schema/timeline_events_record.dart';
import 'package:dan_z_i_n_g/calendar/event_board/event_board_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Preview danZING Event Board', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final eventRef = FirebaseFirestore.instance
        .collection('preview')
        .doc('sample')
        .collection('timelineEvents')
        .doc('sample-event');

    final event = TimelineEventsRecord.getDocumentFromData({
      'title': 'Preview Dance Event',
      'start': DateTime(2026, 10, 10, 10),
      'end': DateTime(2026, 10, 10, 12),
      'location': 'Preview Studio',
      'eventBoardEnabled': true,
      'attendeeRefs': <DocumentReference>[],
    }, eventRef);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EventBoardWidget(event: event)),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(EventBoardWidget), findsOneWidget);
    expect(find.text('Preview Dance Event'), findsOneWidget);
  });
}
