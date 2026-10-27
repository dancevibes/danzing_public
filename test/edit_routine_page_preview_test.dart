import 'package:dan_z_i_n_g/routines/edit_routine_page/edit_routine_page_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EditRoutinePageWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      EditRoutinePageWidget(
        routineRef: PreviewDocumentReference(),
        invitedUsers: [PreviewDocumentReference()],
        routineName: 'Preview Dance Event',
        color: const Color(0xFF1800AD),
      ),
    );

    expect(find.byType(EditRoutinePageWidget), findsOneWidget);
  });
}
