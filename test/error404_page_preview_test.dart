import 'package:dan_z_i_n_g/pages/error404_page/error404_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview Error404PageWidget', (tester) async {
    await pumpWidgetPreview(tester, Error404PageWidget());

    expect(find.byType(Error404PageWidget), findsOneWidget);
  });
}
