import 'package:dan_z_i_n_g/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview MyApp', (tester) async {
    await pumpWidgetPreview(tester, MyApp());

    expect(find.byType(MyApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Preview NavBarPage', (tester) async {
    await pumpWidgetPreview(
      tester,
      NavBarPage(
        initialPage: 'HomePage',
        page: const SizedBox(
          height: 640,
          child: Center(child: Text('Preview home content')),
        ),
      ),
    );

    expect(find.byType(NavBarPage), findsOneWidget);
    expect(find.text('Preview home content'), findsOneWidget);
  });
}
