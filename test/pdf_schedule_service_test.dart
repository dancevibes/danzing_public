import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dan_z_i_n_g/calendar/pdf_schedule/pdf_schedule_service.dart';

void main() {
  const fixtureDirectory = '../.agents/calendar_pdf_schedule_update';

  test('parses the single-studio competition fixture', () async {
    final result = await PdfScheduleService.parse(
      await File(
        '$fixtureDirectory/01_single_studio_competition_schedule.pdf',
      ).readAsBytes(),
    );

    expect(result.events, isNotEmpty);
    expect(result.events.first.start.year, 2026);
    expect(result.events.any((event) => event.title == 'Watch This'), isTrue);
    expect(result.events.map((event) => event.deduplicationKey).toSet().length,
        result.events.length);
  });

  test('parses a competition-wide fixture without duplicating rows', () async {
    final result = await PdfScheduleService.parse(
      await File(
        '$fixtureDirectory/02_all_studios_competition_schedule.pdf',
      ).readAsBytes(),
    );

    expect(result.events.length, greaterThan(100));
    expect(result.events.every((event) => event.start.year == 2026), isTrue);
    expect(result.events.map((event) => event.deduplicationKey).toSet().length,
        result.events.length);
  });

  test(
      'parses the alternate fixture when a date is supplied for its date-less header',
      () async {
    final result = await PdfScheduleService.parse(
      await File(
        '$fixtureDirectory/03_all_studios_competition_schedule_alt.pdf',
      ).readAsBytes(),
      defaultDate: DateTime(2026, 3, 27),
    );

    expect(result.events, isNotEmpty);
    expect(
        result.events.any((event) => event.title == "Don't know why"), isTrue);
    expect(result.events.every((event) => event.start.year == 2026), isTrue);
  });

  test('filters known studio rows while retaining unknown competition rows',
      () {
    final result = PdfScheduleService.parseText(
      '''
      Friday, March 27, 2026
      1
      Routine A
      Dancer A
      Teen Solo
      Lyrical
      F
      11:00
      Glass House Dance
      2
      Routine B
      Dancer B
      Teen Solo
      Lyrical
      H
      11:03
      Northwest Dance Collective
      3
      Routine C
      Dancer C
      Teen Solo
      Lyrical
      F
      11:06
      Glass House Dance
      ''',
      studioFilter: 'Glass House Dance',
    );

    expect(result.events, hasLength(2));
    expect(result.events.every((event) => event.title.isNotEmpty), isTrue);
  });
}
