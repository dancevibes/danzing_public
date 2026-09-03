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

List<String>? getChecklist(String? scenario) {
  final checklists = {
    'Dance Class': [
      'Dance shoes',
      'Water',
      'Snacks',
      'Hair comb',
      'Makeup',
      'Team jacket',
      'Phone',
      'Earbuds'
    ],
    'Performance': [
      'Dance shoes',
      'Costume pieces',
      'Safety pins',
      'Phone charger',
      'Water',
      'Hair gel',
      'Hair comb',
      'Makeup',
      'First Aid supplies',
      'Team jacket',
      'Snacks',
      'Lunch/Dinner',
      'Phone',
      'Earbuds'
    ],
    'Convention': [
      'Dance shoes',
      'Costume pieces',
      'Convention number',
      'Phone charger',
      'Water',
      'Snacks',
      'Hair gel',
      'Hair comb',
      'Makeup',
      'First Aid supplies',
      'Team jacket',
      'Phone',
      'Earbuds/Headphones'
    ],
    'Photoshoot': [
      'Outfits',
      'Shoes',
      'Steamer',
      'Safety pins',
      'Hair gel',
      'Hair comb',
      'Makeup',
      'Phone charger',
      'Water',
      'Snacks',
      'Phone'
    ],
  };
  return checklists[scenario] ?? [];
}
