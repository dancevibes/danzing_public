import 'package:dan_z_i_n_g/custom_code/widgets/top_corrections_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview TopCorrectionsWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      TopCorrectionsWidget(width: 360, height: 800),
    );

    expect(find.byType(TopCorrectionsWidget), findsOneWidget);
  });
}
