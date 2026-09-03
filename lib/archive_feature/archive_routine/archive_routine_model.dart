import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/archive_empty_state/archive_empty_state_widget.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/files_feature/edit_audio_name/edit_audio_name_widget.dart';
import '/files_feature/edit_vid_name/edit_vid_name_widget.dart';
import '/flutter_flow/flutter_flow_audio_player.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'archive_routine_widget.dart' show ArchiveRoutineWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ArchiveRoutineModel extends FlutterFlowModel<ArchiveRoutineWidget> {
  ///  Local state fields for this page.

  String selectedSeason = '\"\"';

  ///  State fields for stateful widgets in this page.

  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  // State field(s) for DropDown widget.
  String? dropDownValue;
  FormFieldController<String>? dropDownValueController;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    tabBarController?.dispose();
  }
}
