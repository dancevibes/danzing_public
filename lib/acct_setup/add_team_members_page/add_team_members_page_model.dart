import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'add_team_members_page_widget.dart' show AddTeamMembersPageWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class AddTeamMembersPageModel
    extends FlutterFlowModel<AddTeamMembersPageWidget> {
  ///  Local state fields for this page.

  String logoUrl = 'https://picsum.photos/seed/389/600';

  String? code = '';

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Read Document] action in AddTeamMembersPage widget.
  TeamsRecord? teamDetails;
  // Stores action output result for [Custom Action - generateAndSaveJoinCode] action in Button widget.
  String? genterate;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
