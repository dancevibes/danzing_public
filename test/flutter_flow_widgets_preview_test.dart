import 'package:flutter/material.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FFButtonWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FFButtonWidget(
            text: 'Preview action',
            onPressed: _ignorePressed,
            options: FFButtonOptions(),
          ),
          SizedBox(height: 12),
          FFFocusIndicator(child: Text('Preview focus target')),
        ],
      ),
    );

    expect(find.byType(FFButtonWidget), findsOneWidget);
    expect(find.byType(FFFocusIndicator), findsOneWidget);
  });
}

void _ignorePressed() {}
