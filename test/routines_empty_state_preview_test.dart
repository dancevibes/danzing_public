import 'package:dan_z_i_n_g/components/routines_empty_state/routines_empty_state_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview RoutinesEmptyStateWidget', (tester) async {
    await pumpWidgetPreview(tester, RoutinesEmptyStateWidget());

    expect(find.byType(RoutinesEmptyStateWidget), findsOneWidget);
  });
}
