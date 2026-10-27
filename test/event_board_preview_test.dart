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

    final eventRef = _PreviewDocumentReference();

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

// ignore: subtype_of_sealed_class
class _PreviewDocumentReference
    implements DocumentReference<Map<String, dynamic>> {
  @override
  CollectionReference<Map<String, dynamic>> collection(String _) =>
      _PreviewCollectionReference();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _PreviewCollectionReference
    implements CollectionReference<Map<String, dynamic>> {
  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) =>
      this;

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      Stream.value(_PreviewQuerySnapshot());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PreviewQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
