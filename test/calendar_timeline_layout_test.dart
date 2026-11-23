import 'package:flutter_test/flutter_test.dart';

import 'package:dan_z_i_n_g/calendar/calendar/calendar_timeline_layout.dart';

void main() {
  const width = 1440.0;
  final day = DateTime(2026, 11, 16);

  group('calendar timeline positioning', () {
    test('positions a timed event by its start and end minutes', () {
      final placement = calendarTimelinePlacement(
        day: day,
        start: DateTime(2026, 11, 16, 9, 30),
        end: DateTime(2026, 11, 16, 11),
        timelineWidth: width,
      )!;

      expect(placement.left, 570);
      expect(placement.width, 90);
    });

    test('clips multi-day events to each applicable day', () {
      final start = DateTime(2026, 11, 16, 23, 30);
      final end = DateTime(2026, 11, 17, 1);
      final firstDay = calendarTimelinePlacement(
        day: day,
        start: start,
        end: end,
        timelineWidth: width,
      )!;
      final secondDay = calendarTimelinePlacement(
        day: day.add(const Duration(days: 1)),
        start: start,
        end: end,
        timelineWidth: width,
      )!;

      expect(firstDay.left, 1410);
      expect(firstDay.width, 30);
      expect(secondDay.left, 0);
      expect(secondDay.width, 60);
    });

    test('gives end-less events a visible marker without inventing time', () {
      final placement = calendarTimelinePlacement(
        day: day,
        start: DateTime(2026, 11, 16, 23, 50),
        end: null,
        timelineWidth: width,
      )!;

      expect(placement.left, 1430);
      expect(placement.width, 10);
    });

    test('renders an all-day marker across the full timeline', () {
      final placement = calendarTimelinePlacement(
        day: day,
        start: day,
        end: null,
        timelineWidth: width,
        isAllDay: true,
      )!;

      expect(placement.left, 0);
      expect(placement.width, width);
    });
  });
}
