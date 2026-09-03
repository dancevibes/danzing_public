import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import 'outfit6_widget.dart' show Outfit6Widget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class Outfit6Model extends FlutterFlowModel<Outfit6Widget> {
  ///  Local state fields for this component.

  List<String> note = [];
  void addToNote(String item) => note.add(item);
  void removeFromNote(String item) => note.remove(item);
  void removeAtIndexFromNote(int index) => note.removeAt(index);
  void insertAtIndexInNote(int index, String item) => note.insert(index, item);
  void updateNoteAtIndex(int index, Function(String) updateFn) =>
      note[index] = updateFn(note[index]);

  ///  State fields for stateful widgets in this component.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }
}
