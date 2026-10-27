import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_choice_chips.dart';
import 'package:dan_z_i_n_g/flutter_flow/form_field_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FlutterFlowChoiceChips', (tester) async {
    await pumpWidgetPreview(
      tester,
      FlutterFlowChoiceChips(
        options: const [ChipData('Preview choice')],
        onChanged: (arg0) {},
        controller: FormFieldController<List<String>>(['Preview choice']),
        selectedChipStyle: const ChipStyle(),
        unselectedChipStyle: const ChipStyle(),
        chipSpacing: 1.0,
        multiselect: false,
      ),
    );

    expect(find.byType(FlutterFlowChoiceChips), findsOneWidget);
  });
}
