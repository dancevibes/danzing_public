import 'package:dan_z_i_n_g/routines/routine_change/routine_change_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview RoutineChangeWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      RoutineChangeWidget(
        routineRef: PreviewDocumentReference(),
        routineName: 'Preview Dance Event',
        invitedUsers: [PreviewDocumentReference()],
        color: const Color(0xFF1800AD),
      ),
    );

    expect(find.byType(RoutineChangeWidget), findsOneWidget);
  });
}
