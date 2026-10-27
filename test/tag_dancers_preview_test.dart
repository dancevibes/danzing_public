import 'package:dan_z_i_n_g/corrections_feature/tag_dancers/tag_dancers_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview TagDancersWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      TagDancersWidget(routineRef: PreviewDocumentReference()),
    );

    expect(find.byType(TagDancersWidget), findsOneWidget);
  });
}
