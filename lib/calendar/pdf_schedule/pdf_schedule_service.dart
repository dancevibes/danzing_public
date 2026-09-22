import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class ParsedScheduleEvent {
  const ParsedScheduleEvent({
    required this.title,
    required this.start,
    required this.end,
    this.studio,
    this.competitionNumber,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final String? studio;
  final String? competitionNumber;

  String get deduplicationKey =>
      '${start.toIso8601String()}|${end.toIso8601String()}|'
      '${title.toLowerCase().trim()}|${competitionNumber ?? ''}';
}

class PdfScheduleParseResult {
  const PdfScheduleParseResult({
    required this.events,
    required this.studios,
    required this.hasUnscheduledRows,
  });

  final List<ParsedScheduleEvent> events;
  final Set<String> studios;
  final bool hasUnscheduledRows;
}

class PdfScheduleService {
  static Future<PdfScheduleParseResult> parse(
    Uint8List bytes, {
    String? studioFilter,
    DateTime? defaultDate,
  }) async {
    final document = PdfDocument(inputBytes: bytes);
    try {
      final text = PdfTextExtractor(document).extractText();
      return parseText(
        text,
        studioFilter: studioFilter,
        defaultDate: defaultDate,
      );
    } finally {
      document.dispose();
    }
  }

  static PdfScheduleParseResult parseText(
    String text, {
    String? studioFilter,
    DateTime? defaultDate,
  }) {
    final lines = text
        .replaceAll('\u00a0', ' ')
        .replaceAll('\uFFFD', '')
        .split(RegExp(r'\r?\n'))
        .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final datePattern = RegExp(
      r'(?:(?:Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday)'
      r'\s*[,\-]?\s*)?'
      r'(January|February|March|April|May|June|July|August|September|'
      r'October|November|December)\s+(\d{1,2}),?\s+(\d{4})',
      caseSensitive: false,
    );
    final timePattern =
        RegExp(r'\b(\d{1,2}:\d{2})\s*(AM|PM)?\b', caseSensitive: false);
    final events = <ParsedScheduleEvent>[];
    final studios = <String>{};
    DateTime? currentDate;
    String? currentStudio;
    var hasUnscheduledRows = false;

    void addEvent({
      required String title,
      required DateTime date,
      required DateTime time,
      String? studio,
      String? number,
    }) {
      final normalizedTitle = _cleanTitle(title, '');
      if (normalizedTitle.isEmpty || _isNonEventTitle(normalizedTitle)) return;
      if (studio != null) studios.add(studio);
      if (studioFilter != null &&
          studio != null &&
          !_sameName(studio, studioFilter)) {
        return;
      }
      final start = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      events.add(ParsedScheduleEvent(
        title: normalizedTitle,
        start: start,
        end: start.add(const Duration(minutes: 3)),
        studio: studio,
        competitionNumber: number,
      ));
    }

    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      final dateMatch = datePattern.firstMatch(line);
      if (dateMatch != null) {
        currentDate = DateFormat('MMMM d yyyy').parse(
          '${dateMatch.group(1)} ${dateMatch.group(2)} ${dateMatch.group(3)}',
        );
      }
      final studioMatch = RegExp(
        r'(?:studio|school)\s*(?:name)?\s*:\s*(.+)$',
        caseSensitive: false,
      ).firstMatch(line);
      if (studioMatch != null && !line.toLowerCase().contains('studio id')) {
        currentStudio = studioMatch.group(1)!.trim();
        studios.add(currentStudio);
      }
      if (currentStudio == null &&
          index < 6 &&
          RegExp(r'(dance|studio|school|collective|academy)',
                  caseSensitive: false)
              .hasMatch(line) &&
          !line.toLowerCase().contains('at a glance')) {
        currentStudio = line;
        studios.add(line);
      }

      final timeMatch = timePattern.firstMatch(line);
      if (timeMatch == null) {
        // The alternate report lists show order, title, dancer, style, then
        // time and studio on separate lines.
        if (RegExp(r'^\d+$').hasMatch(line) && index + 1 < lines.length) {
          final date = currentDate ?? defaultDate;
          final timeIndex = _nextTimeIndex(lines, index + 1, timePattern);
          if (date != null && timeIndex != null) {
            final time =
                _parseTime(timePattern.firstMatch(lines[timeIndex])!.group(0)!);
            final title = lines[index + 1];
            final studio = _nextStudio(lines, timeIndex);
            addEvent(
              title: title,
              date: date,
              time: time,
              studio: studio,
              number: line,
            );
          } else {
            hasUnscheduledRows = true;
          }
        }
        continue;
      }
      final time = _parseTime(timeMatch.group(0)!);
      if (timeMatch.group(2) == null && _hasPreviousShowOrder(lines, index)) {
        continue;
      }
      final date = currentDate ?? defaultDate;
      if (date == null) {
        hasUnscheduledRows = true;
        continue;
      }
      var title = line.substring(0, timeMatch.start).trim();
      var number = _extractCompetitionNumber(line.substring(timeMatch.end));
      if (title.isEmpty && index + 1 < lines.length) {
        title = lines[index + 1];
        number ??= _extractCompetitionNumber(
            index + 2 < lines.length ? lines[index + 2] : '');
      }
      if (title.isEmpty) {
        // Competition-wide reports put the routine title before the time.
        for (var previous = index - 1; previous >= 0; previous--) {
          if (RegExp(r'^\d+$').hasMatch(lines[previous])) {
            if (previous + 1 < index) title = lines[previous + 1];
            break;
          }
        }
      }
      final eventStudio =
          _extractInlineStudio(line) ?? _nextStudio(lines, index);
      addEvent(
        title: title,
        date: date,
        time: time,
        studio: eventStudio ?? currentStudio,
        number: number,
      );
    }

    final unique = <String, ParsedScheduleEvent>{};
    for (final event in events) {
      unique[event.deduplicationKey] = event;
    }
    return PdfScheduleParseResult(
      events: unique.values.toList(),
      studios: studios,
      hasUnscheduledRows: hasUnscheduledRows,
    );
  }

  static DateTime _parseTime(String value) {
    final normalized = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    final parsed = normalized.toUpperCase().contains('AM') ||
            normalized.toUpperCase().contains('PM')
        ? DateFormat('h:mm a').parse(normalized)
        : DateFormat('H:mm').parse(normalized);
    return DateTime(0, 1, 1, parsed.hour, parsed.minute);
  }

  static int? _nextTimeIndex(
    List<String> lines,
    int start,
    RegExp timePattern,
  ) {
    for (var index = start;
        index < lines.length && index < start + 12;
        index++) {
      if (timePattern.hasMatch(lines[index])) return index;
    }

    return null;
  }

  static bool _hasPreviousShowOrder(List<String> lines, int index) {
    for (var previous = index - 1;
        previous >= 0 && previous >= index - 10;
        previous--) {
      if (RegExp(r'^\d+$').hasMatch(lines[previous])) return true;
    }
    return false;
  }

  static String? _nextStudio(List<String> lines, int index) {
    for (var next = index + 1;
        next < lines.length && next < index + 5;
        next++) {
      final value = lines[next];
      if (RegExp(r'^(Room|Stage|[A-Z])$', caseSensitive: false)
              .hasMatch(value) ||
          RegExp(r'^\d+$').hasMatch(value)) {
        continue;
      }
      if (RegExp(r'(dance|studio|school|collective|academy)',
              caseSensitive: false)
          .hasMatch(value)) {
        return value;
      }
    }
    return null;
  }

  static String _cleanTitle(String beforeTime, String afterTime) {
    var title = beforeTime;
    if (title.isEmpty) {
      title = afterTime.split(RegExp(r'\s+\d+\s*$')).first;
    }
    title = title
        .replaceFirst(RegExp(r'^\d+\s+'), '')
        .replaceAll(
            RegExp(r'\s+(Room|Stage)\s*\d+.*$', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+\(\d+\)\s*[A-Z]?\s*$'), '')
        .trim();
    return title;
  }

  static String? _extractInlineStudio(String line) {
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length < 2) return null;
    final index = parts.lastIndexWhere(
      (part) => part.toLowerCase().contains('dance'),
    );
    return index >= 0 ? parts.sublist(index).join(' ') : null;
  }

  static String? _extractCompetitionNumber(String value) =>
      RegExp(r'\b(\d{1,4})\b').firstMatch(value)?.group(1);

  static bool _isNonEventTitle(String title) =>
      RegExp(r'^(awards?|doors open|competition event schedule)',
              caseSensitive: false)
          .hasMatch(title);

  static bool _sameName(String left, String right) =>
      left.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '') ==
      right.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}
