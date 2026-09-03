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

import 'dart:math' as math;

Future<String> generateAndSaveJoinCode(DocumentReference teamRef) async {
  // 1. Generate a random 6-digit string
  final random = math.Random();
  String newCode = '';
  for (int i = 0; i < 6; i++) {
    newCode += random.nextInt(10).toString();
  }

  try {
    // 2. Update the team document with the new code
    await teamRef.update({
      'joinCode': newCode,
    });
    return newCode;
  } catch (e) {
    print('Error updating join code: $e');
    return 'Error';
  }
}
