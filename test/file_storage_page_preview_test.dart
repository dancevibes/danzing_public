import 'package:dan_z_i_n_g/files_feature/file_storage_page/file_storage_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FileStoragePageWidget', (tester) async {
    await pumpWidgetPreview(tester, FileStoragePageWidget());

    expect(find.byType(FileStoragePageWidget), findsOneWidget);
  });
}
