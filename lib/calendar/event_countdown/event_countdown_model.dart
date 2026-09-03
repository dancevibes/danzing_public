import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/instant_timer.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'event_countdown_widget.dart' show EventCountdownWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EventCountdownModel extends FlutterFlowModel<EventCountdownWidget> {
  ///  Local state fields for this component.

  int? days;

  int? hours;

  int? mins;

  int? secs;

  ///  State fields for stateful widgets in this component.

  InstantTimer? timer;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    timer?.cancel();
  }
}
