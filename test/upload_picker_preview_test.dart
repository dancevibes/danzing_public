import 'package:dan_z_i_n_g/files_feature/upload_picker/upload_picker_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview UploadPickerWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      UploadPickerWidget(routineRef: PreviewDocumentReference()),
    );

    expect(find.byType(UploadPickerWidget), findsOneWidget);
  });
}
