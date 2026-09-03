import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/components/routines_empty_state/routines_empty_state_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'archive_home_widget.dart' show ArchiveHomeWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class ArchiveHomeModel extends FlutterFlowModel<ArchiveHomeWidget> {
  ///  Local state fields for this page.

  String selectedSeason = '\"\"';

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
