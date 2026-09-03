import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/components/routines_empty_state/routines_empty_state_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/routines/routine_color_picker/routine_color_picker_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'create_routine_page_widget.dart' show CreateRoutinePageWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CreateRoutinePageModel extends FlutterFlowModel<CreateRoutinePageWidget> {
  ///  Local state fields for this page.

  String logoUrl = 'https://picsum.photos/seed/389/600';

  List<DocumentReference> selectedTeamMembers = [];
  void addToSelectedTeamMembers(DocumentReference item) =>
      selectedTeamMembers.add(item);
  void removeFromSelectedTeamMembers(DocumentReference item) =>
      selectedTeamMembers.remove(item);
  void removeAtIndexFromSelectedTeamMembers(int index) =>
      selectedTeamMembers.removeAt(index);
  void insertAtIndexInSelectedTeamMembers(int index, DocumentReference item) =>
      selectedTeamMembers.insert(index, item);
  void updateSelectedTeamMembersAtIndex(
          int index, Function(DocumentReference) updateFn) =>
      selectedTeamMembers[index] = updateFn(selectedTeamMembers[index]);

  Color? tempColor = Color(4293823328);

  ///  State fields for stateful widgets in this page.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode1;
  TextEditingController? textController1;
  String? Function(BuildContext, String?)? textController1Validator;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode2;
  TextEditingController? textController2;
  String? Function(BuildContext, String?)? textController2Validator;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode3;
  TextEditingController? textController3;
  String? Function(BuildContext, String?)? textController3Validator;
  // State field(s) for Checkbox widget.
  Map<UsersRecord, bool> checkboxValueMap = {};
  List<UsersRecord> get checkboxCheckedItems =>
      checkboxValueMap.entries.where((e) => e.value).map((e) => e.key).toList();

  // Stores action output result for [Backend Call - Create Document] action in Button widget.
  RoutinesRecord? routine1;
  // Stores action output result for [Firestore Query - Query a collection] action in Button widget.
  UsersRecord? admin;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode1?.dispose();
    textController1?.dispose();

    textFieldFocusNode2?.dispose();
    textController2?.dispose();

    textFieldFocusNode3?.dispose();
    textController3?.dispose();
  }
}
