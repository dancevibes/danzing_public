import 'package:dan_z_i_n_g/routines/routine_color_picker/routine_color_picker_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview RoutineColorPickerWidget', (tester) async {
    await pumpWidgetPreview(tester, RoutineColorPickerWidget());

    expect(find.byType(RoutineColorPickerWidget), findsOneWidget);
  });
}
