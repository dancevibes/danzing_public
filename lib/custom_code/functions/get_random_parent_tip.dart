import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/backend.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/backend/schema/structs/index.dart';
import '/auth/firebase_auth/auth_util.dart';

String? getRandomParentTip() {
  const parentTips = [
    "Use AI to summarize long emails.",
    "Check the shared calendar for competition details, rehearsals, and call times to stay updated.",
    "danZING tip: Use the event-packing checklists to ensure your dancer has everything they need.",
    "Be at the venue 1-1.5 hours early to allow for proper warm-up and content capture without stress.",
    "Do a mindfulness warm-up with your dancer before performances to help them focus and reduce anxiety.",
    "Avoid comparisons: Cheer for other dancers and studios, teaching your child to respect the talent and effort of others.",
    "Focus on cheerleading your dancer's personal accomplishments, such as performance, energy, or nailing a new move, rather than just winning.",
    "Implement stress-reduction techniques like deep breathing exercises or mindfulness practices for your dancer.",
    "Remind your dancer that their worth isn't solely tied to competition results.",
    "Foster open communication with your dancer and the studio to navigate competition season effectively.",
    "Establish routines for competition days to minimize stress and ensure preparedness.",
    "Embrace the team spirit and encourage your dancer to support their teammates.",
    "Practice patience throughout the dance journey, especially during challenging times.",
    "Celebrate all achievements, big or small, to build your dancer's confidence and love for dance.",
    "Ensure your dancer gets adequate rest, as recovery is crucial for performance and preventing injury."
  ];
  final randomIndex = math.Random().nextInt(parentTips.length);
  return parentTips[randomIndex];
}
