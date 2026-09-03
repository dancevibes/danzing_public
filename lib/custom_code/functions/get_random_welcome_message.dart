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

String? getRandomWelcomeMessage() {
  final List<String> messages = [
    "so great to see you",
    "let's get to work",
    "good to have you back",
    "time to shine today",
    "let's make it happen",
    "you showed up, let's go",
    "great things await you",
    "let's do this",
    "your moment starts now",
    "ready when you are",
    "let's crush it today",
    "something great is coming",
  ];

  return messages[math.Random().nextInt(messages.length)];
}
