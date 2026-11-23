import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dan_z_i_n_g/calendar/calendar/calendar_activity_density.dart';

void main() {
  final day = DateTime(2026, 11, 16);

  CalendarActivityEvent event(
    String id,
    int startHour,
    int endHour, {
    int startDayOffset = 0,
    int endDayOffset = 0,
    bool isAllDay = false,
    bool isCancelled = false,
    bool isDeleted = false,
    String? status,
    String? recurrence,
    List<Object> routineRefs = const [],
  }) => CalendarActivityEvent(
    id: id,
    start: DateTime(2026, 11, 16 + startDayOffset, startHour),
    end: DateTime(2026, 11, 16 + endDayOffset, endHour),
    isAllDay: isAllDay,
    isCancelled: isCancelled,
    isDeleted: isDeleted,
    status: status,
    recurrence: recurrence,
    routineRefs: routineRefs,
  );

  Map<DateTime, CalendarActivityDay> calculate(
    List<CalendarActivityEvent> events, {
    int days = 1,
  }) => calculateCalendarActivity(
    events: events,
    start: day,
    end: day.add(Duration(days: days)),
  );

  group('calendar activity density', () {
    test('weights normalized event count and scheduled time', () {
      final result = calculate([event('one', 9, 10)]).values.single;

      expect(result.eventCount, 1);
      expect(result.scheduledHours, 1);
      expect(result.score, closeTo(15.5, 0.001));
      expect(result.level, CalendarDensityLevel.low);
    });

    test('counts commitments separately and unions overlapping hours', () {
      final result = calculate([
        event('first', 9, 11),
        event('second', 10, 12),
      ]).values.single;

      expect(result.eventCount, 2);
      expect(result.scheduledHours, 3);
      expect(result.score, closeTo(38.5, 0.001));
      expect(result.level, CalendarDensityLevel.moderate);
    });

    test('counts recurring records and ignores routine components', () {
      final result = calculate([
        event(
          'occurrence-1',
          9,
          10,
          recurrence: 'Weekly',
          routineRefs: const ['routine-1'],
        ),
        event('occurrence-2', 11, 12, recurrence: 'Weekly'),
      ]).values.single;

      expect(result.eventCount, 2);
      expect(result.scheduledHours, 2);
    });

    test('splits a multi-day commitment at local midnight', () {
      final results = calculate([
        event('overnight', 23, 1, endDayOffset: 1),
      ], days: 2);

      expect(results[day]!.eventCount, 1);
      expect(results[day]!.scheduledHours, 1);
      expect(results[day.add(const Duration(days: 1))]!.eventCount, 1);
      expect(results[day.add(const Duration(days: 1))]!.scheduledHours, 1);
    });

    test('counts end-less events but assigns no scheduled time', () {
      final result = calculate([
        CalendarActivityEvent(id: 'deadline', start: DateTime(2026, 11, 16, 9)),
      ]).values.single;

      expect(result.eventCount, 1);
      expect(result.scheduledHours, 0);
      expect(result.score, 8);
    });

    test('excludes cancelled and deleted commitments', () {
      final result = calculate([
        event('cancelled-flag', 9, 10, isCancelled: true),
        event('cancelled-status', 10, 11, status: 'cancelled'),
        event('deleted', 11, 12, isDeleted: true),
        event('deleted-status', 12, 13, status: 'deleted'),
        event('active', 13, 14),
      ]).values.single;

      expect(result.eventCount, 1);
      expect(result.scheduledHours, 1);
    });

    test('an all-day marker contributes eight hours for its date', () {
      final result = calculate([
        CalendarActivityEvent(
          id: 'all-day',
          start: DateTime(2026, 11, 16),
          isAllDay: true,
        ),
      ]).values.single;

      expect(result.eventCount, 1);
      expect(result.scheduledHours, 8);
      expect(result.level, CalendarDensityLevel.veryHigh);
    });

    test('normalizes scores to the five approved levels', () {
      expect(calendarDensityLevel(0), CalendarDensityLevel.none);
      expect(calendarDensityLevel(20), CalendarDensityLevel.low);
      expect(calendarDensityLevel(21), CalendarDensityLevel.moderate);
      expect(calendarDensityLevel(40), CalendarDensityLevel.moderate);
      expect(calendarDensityLevel(41), CalendarDensityLevel.high);
      expect(calendarDensityLevel(60), CalendarDensityLevel.high);
      expect(calendarDensityLevel(61), CalendarDensityLevel.veryHigh);
      expect(calendarDensityLevel(100), CalendarDensityLevel.veryHigh);
    });

    test('uses the approved density colors in light and dark modes', () {
      const levels = CalendarDensityLevel.values;
      const light = [
        0xFFF4F1F6,
        0xFFE8D5F1,
        0xFFD2A9E5,
        0xFFAC65CD,
        0xFF8002B4,
      ];
      const dark = [0xFF24212B, 0xFF30283D, 0xFF49365E, 0xFF7653A3, 0xFFA78BFA];

      for (var index = 0; index < levels.length; index++) {
        expect(
          calendarDensityColor(
            levels[index],
            brightness: Brightness.light,
          ).toARGB32(),
          light[index],
        );
        expect(
          calendarDensityColor(
            levels[index],
            brightness: Brightness.dark,
          ).toARGB32(),
          dark[index],
        );
      }
    });
  });
}
