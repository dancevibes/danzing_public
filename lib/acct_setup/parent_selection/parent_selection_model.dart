import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'parent_selection_widget.dart' show ParentSelectionWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class ParentSelectionModel extends FlutterFlowModel<ParentSelectionWidget> {
  ///  Local state fields for this page.

  List<DocumentReference> teamMembers2 = [];
  void addToTeamMembers2(DocumentReference item) => teamMembers2.add(item);
  void removeFromTeamMembers2(DocumentReference item) =>
      teamMembers2.remove(item);
  void removeAtIndexFromTeamMembers2(int index) => teamMembers2.removeAt(index);
  void insertAtIndexInTeamMembers2(int index, DocumentReference item) =>
      teamMembers2.insert(index, item);
  void updateTeamMembers2AtIndex(
          int index, Function(DocumentReference) updateFn) =>
      teamMembers2[index] = updateFn(teamMembers2[index]);

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for Checkbox widget.
  Map<UsersRecord, bool> checkboxValueMap = {};
  List<UsersRecord> get checkboxCheckedItems =>
      checkboxValueMap.entries.where((e) => e.value).map((e) => e.key).toList();

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
