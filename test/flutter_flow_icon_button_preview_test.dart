import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FlutterFlowIconButton', (tester) async {
    await pumpWidgetPreview(
      tester,
      FlutterFlowIconButton(
        icon: const Icon(Icons.favorite_border_rounded),
      ),
    );

    expect(find.byType(FlutterFlowIconButton), findsOneWidget);
  });
}
