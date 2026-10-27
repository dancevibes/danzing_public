import 'package:dan_z_i_n_g/components/archive_empty_state/archive_empty_state_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ArchiveEmptyStateWidget', (tester) async {
    await pumpWidgetPreview(tester, ArchiveEmptyStateWidget());

    expect(find.byType(ArchiveEmptyStateWidget), findsOneWidget);
  });
}
