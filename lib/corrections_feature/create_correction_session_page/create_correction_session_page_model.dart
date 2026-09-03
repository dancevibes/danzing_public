import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/backend/schema/structs/index.dart';
import '/corrections_feature/class_classify/class_classify_widget.dart';
import '/corrections_feature/dancer_names/dancer_names_widget.dart';
import '/corrections_feature/tag_dancers/tag_dancers_widget.dart';
import '/files_feature/music_widget/music_widget_widget.dart';
import '/files_feature/play_widget/play_widget_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'create_correction_session_page_widget.dart'
    show CreateCorrectionSessionPageWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CreateCorrectionSessionPageModel
    extends FlutterFlowModel<CreateCorrectionSessionPageWidget> {
  ///  Local state fields for this page.

  List<CorrectionStructStruct> tempCorrectionItems = [];
  void addToTempCorrectionItems(CorrectionStructStruct item) =>
      tempCorrectionItems.add(item);
  void removeFromTempCorrectionItems(CorrectionStructStruct item) =>
      tempCorrectionItems.remove(item);
  void removeAtIndexFromTempCorrectionItems(int index) =>
      tempCorrectionItems.removeAt(index);
  void insertAtIndexInTempCorrectionItems(
          int index, CorrectionStructStruct item) =>
      tempCorrectionItems.insert(index, item);
  void updateTempCorrectionItemsAtIndex(
          int index, Function(CorrectionStructStruct) updateFn) =>
      tempCorrectionItems[index] = updateFn(tempCorrectionItems[index]);

  int? localStartMs = 0;

  int? localEndMs = 0;

  ///  State fields for stateful widgets in this page.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Stores action output result for [Backend Call - Create Document] action in Button widget.
  FeedbackSessionRecord? newSessionRef;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }
}
