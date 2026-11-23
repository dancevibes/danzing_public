import 'dart:math' as math;

import 'package:flutter/material.dart';

enum CalendarDensityLevel { none, low, moderate, high, veryHigh }

class CalendarActivityEvent {
  const CalendarActivityEvent({
    required this.id,
    required this.start,
    this.end,
    this.isAllDay = false,
    this.isCancelled = false,
    this.isDeleted = false,
    this.status,
    this.recurrence,
    this.routineRefs = const [],
  });

  final String id;
  final DateTime start;
  final DateTime? end;
  final bool isAllDay;
  final bool isCancelled;
  final bool isDeleted;
  final String? status;
  final String? recurrence;
  final List<Object> routineRefs;
}

class CalendarActivityDay {
  const CalendarActivityDay({
    required this.date,
    required this.eventCount,
    required this.scheduledHours,
    required this.score,
    required this.level,
  });

  final DateTime date;
  final int eventCount;
  final double scheduledHours;
  final double score;
  final CalendarDensityLevel level;
}

class _DayActivity {
  int eventCount = 0;
  final List<_TimeInterval> intervals = [];
}

class _TimeInterval {
  const _TimeInterval(this.start, this.end);

  final DateTime start;
  final DateTime end;
}

Map<DateTime, CalendarActivityDay> calculateCalendarActivity({
  required Iterable<CalendarActivityEvent> events,
  required DateTime start,
  required DateTime end,
}) {
  final firstDay = _startOfDay(start.toLocal());
  final endDay = _startOfDay(end.toLocal());
  final daily = <DateTime, _DayActivity>{};
  for (
    var day = firstDay;
    day.isBefore(endDay);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    daily[day] = _DayActivity();
  }

  for (final event in events) {
    if (_isExcluded(event)) continue;
    final eventStart = event.start.toLocal();
    final eventEnd = event.end?.toLocal();
    if (eventEnd == null || !eventEnd.isAfter(eventStart)) {
      final day = _startOfDay(eventStart);
      final activity = daily[day];
      if (activity == null) continue;
      activity.eventCount++;
      if (event.isAllDay) {
        activity.intervals.add(_allDayInterval(day));
      }
      continue;
    }

    final clippedStart = eventStart.isAfter(firstDay) ? eventStart : firstDay;
    final clippedEnd = eventEnd.isBefore(end) ? eventEnd : end;
    if (!clippedEnd.isAfter(clippedStart)) continue;

    for (
      var day = _startOfDay(clippedStart);
      day.isBefore(clippedEnd) && day.isBefore(endDay);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      final activity = daily[day];
      if (activity == null) continue;
      activity.eventCount++;
      if (event.isAllDay) {
        activity.intervals.add(_allDayInterval(day));
      } else {
        final nextDay = DateTime(day.year, day.month, day.day + 1);
        final intervalStart = eventStart.isAfter(day) ? eventStart : day;
        final intervalEnd = eventEnd.isBefore(nextDay) ? eventEnd : nextDay;
        if (intervalEnd.isAfter(intervalStart)) {
          activity.intervals.add(_TimeInterval(intervalStart, intervalEnd));
        }
      }
    }
  }

  return {
    for (final entry in daily.entries)
      entry.key: _activityForDay(entry.key, entry.value),
  };
}

bool _isExcluded(CalendarActivityEvent event) =>
    event.isCancelled ||
    event.isDeleted ||
    event.status?.toLowerCase() == 'cancelled' ||
    event.status?.toLowerCase() == 'canceled' ||
    event.status?.toLowerCase() == 'deleted';

DateTime _startOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day);

_TimeInterval _allDayInterval(DateTime day) =>
    _TimeInterval(day, day.add(const Duration(hours: 8)));

CalendarActivityDay _activityForDay(DateTime date, _DayActivity activity) {
  final sortedIntervals = activity.intervals
    ..sort((a, b) => a.start.compareTo(b.start));
  var totalMicroseconds = 0;
  DateTime? intervalStart;
  DateTime? intervalEnd;
  for (final interval in sortedIntervals) {
    final currentEnd = intervalEnd;
    if (intervalStart == null ||
        currentEnd == null ||
        interval.start.isAfter(currentEnd)) {
      if (intervalStart != null && currentEnd != null) {
        totalMicroseconds += currentEnd
            .difference(intervalStart)
            .inMicroseconds;
      }
      intervalStart = interval.start;
      intervalEnd = interval.end;
    } else if (interval.end.isAfter(currentEnd)) {
      intervalEnd = interval.end;
    }
  }
  final lastStart = intervalStart;
  final lastEnd = intervalEnd;
  if (lastStart != null && lastEnd != null) {
    totalMicroseconds += lastEnd.difference(lastStart).inMicroseconds;
  }

  final hours = totalMicroseconds / Duration.microsecondsPerHour;
  final countScore = math.min(100.0, activity.eventCount / 5 * 100);
  final timeScore = math.min(100.0, hours / 8 * 100);
  final score = countScore * 0.4 + timeScore * 0.6;
  return CalendarActivityDay(
    date: date,
    eventCount: activity.eventCount,
    scheduledHours: hours,
    score: score,
    level: calendarDensityLevel(score),
  );
}

CalendarDensityLevel calendarDensityLevel(double score) {
  if (score <= 0) return CalendarDensityLevel.none;
  if (score <= 20) return CalendarDensityLevel.low;
  if (score <= 40) return CalendarDensityLevel.moderate;
  if (score <= 60) return CalendarDensityLevel.high;
  return CalendarDensityLevel.veryHigh;
}

Color calendarDensityColor(
  CalendarDensityLevel level, {
  required Brightness brightness,
}) {
  final isDark = brightness == Brightness.dark;
  return switch ((isDark, level)) {
    (false, CalendarDensityLevel.none) => const Color(0xFFF4F1F6),
    (false, CalendarDensityLevel.low) => const Color(0xFFE8D5F1),
    (false, CalendarDensityLevel.moderate) => const Color(0xFFD2A9E5),
    (false, CalendarDensityLevel.high) => const Color(0xFFAC65CD),
    (false, CalendarDensityLevel.veryHigh) => const Color(0xFF8002B4),
    (true, CalendarDensityLevel.none) => const Color(0xFF24212B),
    (true, CalendarDensityLevel.low) => const Color(0xFF30283D),
    (true, CalendarDensityLevel.moderate) => const Color(0xFF49365E),
    (true, CalendarDensityLevel.high) => const Color(0xFF7653A3),
    (true, CalendarDensityLevel.veryHigh) => const Color(0xFFA78BFA),
  };
}
