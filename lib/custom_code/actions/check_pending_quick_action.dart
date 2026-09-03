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

import '/index.dart';

Future checkPendingQuickAction(BuildContext context) async {
  final type = FFAppState().pendingQuickAction;
  if (type.isEmpty) return;

  FFAppState().update(() {
    FFAppState().pendingQuickAction = '';
  });

  switch (type) {
    case 'com.danzing.app.newRoutine':
      context.pushNamed(CreateRoutinePageWidget.routeName);
      break;
    case 'com.danzing.app.newEvent':
      context.pushNamed(AddEventWidget.routeName);
      break;
    case 'com.danzing.app.newNote':
      context.pushNamed(DiariesHomeWidget.routeName);
      break;
  }
}
// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the `</>` button on the right!
