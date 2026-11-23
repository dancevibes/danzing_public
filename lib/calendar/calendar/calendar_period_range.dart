enum CalendarPeriod { day, week, month, year }

class CalendarNavigationTarget {
  const CalendarNavigationTarget({required this.period, required this.anchor});

  final CalendarPeriod period;
  final DateTime anchor;

  factory CalendarNavigationTarget.day(DateTime date) =>
      CalendarNavigationTarget(
        period: CalendarPeriod.day,
        anchor: DateTime(date.year, date.month, date.day),
      );

  factory CalendarNavigationTarget.month(DateTime date) =>
      CalendarNavigationTarget(
        period: CalendarPeriod.month,
        anchor: DateTime(date.year, date.month, 1),
      );

  String get dropdownValue => switch (period) {
    CalendarPeriod.day => 'daily',
    CalendarPeriod.week => 'weekly',
    CalendarPeriod.month => 'monthly',
    CalendarPeriod.year => 'yearly',
  };
}

class CalendarPeriodRange {
  const CalendarPeriodRange({
    required this.period,
    required this.start,
    required this.end,
  });

  final CalendarPeriod period;
  final DateTime start;
  final DateTime end;

  factory CalendarPeriodRange.forDate(CalendarPeriod period, DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = switch (period) {
      CalendarPeriod.day => day,
      CalendarPeriod.week => day.subtract(
        Duration(days: day.weekday - DateTime.monday),
      ),
      CalendarPeriod.month => DateTime(date.year, date.month),
      CalendarPeriod.year => DateTime(date.year),
    };
    final end = switch (period) {
      CalendarPeriod.day => start.add(const Duration(days: 1)),
      CalendarPeriod.week => start.add(const Duration(days: 7)),
      CalendarPeriod.month => DateTime(start.year, start.month + 1),
      CalendarPeriod.year => DateTime(start.year + 1),
    };
    return CalendarPeriodRange(period: period, start: start, end: end);
  }

  CalendarPeriodRange shift(int count) {
    final date = switch (period) {
      CalendarPeriod.day => start.add(Duration(days: count)),
      CalendarPeriod.week => start.add(Duration(days: 7 * count)),
      CalendarPeriod.month => DateTime(start.year, start.month + count, 1),
      CalendarPeriod.year => DateTime(start.year + count, start.month, 1),
    };
    return CalendarPeriodRange.forDate(period, date);
  }

  String get label {
    switch (period) {
      case CalendarPeriod.day:
        return '${start.month}/${start.day}/${start.year}';
      case CalendarPeriod.week:
        final lastDay = end.subtract(const Duration(days: 1));
        return '${start.month}/${start.day} - '
            '${lastDay.month}/${lastDay.day}/${lastDay.year}';
      case CalendarPeriod.month:
        return '${_monthNames[start.month - 1]} ${start.year}';
      case CalendarPeriod.year:
        return '${start.year}';
    }
  }
}

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
