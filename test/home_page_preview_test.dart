import 'package:dan_z_i_n_g/pages/home_page/home_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview HomePageWidget', (tester) async {
    await pumpWidgetPreview(tester, HomePageWidget());

    expect(find.byType(HomePageWidget), findsOneWidget);
  });
}
