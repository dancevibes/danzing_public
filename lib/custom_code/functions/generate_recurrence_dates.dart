// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

List<DateTime> generateRecurrenceDates(
  DateTime startDate,
  DateTime untilDate,
  String recurrenceType,
) {
  List<DateTime> dates = [];
  DateTime current = startDate;

  // Normalize to end of day so a time-of-day mismatch on the
  // "until" picker doesn't silently cut off the last occurrence.
  final DateTime untilEndOfDay = DateTime(
    untilDate.year,
    untilDate.month,
    untilDate.day,
    23,
    59,
    59,
  );

  while (!current.isAfter(untilEndOfDay)) {
    dates.add(current);

    switch (recurrenceType) {
      case 'Daily':
        current = current.add(const Duration(days: 1));
        break;
      case 'Weekly':
        current = current.add(const Duration(days: 7));
        break;
      case 'Monthly':
        current = DateTime(
          current.year,
          current.month + 1,
          current.day,
          current.hour,
          current.minute,
        );
        break;
      default:
        return dates; // no recurrence type selected — single event only
    }
  }

  return dates;
}
// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the `</>` button on the right!
