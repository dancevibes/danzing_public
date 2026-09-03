import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/instant_timer.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'event_countdown_model.dart';
export 'event_countdown_model.dart';

class EventCountdownWidget extends StatefulWidget {
  const EventCountdownWidget({
    super.key,
    required this.eventR,
  });

  final TimelineEventsRecord? eventR;

  @override
  State<EventCountdownWidget> createState() => _EventCountdownWidgetState();
}

class _EventCountdownWidgetState extends State<EventCountdownWidget> {
  late EventCountdownModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EventCountdownModel());

    // On component load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.timer = InstantTimer.periodic(
        duration: Duration(milliseconds: 1000),
        callback: (timer) async {
          _model.days = functions.remainingDays(widget!.eventR?.start);
          _model.hours = functions.remainingHours(widget!.eventR?.start);
          _model.mins = functions.remainingMinutes(widget!.eventR?.start);
          _model.secs = functions.remainingSeconds(widget!.eventR?.start);
          safeSetState(() {});
          _model.timer?.cancel();
        },
        startImmediately: true,
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 310.0,
      height: 130.0,
      decoration: BoxDecoration(
        color: () {
          if (widget!.eventR?.priority == 'Casual') {
            return FlutterFlowTheme.of(context).casual;
          } else if (widget!.eventR?.priority == 'Planned') {
            return FlutterFlowTheme.of(context).planned;
          } else if (widget!.eventR?.priority == 'Important') {
            return FlutterFlowTheme.of(context).important;
          } else {
            return FlutterFlowTheme.of(context).essential;
          }
        }(),
        borderRadius: BorderRadius.circular(24.0),
        shape: BoxShape.rectangle,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            valueOrDefault<String>(
              widget!.eventR?.title,
              'title',
            ),
            style: FlutterFlowTheme.of(context).labelMedium.override(
                  fontFamily: 'Garet',
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  fontSize: 18.0,
                  letterSpacing: 0.0,
                  fontWeight: FontWeight.w600,
                  lineHeight: 1.4,
                ),
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    valueOrDefault<String>(
                      _model.days?.toString(),
                      '0',
                    ),
                    style: FlutterFlowTheme.of(context).headlineLarge.override(
                          fontFamily: 'Garet',
                          color: Colors.white,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.bold,
                          lineHeight: 1.4,
                        ),
                  ),
                  Text(
                    'days',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: Color(0xB3FFFFFF),
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              Text(
                ':',
                style: FlutterFlowTheme.of(context).headlineLarge.override(
                      fontFamily: 'Garet',
                      color: Colors.white,
                      letterSpacing: 0.0,
                      lineHeight: 1.4,
                    ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    valueOrDefault<String>(
                      _model.hours?.toString(),
                      '0',
                    ),
                    style: FlutterFlowTheme.of(context).headlineLarge.override(
                          fontFamily: 'Garet',
                          color: Colors.white,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.bold,
                          lineHeight: 1.4,
                        ),
                  ),
                  Text(
                    'hours',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: Color(0xB3FFFFFF),
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              Text(
                ':',
                style: FlutterFlowTheme.of(context).headlineLarge.override(
                      fontFamily: 'Garet',
                      color: Colors.white,
                      letterSpacing: 0.0,
                      lineHeight: 1.4,
                    ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    valueOrDefault<String>(
                      _model.mins?.toString(),
                      '0',
                    ),
                    style: FlutterFlowTheme.of(context).headlineLarge.override(
                          fontFamily: 'Garet',
                          color: Colors.white,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.bold,
                          lineHeight: 1.4,
                        ),
                  ),
                  Text(
                    'mins',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: Color(0xB3FFFFFF),
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              Text(
                ':',
                style: FlutterFlowTheme.of(context).headlineLarge.override(
                      fontFamily: 'Garet',
                      color: Colors.white,
                      letterSpacing: 0.0,
                      lineHeight: 1.4,
                    ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    valueOrDefault<String>(
                      _model.secs?.toString(),
                      '0',
                    ),
                    style: FlutterFlowTheme.of(context).headlineLarge.override(
                          fontFamily: 'Garet',
                          color: Colors.white,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.bold,
                          lineHeight: 1.4,
                        ),
                  ),
                  Text(
                    'secs',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: Color(0xB3FFFFFF),
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
            ].divide(SizedBox(width: 16.0)),
          ),
        ].divide(SizedBox(height: 16.0)),
      ),
    );
  }
}
