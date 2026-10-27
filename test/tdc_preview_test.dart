import 'package:dan_z_i_n_g/components/tdc/tdc_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview TdcWidget', (tester) async {
    await pumpWidgetPreview(tester, TdcWidget());

    expect(find.byType(TdcWidget), findsOneWidget);
  });
}
