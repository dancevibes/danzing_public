import 'package:flutter/material.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_button_tabbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FlutterFlowButtonTabBar', (tester) async {
    await pumpWidgetPreview(
      tester,
      DefaultTabController(
        length: 1,
        child: FlutterFlowButtonTabBar(tabs: const [Tab(text: 'Preview')]),
      ),
    );

    expect(find.byType(FlutterFlowButtonTabBar), findsOneWidget);
  });
}
