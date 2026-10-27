import 'package:dan_z_i_n_g/components/files_empty_state/files_empty_state_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FilesEmptyStateWidget', (tester) async {
    await pumpWidgetPreview(tester, FilesEmptyStateWidget());

    expect(find.byType(FilesEmptyStateWidget), findsOneWidget);
  });
}
