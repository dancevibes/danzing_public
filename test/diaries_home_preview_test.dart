import 'package:dan_z_i_n_g/diaries/diaries_home/diaries_home_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DiariesHomeWidget', (tester) async {
    await pumpWidgetPreview(tester, DiariesHomeWidget());

    expect(find.byType(DiariesHomeWidget), findsOneWidget);
  });
}
