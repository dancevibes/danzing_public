import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/calendar/set_reminder/set_reminder_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_radio_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'add_event_widget.dart' show AddEventWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AddEventModel extends FlutterFlowModel<AddEventWidget> {
  ///  Local state fields for this page.

  String selectPriority = 'Casual';

  DateTime? startTime;

  DateTime? endTime;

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

  bool? isOpen;

  bool? isOut;

  String? recur;

  List<DateTime> dates = [];
  void addToDates(DateTime item) => dates.add(item);
  void removeFromDates(DateTime item) => dates.remove(item);
  void removeAtIndexFromDates(int index) => dates.removeAt(index);
  void insertAtIndexInDates(int index, DateTime item) =>
      dates.insert(index, item);
  void updateDatesAtIndex(int index, Function(DateTime) updateFn) =>
      dates[index] = updateFn(dates[index]);

  List<DocumentReference> eventsRefs = [];
  void addToEventsRefs(DocumentReference item) => eventsRefs.add(item);
  void removeFromEventsRefs(DocumentReference item) => eventsRefs.remove(item);
  void removeAtIndexFromEventsRefs(int index) => eventsRefs.removeAt(index);
  void insertAtIndexInEventsRefs(int index, DocumentReference item) =>
      eventsRefs.insert(index, item);
  void updateEventsRefsAtIndex(
          int index, Function(DocumentReference) updateFn) =>
      eventsRefs[index] = updateFn(eventsRefs[index]);

  ///  State fields for stateful widgets in this page.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode1;
  TextEditingController? textController1;
  String? Function(BuildContext, String?)? textController1Validator;
  DateTime? datePicked1;
  DateTime? datePicked2;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode2;
  TextEditingController? textController2;
  String? Function(BuildContext, String?)? textController2Validator;
  // State field(s) for Text widget.
  FocusNode? textFocusNode;
  TextEditingController? textTextController;
  String? Function(BuildContext, String?)? textTextControllerValidator;
  // State field(s) for RadioButton widget.
  FormFieldController<String>? radioButtonValueController;
  DateTime? datePicked3;
  // Stores action output result for [Custom Action - generateRecurrenceDates] action in Button widget.
  List<DateTime>? datess;
  // Stores action output result for [Backend Call - Create Document] action in Button widget.
  TimelineEventsRecord? events;
  // Stores action output result for [Backend Call - Create Document] action in Button widget.
  TimelineEventsRecord? newEvent2;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode1?.dispose();
    textController1?.dispose();

    textFieldFocusNode2?.dispose();
    textController2?.dispose();

    textFocusNode?.dispose();
    textTextController?.dispose();
  }

  /// Additional helper methods.
  String? get radioButtonValue => radioButtonValueController?.value;
}
