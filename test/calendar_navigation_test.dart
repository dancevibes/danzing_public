import 'package:flutter_test/flutter_test.dart';

import 'package:dan_z_i_n_g/calendar/calendar/calendar_period_range.dart';

void main() {
  group('calendar density navigation', () {
    test('selecting a date opens its daily calendar view', () {
      final target = CalendarNavigationTarget.day(DateTime(2026, 11, 19, 16));

      expect(target.period, CalendarPeriod.day);
      expect(target.dropdownValue, 'daily');
      expect(target.anchor, DateTime(2026, 11, 19));
    });

    test('selecting a year-view month opens its monthly calendar view', () {
      final target = CalendarNavigationTarget.month(DateTime(2026, 11, 19));

      expect(target.period, CalendarPeriod.month);
      expect(target.dropdownValue, 'monthly');
      expect(target.anchor, DateTime(2026, 11, 1));
    });
  });
}
