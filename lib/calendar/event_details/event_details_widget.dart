import '/backend/backend.dart';
import '/calendar/checklists/event_checklist_widget.dart';
import '/calendar/event_board/event_board_widget.dart';
import '/calendar/event_countdown/event_countdown_widget.dart';
import '/calendar/event_type_style.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'event_details_model.dart';
export 'event_details_model.dart';

/// Header with back/delete; countdown card; progress bar; notes; checklist
/// list
class EventDetailsWidget extends StatefulWidget {
  const EventDetailsWidget({
    super.key,
    required this.eventR,
    this.openEventBoard = false,
  });

  final TimelineEventsRecord? eventR;
  final bool openEventBoard;

  static String routeName = 'EventDetails';
  static String routePath = '/eventDetails';

  @override
  State<EventDetailsWidget> createState() => _EventDetailsWidgetState();
}

class _EventDetailsWidgetState extends State<EventDetailsWidget> {
  late EventDetailsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _showEventBoard = false;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EventDetailsModel());
    _showEventBoard = widget.openEventBoard;

    _model.textController ??= TextEditingController(
      text: widget!.eventR?.title,
    );
    _model.textFieldFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.eventR == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Event unavailable'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.safePop(),
          ),
        ),
        body: const Center(
          child: Text('This event is no longer available.'),
        ),
      );
    }
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                shape: BoxShape.rectangle,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      24.0,
                      16.0,
                      24.0,
                      16.0,
                    ),
                    child: Container(
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          FlutterFlowIconButton(
                            borderRadius: 12.0,
                            buttonSize: 40.0,
                            fillColor: Color(0x1E1800AD),
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              color: FlutterFlowTheme.of(context).primary,
                              size: 20.0,
                            ),
                            onPressed: () async {
                              context.safePop();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    height: 1.0,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).alternate,
                      shape: BoxShape.rectangle,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.eventR?.eventBoardEnabled == true)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _eventTab(
                        label: 'Event info',
                        selected: !_showEventBoard,
                        onTap: () => setState(() => _showEventBoard = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _eventTab(
                        label: 'Board',
                        selected: _showEventBoard,
                        onTap: () => setState(() => _showEventBoard = true),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              flex: 1,
              child: widget.eventR?.eventBoardEnabled == true && _showEventBoard
                  ? EventBoardWidget(event: widget.eventR!)
                  : Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        20.0,
                        0.0,
                        20.0,
                        0.0,
                      ),
                      child: SingleChildScrollView(
                        primary: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.eventR != null &&
                                (widget
                                        .eventR!
                                        .checklistTemplateId
                                        .isNotEmpty ||
                                    widget.eventR!.routineRefs.isNotEmpty))
                              EventChecklistWidget(
                                eventRef: widget.eventR!.reference,
                                eventType: widget.eventR!.eventType,
                                showEmptyChecklist: true,
                                hasSourceTemplate: widget
                                    .eventR!
                                    .checklistTemplateId
                                    .isNotEmpty,
                              ),
                            Container(
                              width: 150.0,
                              child: TextFormField(
                                controller: _model.textController,
                                focusNode: _model.textFieldFocusNode,
                                autofocus: false,
                                enabled: true,
                                obscureText: false,
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelStyle: FlutterFlowTheme.of(context)
                                      .labelMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                      ),
                                  hintText: 'TextField',
                                  hintStyle: FlutterFlowTheme.of(context)
                                      .labelMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        letterSpacing: 0.0,
                                      ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Color(0x00000000),
                                      width: 1.0,
                                    ),
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Color(0x00000000),
                                      width: 1.0,
                                    ),
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: FlutterFlowTheme.of(context).error,
                                      width: 1.0,
                                    ),
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: FlutterFlowTheme.of(context).error,
                                      width: 1.0,
                                    ),
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  filled: true,
                                  fillColor: FlutterFlowTheme.of(
                                    context,
                                  ).secondaryBackground,
                                ),
                                style: FlutterFlowTheme.of(context).bodyMedium
                                    .override(
                                      fontFamily: 'Garet',
                                      fontSize: 24.0,
                                      letterSpacing: 0.0,
                                    ),
                                cursorColor: FlutterFlowTheme.of(
                                  context,
                                ).primaryText,
                                enableInteractiveSelection: true,
                                validator: _model.textControllerValidator
                                    .asValidator(context),
                              ),
                            ),
                            if (widget!.eventR?.eventType.isNotEmpty == true)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: eventTypeColor(
                                        widget!.eventR?.eventType,
                                        legacyPriority:
                                            widget!.eventR?.priority,
                                      ).withValues(alpha: .12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: eventTypeColor(
                                          widget!.eventR?.eventType,
                                          legacyPriority:
                                              widget!.eventR?.priority,
                                        ).withValues(alpha: .35),
                                      ),
                                    ),
                                    child: Text(
                                      widget!.eventR!.eventType,
                                      style: TextStyle(
                                        color: eventTypeColor(
                                          widget!.eventR?.eventType,
                                          legacyPriority:
                                              widget!.eventR?.priority,
                                        ),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            wrapWithModel(
                              model: _model.eventCountdownModel,
                              updateCallback: () => safeSetState(() {}),
                              child: EventCountdownWidget(
                                eventR: widget!.eventR!,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(24.0),
                              child: Container(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Location',
                                          style: FlutterFlowTheme.of(context)
                                              .labelSmall
                                              .override(
                                                fontFamily: 'Garet',
                                                color: FlutterFlowTheme.of(
                                                  context,
                                                ).primaryText,
                                                fontSize: 18.0,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.w500,
                                                lineHeight: 1.4,
                                              ),
                                        ),
                                        Container(
                                          height: 60.0,
                                          decoration: BoxDecoration(
                                            color: FlutterFlowTheme.of(
                                              context,
                                            ).secondaryBackground,
                                            borderRadius: BorderRadius.circular(
                                              12.0,
                                            ),
                                            shape: BoxShape.rectangle,
                                            border: Border.all(
                                              color: FlutterFlowTheme.of(
                                                context,
                                              ).tertiary,
                                              width: 1.0,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(16.0),
                                            child: Container(
                                              child: Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.place_rounded,
                                                    color: FlutterFlowTheme.of(
                                                      context,
                                                    ).tertiary,
                                                    size: 20.0,
                                                  ),
                                                  Text(
                                                    widget!.eventR!.location,
                                                    style:
                                                        FlutterFlowTheme.of(
                                                          context,
                                                        ).labelSmall.override(
                                                          fontFamily: 'Garet',
                                                          color:
                                                              FlutterFlowTheme.of(
                                                                context,
                                                              ).primaryText,
                                                          fontSize: 18.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.normal,
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                ].divide(SizedBox(width: 8.0)),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 8.0)),
                                    ),
                                    if (widget!.eventR?.notes != null &&
                                        widget!.eventR?.notes != '')
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Notes',
                                            style: FlutterFlowTheme.of(context)
                                                .titleSmall
                                                .override(
                                                  fontFamily: 'Garet',
                                                  fontSize: 20.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          Container(
                                            width: 500.0,
                                            height: 250.0,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                              shape: BoxShape.rectangle,
                                              border: Border.all(
                                                color: FlutterFlowTheme.of(
                                                  context,
                                                ).secondary,
                                                width: 1.0,
                                              ),
                                            ),
                                            child: Padding(
                                              padding:
                                                  EdgeInsetsDirectional.fromSTEB(
                                                    12.0,
                                                    12.0,
                                                    12.0,
                                                    0.0,
                                                  ),
                                              child: Text(
                                                widget!.eventR!.notes,
                                                style:
                                                    FlutterFlowTheme.of(
                                                      context,
                                                    ).bodyMedium.override(
                                                      fontFamily: 'Garet',
                                                      color:
                                                          FlutterFlowTheme.of(
                                                            context,
                                                          ).primaryText,
                                                      letterSpacing: 0.0,
                                                      lineHeight: 1.5,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ].divide(SizedBox(height: 8.0)),
                                      ),
                                  ].divide(SizedBox(height: 24.0)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ].divide(SizedBox(height: 0.0)),
        ),
      ),
    );
  }

  Widget _eventTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = FlutterFlowTheme.of(context).primary;
    return Material(
      color: selected ? color.withValues(alpha: .1) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: .35)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? color
                  : FlutterFlowTheme.of(context).secondaryText,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
