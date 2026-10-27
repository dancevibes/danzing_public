import 'package:dan_z_i_n_g/corrections_feature/class_classify/class_classify_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ClassClassifyWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      ClassClassifyWidget(correctionItem: 'Preview content'),
    );

    expect(find.byType(ClassClassifyWidget), findsOneWidget);
  });
}
