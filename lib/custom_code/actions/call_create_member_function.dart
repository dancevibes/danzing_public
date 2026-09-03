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

import 'package:cloud_functions/cloud_functions.dart';

Future<bool> callCreateMemberFunction(
  String? email,
  String? password,
  String? role,
  DocumentReference? teamRef,
) async {
  // 1. Guard against null inputs to satisfy Dart null safety
  if (email == null || password == null || role == null || teamRef == null) {
    return false;
  }

  try {
    // 2. Access the Cloud Function using standard Firebase package
    // Ensure the string matches your deployed function name exactly
    final HttpsCallable callable =
        FirebaseFunctions.instance.httpsCallable('createTeamUser');

    final response = await callable.call(
      {
        'email': email,
        'password': password,
        'role': role,
        'teamRefPath': teamRef.path, // teamRef is guaranteed non-null here
        'displayName': 'New Member',
      },
    );

    // 3. Return the success status from the function result
    final result = response.data;
    return result is Map && result['success'] == true;
  } catch (e) {
    // Log the error for debugging
    print('Error calling createTeamUser: $e');
    return false;
  }
}
