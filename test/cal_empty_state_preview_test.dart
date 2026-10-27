import 'package:dan_z_i_n_g/components/cal_empty_state/cal_empty_state_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CalEmptyStateWidget', (tester) async {
    await pumpWidgetPreview(tester, CalEmptyStateWidget());

    expect(find.byType(CalEmptyStateWidget), findsOneWidget);
  });
}
