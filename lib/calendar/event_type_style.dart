import 'package:flutter/material.dart';

const eventTypes = <String>[
  'Rehearsal',
  'Competition',
  'Convention',
  'Class',
  'Audition',
  'Private Lesson',
  'Meeting',
  'Performance',
  'Deadline',
  'Other',
];

const eventTypeColors = <String, Color>{
  'Rehearsal': Color(0xFF4E478F),
  'Competition': Color(0xFF45215F),
  'Convention': Color(0xFF284E7A),
  'Class': Color(0xFF766A9F),
  'Audition': Color(0xFF62518C),
  'Private Lesson': Color(0xFF527D70),
  'Meeting': Color(0xFF536F8D),
  'Performance': Color(0xFF3F416F),
  'Deadline': Color(0xFF283D63),
  'Other': Color(0xFF66877D),
};

Color eventTypeColor(String? type, {String? legacyPriority}) {
  final knownColor = eventTypeColors[type];
  if (knownColor != null) return knownColor;

  switch (legacyPriority) {
    case 'Casual':
      return const Color(0xFF8C9F96);
    case 'Planned':
      return const Color(0xFF667B9C);
    case 'Important':
      return const Color(0xFF51477D);
    case 'Essential':
      return const Color(0xFF45215F);
    default:
      return eventTypeColors['Other']!;
  }
}

String eventPriorityForType(String type) {
  switch (type) {
    case 'Competition':
    case 'Convention':
    case 'Performance':
    case 'Deadline':
      return 'Essential';
    case 'Rehearsal':
    case 'Audition':
      return 'Important';
    case 'Class':
    case 'Private Lesson':
    case 'Meeting':
      return 'Planned';
    default:
      return 'Casual';
  }
}

bool eventTypeHasEndTime(String type) => type != 'Deadline';

bool eventTypeHasLocation(String type) => type != 'Deadline';

bool eventTypeHasNotes(String type) => true;

bool eventTypeHasRepeat(String type) =>
    type == 'Rehearsal' ||
    type == 'Class' ||
    type == 'Private Lesson' ||
    type == 'Meeting' ||
    type == 'Other';

bool eventTypeHasReminders(String type) => true;
