import '/backend/backend.dart';
import '/calendar/event_countdown/event_countdown_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'event_details_widget.dart' show EventDetailsWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EventDetailsModel extends FlutterFlowModel<EventDetailsWidget> {
  ///  Local state fields for this page.

  DateTime? remDays;

  DateTime? remHours;

  DateTime? remMins;

  ///  State fields for stateful widgets in this page.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Model for eventCountdown component.
  late EventCountdownModel eventCountdownModel;

  @override
  void initState(BuildContext context) {
    eventCountdownModel = createModel(context, () => EventCountdownModel());
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();

    eventCountdownModel.dispose();
  }
}
