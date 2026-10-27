import 'package:dan_z_i_n_g/components/dzo/dzo_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DzoWidget', (tester) async {
    await pumpWidgetPreview(tester, DzoWidget());

    expect(find.byType(DzoWidget), findsOneWidget);
  });
}
