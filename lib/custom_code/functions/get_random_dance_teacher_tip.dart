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

String? getRandomDanceTeacherTip() {
  const teacherTips = [
    "Build movement vocabulary by naming everything (fixed point, bounce, rock, pop) to breed smarter dancers.",
    "danZING Tip: Have dancers log what they noticed alongside the feedback you gave them.",
    "danZING Tip: Get specific with feedback: Instead of 'Fix your turns,' say 'Counts 5-6, spot earlier on the double pirouette.'",
    "danZING Tip: Make correction logging a habit: Spend 3-5 minutes post-rehearsal to ensure feedback sticks.",
    "Connect corrections to the bigger picture, like current trends or specific training methods, to spark curiosity.",
    "danZING Tip: Use timestamped corrections tied to specific counts to help dancers remember exactly what to fix.",
    "danZING Tip: Assign specific corrections to individual dancers so they know exactly what their personal goals are.",
    "Create a positive learning environment where dancers feel safe to experiment and grow.",
    "Demonstrate positive communication skills, both verbally and through body language.",
    "Provide praise when improvement is demonstrated to reinforce positive behavior and effort.",
    "Plan your lessons effectively to maximize learning and engagement.",
    "Be a positive role model for your students, inspiring them both in dance and in life.",
    "Encourage dancers to take accountability for their own progress by actively participating in the correction process.",
    "Utilize the danZING app to quickly log corrections after class, taking less than 5 minutes.",
    "Help dancers understand the 'why' behind corrections to deepen their understanding and retention.",
    "Stay current with trending dancers and styles to keep your choreography fresh and relevant.",
    "Encourage social interaction among dancers to build connections and a supportive team environment.",
    "Advocate for cross-training (running, pilates, yoga, HIIT) to improve dancers' strength and stamina.",
    "Emphasize the importance of rest and recovery, blocking off rest days in schedules.",
  ];
  final randomIndex = math.Random().nextInt(teacherTips.length);
  return teacherTips[randomIndex];
}
