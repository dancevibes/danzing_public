import 'package:dan_z_i_n_g/calendar/event_type_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('event type selector has ten uniquely colored categories', () {
    expect(eventTypes, hasLength(10));
    expect(eventTypeColors.keys.toSet(), eventTypes.toSet());
    expect(eventTypeColors.values.toSet(), hasLength(10));
  });

  test('deadlines omit duration and location while rehearsals support them',
      () {
    expect(eventTypeHasEndTime('Deadline'), isFalse);
    expect(eventTypeHasLocation('Deadline'), isFalse);
    expect(eventTypeHasRepeat('Deadline'), isFalse);

    expect(eventTypeHasEndTime('Rehearsal'), isTrue);
    expect(eventTypeHasLocation('Rehearsal'), isTrue);
    expect(eventTypeHasNotes('Rehearsal'), isTrue);
    expect(eventTypeHasRepeat('Rehearsal'), isTrue);
    expect(eventTypeHasReminders('Rehearsal'), isTrue);
  });

  test('event type retains legacy priority mapping for existing consumers', () {
    expect(eventPriorityForType('Competition'), 'Essential');
    expect(eventPriorityForType('Rehearsal'), 'Important');
    expect(eventPriorityForType('Class'), 'Planned');
    expect(eventPriorityForType('Other'), 'Casual');
    expect(
      eventTypeColor(null, legacyPriority: 'Important'),
      const Color(0xFF51477D),
    );
  });
}
