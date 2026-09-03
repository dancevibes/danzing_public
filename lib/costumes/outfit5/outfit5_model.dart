import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import 'outfit5_widget.dart' show Outfit5Widget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class Outfit5Model extends FlutterFlowModel<Outfit5Widget> {
  ///  Local state fields for this component.

  List<String> links = [];
  void addToLinks(String item) => links.add(item);
  void removeFromLinks(String item) => links.remove(item);
  void removeAtIndexFromLinks(int index) => links.removeAt(index);
  void insertAtIndexInLinks(int index, String item) =>
      links.insert(index, item);
  void updateLinksAtIndex(int index, Function(String) updateFn) =>
      links[index] = updateFn(links[index]);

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
