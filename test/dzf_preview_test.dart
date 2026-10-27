import 'package:dan_z_i_n_g/components/dzf/dzf_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DzfWidget', (tester) async {
    await pumpWidgetPreview(tester, DzfWidget());

    expect(find.byType(DzfWidget), findsOneWidget);
  });
}
