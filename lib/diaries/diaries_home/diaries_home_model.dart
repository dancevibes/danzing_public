import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/corrections_empty_state/corrections_empty_state_widget.dart';
import '/diaries/edit_notes/edit_notes_widget.dart';
import '/diaries/edit_recording_name/edit_recording_name_widget.dart';
import '/diaries/note_picker/note_picker_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'diaries_home_widget.dart' show DiariesHomeWidget;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DiariesHomeModel extends FlutterFlowModel<DiariesHomeWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for DropDown widget.
  String? dropDownValue;
  FormFieldController<String>? dropDownValueController;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
