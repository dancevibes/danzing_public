import '/backend/backend.dart';
import '/calendar/event_action_sheet/event_action_sheet_widget.dart';
import '/calendar/event_type_style.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'event_tile_model.dart';
export 'event_tile_model.dart';

/// Card row: event type, title, and time range
class EventTileWidget extends StatefulWidget {
  const EventTileWidget({
    super.key,
    Color? tone,
    String? title,
    required this.start,
    String? priority,
    this.eventR,
    required this.end,
  })  : this.tone = tone ?? const Color(0x00000000),
        this.title = title ?? '',
        this.priority = priority ?? '';

  final Color tone;
  final String title;
  final DateTime? start;
  final String priority;
  final TimelineEventsRecord? eventR;
  final DateTime? end;

  @override
  State<EventTileWidget> createState() => _EventTileWidgetState();
}

class _EventTileWidgetState extends State<EventTileWidget> {
  late EventTileModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EventTileModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  Color get _eventColor {
    final eventEnd = widget.eventR?.end ?? widget.eventR?.start;
    if (eventEnd != null && eventEnd.isBefore(getCurrentTimestamp)) {
      return const Color(0xFF85828B);
    }
    return eventTypeColor(
      widget.eventR?.eventType,
      legacyPriority: widget.priority,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => InkWell(
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: () async {
          context.pushNamed(
            EventDetailsWidget.routeName,
            queryParameters: {
              'eventR': serializeParam(
                widget!.eventR,
                ParamType.Document,
              ),
            }.withoutNulls,
            extra: <String, dynamic>{
              'eventR': widget!.eventR,
            },
          );
        },
        onLongPress: () async {
          await showDialog(
            context: context,
            builder: (dialogContext) {
              return Dialog(
                elevation: 0,
                insetPadding: EdgeInsets.zero,
                backgroundColor: Colors.transparent,
                alignment: AlignmentDirectional(0.0, 0.0)
                    .resolve(Directionality.of(context)),
                child: EventActionSheetWidget(
                  eventR: widget!.eventR!,
                ),
              );
            },
          );
        },
        child: Container(
          height: 116.0,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.0),
            shape: BoxShape.rectangle,
            border: Border.all(color: const Color(0xFFE6E4EA)),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Container(
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 4,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _eventColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              color: _eventColor,
                              size: 20.0,
                            ),
                            Text(
                              dateTimeFormat("Md", widget!.start),
                              maxLines: 1,
                              style: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    fontSize: 12.0,
                                    letterSpacing: 0.0,
                                    lineHeight: 1.4,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Flexible(
                              child: RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textScaler: MediaQuery.of(context).textScaler,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: dateTimeFormat("jm", widget!.start),
                                      style: FlutterFlowTheme.of(context)
                                          .labelSmall
                                          .override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(context)
                                                .primaryText,
                                            fontSize: 16.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                            lineHeight: 1.4,
                                          ),
                                    ),
                                    if (widget!.end != null) ...[
                                      TextSpan(
                                        text: '-',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: dateTimeFormat("jm", widget!.end),
                                        style: TextStyle(),
                                      ),
                                    ],
                                  ],
                                  style: FlutterFlowTheme.of(context)
                                      .labelSmall
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        fontSize: 16.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                        lineHeight: 1.4,
                                      ),
                                ),
                              ),
                            ),
                          ].divide(SizedBox(width: 5.0)),
                        ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                color: _eventColor,
                                size: 25.0,
                              ),
                              AutoSizeText(
                                widget!.title,
                                maxLines: 1,
                                minFontSize: 12.0,
                                style: FlutterFlowTheme.of(context)
                                    .titleMedium
                                    .override(
                                      fontFamily: 'Garet',
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      letterSpacing: 0.0,
                                      lineHeight: 1.4,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ].divide(SizedBox(width: 5.0)),
                          ),
                        ),
                        if (widget!.eventR?.eventType.isNotEmpty == true)
                          Padding(
                            padding: const EdgeInsets.only(left: 40.0),
                            child: Text(
                              widget!.eventR!.eventType,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FlutterFlowTheme.of(context)
                                  .labelSmall
                                  .override(
                                    fontFamily: 'Garet',
                                    color: _eventColor,
                                    fontSize: 10.0,
                                    letterSpacing: 0.2,
                                    lineHeight: 1.2,
                                  ),
                            ),
                          ),
                      ].divide(SizedBox(height: 4.0)),
                    ),
                  ),
                ].divide(SizedBox(width: 16.0)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
