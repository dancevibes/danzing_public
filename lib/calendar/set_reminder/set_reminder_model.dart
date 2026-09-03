import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'set_reminder_widget.dart' show SetReminderWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SetReminderModel extends FlutterFlowModel<SetReminderWidget> {
  ///  Local state fields for this component.

  List<String> notifTimes = [];
  void addToNotifTimes(String item) => notifTimes.add(item);
  void removeFromNotifTimes(String item) => notifTimes.remove(item);
  void removeAtIndexFromNotifTimes(int index) => notifTimes.removeAt(index);
  void insertAtIndexInNotifTimes(int index, String item) =>
      notifTimes.insert(index, item);
  void updateNotifTimesAtIndex(int index, Function(String) updateFn) =>
      notifTimes[index] = updateFn(notifTimes[index]);

  DateTime? monthNotif;

  DateTime? weekNotif;

  DateTime? dayNotif;

  DateTime? hourNotif;

  DateTime? timeNotif;

  ///  State fields for stateful widgets in this component.

  // State field(s) for Checkbox widget.
  bool? checkboxValue1;
  // State field(s) for Checkbox widget.
  bool? checkboxValue2;
  // State field(s) for Checkbox widget.
  bool? checkboxValue3;
  // State field(s) for Checkbox widget.
  bool? checkboxValue4;
  // State field(s) for Checkbox widget.
  bool? checkboxValue5;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
