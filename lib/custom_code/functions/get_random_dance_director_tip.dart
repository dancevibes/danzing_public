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

String? getRandomDanceDirectorTip() {
  const directorTips = [
    "Post daily on Instagram: 5-10 minutes a day helps more dancers find your studio.",
    "Show your dancers in action—class videos and behind-the-scenes moments are better than fancy graphics.",
    "Pick ONE specific check-in spot at every event and send a photo to the team to avoid confusion.",
    "Securely store your competition teams' info with access codes to maintain control over studio data.",
    "Improve correction retention by 75% by making it a habit for teachers and dancers to update corrections in the app after rehearsal.",
    "danZING tip: Save time hand-holding parents and dancers by encouraging accountability through danZING app usage.",
    "Hire and train the best employees who are competent, confident, and knowledgeable about studio policies and dance.",
    "Launch a referral program to attract new students and grow your studio community.",
    "Invest in strategic marketing efforts to position your studio effectively against competitors.",
    "Tailor your offerings to meet the diverse needs and interests of your student base.",
    "Personally invest in your team members individually; take time to get to know them.",
    "Automate and simplify administrative tasks with smart dance studio management tools.",
    "Build a strong, supportive community within your studio to foster loyalty and engagement.",
    "Be an out-of-the-box thinker with an understanding of artistic vision and strong business sense.",
    "Ensure all routines and teams are managed in ONE app to streamline operations.",
    "Utilize video and audio storage organized by routine and purpose to avoid messy files.",
    "Provide event-packing checklists for dancers and parents to easily see what to pack."
  ];
  final randomIndex = math.Random().nextInt(directorTips.length);
  return directorTips[randomIndex];
}
