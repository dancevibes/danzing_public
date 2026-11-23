class CalendarTimelinePlacement {
  const CalendarTimelinePlacement({required this.left, required this.width});

  final double left;
  final double width;
}

CalendarTimelinePlacement? calendarTimelinePlacement({
  required DateTime day,
  required DateTime start,
  required DateTime? end,
  required double timelineWidth,
  bool isAllDay = false,
  double minimumWidth = 36,
}) {
  if (timelineWidth <= 0) return null;
  if (isAllDay) {
    return CalendarTimelinePlacement(left: 0, width: timelineWidth);
  }

  final dayStart = DateTime(day.year, day.month, day.day);
  final dayEnd = DateTime(day.year, day.month, day.day + 1);
  final localStart = start.toLocal();
  final localEnd = end?.toLocal();
  final hasPositiveDuration = localEnd != null && localEnd.isAfter(localStart);
  if (!hasPositiveDuration) {
    if (localStart.isBefore(dayStart) || !localStart.isBefore(dayEnd)) {
      return null;
    }
    final left =
        _minutesSinceDayStart(localStart, dayStart) / 1440 * timelineWidth;
    return CalendarTimelinePlacement(
      left: left,
      width: minimumWidth.clamp(0, timelineWidth - left).toDouble(),
    );
  }

  final clippedStart = localStart.isAfter(dayStart) ? localStart : dayStart;
  final clippedEnd = localEnd.isBefore(dayEnd) ? localEnd : dayEnd;
  if (!clippedEnd.isAfter(clippedStart)) return null;

  final left =
      _minutesSinceDayStart(clippedStart, dayStart) / 1440 * timelineWidth;
  final durationMinutes = clippedEnd.difference(clippedStart).inMinutes;
  final actualWidth = durationMinutes / 1440 * timelineWidth;
  final remainingWidth = timelineWidth - left;
  return CalendarTimelinePlacement(
    left: left,
    width: actualWidth.clamp(
      minimumWidth.clamp(0, remainingWidth).toDouble(),
      remainingWidth,
    ),
  );
}

int _minutesSinceDayStart(DateTime date, DateTime dayStart) =>
    (date.hour * 60 + date.minute).clamp(0, 1440);
