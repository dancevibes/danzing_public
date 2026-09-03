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

Color getRandomDanzingColor() {
  // Curated danZING/DT brand palette.
  // Keep colors here intentional and cohesive with the existing design system.
  const List<Color> palette = [
    // Deep blues
    Color(0xFF101B4D),
    Color(0xFF142B63),
    Color(0xFF173B7A),
    Color(0xFF1B3F8B),
    Color(0xFF204FA3),

    // Indigo
    Color(0xFF25206B),
    Color(0xFF302080),
    Color(0xFF3A2A91),
    Color(0xFF4433A6),
    Color(0xFF4B3DB8),

    // Deep / rich purples
    Color(0xFF35145E),
    Color(0xFF46166F),
    Color(0xFF542080),
    Color(0xFF64258F),
    Color(0xFF702DA0),

    // Electric blues
    Color(0xFF1559C7),
    Color(0xFF1769E0),
    Color(0xFF2176E8),
    Color(0xFF2788F5),

    // Occasional bright greens
    Color(0xFF3CCB75),
    Color(0xFF4DDB78),
    Color(0xFF65E88A),

    // Occasional pinks
    Color(0xFFD936A5),
    Color(0xFFE043B5),
    Color(0xFFF04CC0),
  ];

// Use the current time to select a varying palette index.
// No dart:math import is required.
  final index = DateTime.now().microsecondsSinceEpoch % palette.length;

  return palette[index];
}
