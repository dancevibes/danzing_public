import 'package:dan_z_i_n_g/corrections_feature/dancer_names/dancer_names_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DancerNamesWidget', (tester) async {
    await pumpWidgetPreview(tester, DancerNamesWidget(dancerNames: const []));

    expect(find.byType(DancerNamesWidget), findsOneWidget);
  });
}
