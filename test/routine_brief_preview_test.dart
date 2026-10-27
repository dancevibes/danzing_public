import 'package:dan_z_i_n_g/routines/routine_brief/routine_brief_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview RoutineBriefWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      RoutineBriefWidget(
        routineRef: previewFirestoreReference('routines', 'preview-routine'),
        invitedUsers: [
          previewFirestoreReference('users', 'preview-user'),
        ],
        routineName: 'Preview Dance Event',
        color: const Color(0xFF1800AD),
      ),
    );

    expect(find.byType(RoutineBriefWidget), findsOneWidget);
  });
}
