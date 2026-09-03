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
import 'routine_brief_widget.dart' show RoutineBriefWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class RoutineBriefModel extends FlutterFlowModel<RoutineBriefWidget> {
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

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
