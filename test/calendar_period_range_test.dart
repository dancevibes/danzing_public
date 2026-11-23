import 'package:flutter_test/flutter_test.dart';

import '../lib/calendar/calendar/calendar_period_range.dart';

void main() {
  group('CalendarPeriodRange', () {
    test('a week begins Monday and ends exclusively the next Monday', () {
      final range = CalendarPeriodRange.forDate(
        CalendarPeriod.week,
        DateTime(2026, 11, 22),
      );

      expect(range.start, DateTime(2026, 11, 16));
      expect(range.end, DateTime(2026, 11, 23));
    });

    test('month range includes leap day and uses an exclusive next month', () {
      final range = CalendarPeriodRange.forDate(
        CalendarPeriod.month,
        DateTime(2024, 2, 29, 13),
      );

      expect(range.start, DateTime(2024, 2, 1));
      expect(range.end, DateTime(2024, 3, 1));
    });

    test('shifting across a year boundary keeps the selected period', () {
      final range = CalendarPeriodRange.forDate(
        CalendarPeriod.month,
        DateTime(2026, 12, 31),
      ).shift(1);

      expect(range.start, DateTime(2027, 1, 1));
      expect(range.end, DateTime(2027, 2, 1));
    });
  });
}
