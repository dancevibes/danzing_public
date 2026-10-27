import 'package:dan_z_i_n_g/auth/firebase_auth/auth_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AuthUserStreamWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      AuthUserStreamWidget(builder: (context) => const SizedBox.shrink()),
    );

    expect(find.byType(AuthUserStreamWidget), findsOneWidget);
  });
}
