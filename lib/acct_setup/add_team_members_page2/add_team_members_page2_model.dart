import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'add_team_members_page2_widget.dart' show AddTeamMembersPage2Widget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class AddTeamMembersPage2Model
    extends FlutterFlowModel<AddTeamMembersPage2Widget> {
  ///  Local state fields for this page.

  String logoUrl = 'https://picsum.photos/seed/389/600';

  String? code = '';

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Read Document] action in AddTeamMembersPage2 widget.
  TeamsRecord? teamDetails;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
