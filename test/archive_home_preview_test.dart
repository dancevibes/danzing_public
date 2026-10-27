import 'package:dan_z_i_n_g/archive_feature/archive_home/archive_home_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ArchiveHomeWidget', (tester) async {
    await pumpWidgetPreview(tester, ArchiveHomeWidget());

    expect(find.byType(ArchiveHomeWidget), findsOneWidget);
  });
}
