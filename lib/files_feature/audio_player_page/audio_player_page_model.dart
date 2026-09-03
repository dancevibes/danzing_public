import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_audio_player.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import 'audio_player_page_widget.dart' show AudioPlayerPageWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AudioPlayerPageModel extends FlutterFlowModel<AudioPlayerPageWidget> {
  ///  Local state fields for this page.

  String selectedSubFolder = 'choreography';

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Read Document] action in AudioPlayerPage widget.
  FilesRecord? file2;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
