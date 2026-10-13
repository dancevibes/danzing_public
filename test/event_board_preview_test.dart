import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Preview danZING Event Board', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('danZING Event Board Preview'),
          ),
        ),
      ),
    );

    expect(
      find.text('danZING Event Board Preview'),
      findsOneWidget,
    );
  });
}
