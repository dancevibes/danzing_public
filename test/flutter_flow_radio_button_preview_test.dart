import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_radio_button.dart';
import 'package:flutter/material.dart';
import 'package:dan_z_i_n_g/flutter_flow/form_field_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FlutterFlowRadioButton', (tester) async {
    await pumpWidgetPreview(
      tester,
      FlutterFlowRadioButton(
        options: const ['Preview choice'],
        onChanged: (arg0) {},
        controller: FormFieldController<String>('Preview choice'),
        textStyle: const TextStyle(),
        radioButtonColor: const Color(0xFF1800AD),
      ),
    );

    expect(find.byType(FlutterFlowRadioButton), findsOneWidget);
  });
}
