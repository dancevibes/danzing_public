import 'package:dan_z_i_n_g/files_feature/class_files_page/class_files_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ClassFilesPageWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      ClassFilesPageWidget(
        routineRef: previewFirestoreReference('routines', 'preview-routine'),
      ),
    );

    expect(find.byType(ClassFilesPageWidget), findsOneWidget);
  });
}
