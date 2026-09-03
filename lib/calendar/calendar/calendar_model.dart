import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/calendar/checklist_scroll/checklist_scroll_widget.dart';
import '/calendar/event_countdown/event_countdown_widget.dart';
import '/calendar/event_tile/event_tile_widget.dart';
import '/components/cal_empty_state/cal_empty_state_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'calendar_widget.dart' show CalendarWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CalendarModel extends FlutterFlowModel<CalendarWidget> {
  ///  Local state fields for this page.

  DateTime? rangeStart;

  DateTime? rangeEnd;

  ///  State fields for stateful widgets in this page.

  // State field(s) for DropDown widget.
  String? dropDownValue;
  FormFieldController<String>? dropDownValueController;
  // Model for checklistScroll component.
  late ChecklistScrollModel checklistScrollModel;

  @override
  void initState(BuildContext context) {
    checklistScrollModel = createModel(context, () => ChecklistScrollModel());
  }

  @override
  void dispose() {
    checklistScrollModel.dispose();
  }
}
