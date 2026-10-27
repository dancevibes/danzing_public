import 'package:flutter/material.dart';
import 'package:dan_z_i_n_g/calendar/event_form_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EventTypeSelector', (tester) async {
    await pumpWidgetPreview(
      tester,
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EventTypeSelector(
              selectedType: 'performance',
              onSelected: _ignoreEventType,
            ),
            SizedBox(height: 20),
            EventTimeDurationPicker(
              start: DateTime(2026, 10, 10, 10),
              durationMinutes: 120,
              onChooseStart: _ignoreChooseStart,
              onDurationChanged: _ignoreDuration,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(EventTypeSelector), findsOneWidget);
    expect(find.byType(EventTimeDurationPicker), findsOneWidget);
  });
}

void _ignoreEventType(String _) {}

Future<void> _ignoreChooseStart() async {}

void _ignoreDuration(int _) {}
