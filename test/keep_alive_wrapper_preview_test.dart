import 'package:dan_z_i_n_g/flutter_flow/keep_alive_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview KeepAliveWidgetWrapper', (tester) async {
    await pumpWidgetPreview(
      tester,
      KeepAliveWidgetWrapper(builder: (context) => const SizedBox.shrink()),
    );

    expect(find.byType(KeepAliveWidgetWrapper), findsOneWidget);
  });
}
