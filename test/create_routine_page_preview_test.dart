import 'package:dan_z_i_n_g/routines/create_routine_page/create_routine_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CreateRoutinePageWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      CreateRoutinePageWidget(),
      withRouter: true,
    );

    expect(find.byType(CreateRoutinePageWidget), findsOneWidget);
  });
}
