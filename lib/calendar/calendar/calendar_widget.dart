import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/calendar/checklist_scroll/checklist_scroll_widget.dart';
import '/calendar/event_countdown/event_countdown_widget.dart';
import '/calendar/event_tile/event_tile_widget.dart';
import '/components/cal_empty_state/cal_empty_state_widget.dart';
import '/components/global_list_controls/global_list_controls.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'calendar_model.dart';
export 'calendar_model.dart';

/// Top bar with dropdown title and plus icon; blank body below for tab
/// content
class CalendarWidget extends StatefulWidget {
  const CalendarWidget({super.key});

  static String routeName = 'Calendar';
  static String routePath = '/calendar';

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late CalendarModel _model;
  final _listSearchController = TextEditingController();
  GlobalListSort _listSort = GlobalListSort.latest;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CalendarModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _listSearchController.dispose();
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(12.0, 12.0, 0.0, 0.0),
            child: FlutterFlowIconButton(
              borderRadius: 12.0,
              buttonSize: 40.0,
              fillColor: Color(0x1E1800AD),
              icon: Icon(
                Icons.chevron_left_rounded,
                color: FlutterFlowTheme.of(context).primary,
                size: 20.0,
              ),
              onPressed: () async {
                context.safePop();
              },
            ),
          ),
          actions: [],
          centerTitle: false,
        ),
        body: Container(
          width: MediaQuery.sizeOf(context).width,
          height: MediaQuery.sizeOf(context).height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                FlutterFlowTheme.of(context).gradientPurple,
                FlutterFlowTheme.of(context).gradientBase
              ],
              stops: [0.03, 0.97],
              begin: AlignmentDirectional(-0.34, 1.0),
              end: AlignmentDirectional(0.34, -1.0),
            ),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Column(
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
                    Stack(
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              20.0, 0.0, 20.0, 0.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: Image.asset(
                                  'assets/images/calendar.png',
                                  width: 450.0,
                                  height: 100.0,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional(-1.0, 0.0),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                20.0, 0.0, 0.0, 0.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RichText(
                                  textScaler: MediaQuery.of(context).textScaler,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: currentUserDisplayName,
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              fontFamily: 'Garet',
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primary,
                                              fontSize: 24.0,
                                              letterSpacing: 0.0,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      TextSpan(
                                        text: '\'s',
                                        style: TextStyle(),
                                      )
                                    ],
                                    style: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .override(
                                          fontFamily: 'Garet',
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          fontSize: 24.0,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  maxLines: 2,
                                ),
                                RichText(
                                  textScaler: MediaQuery.of(context).textScaler,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Calendar',
                                        style: TextStyle(),
                                      )
                                    ],
                                    style: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .override(
                                          fontFamily: 'Garet',
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          fontSize: 24.0,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                          24.0, 16.0, 24.0, 16.0),
                      child: Container(
                        decoration: BoxDecoration(),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FlutterFlowDropDown<String>(
                              controller: _model.dropDownValueController ??=
                                  FormFieldController<String>(
                                _model.dropDownValue ??= 'daily',
                              ),
                              options: List<String>.from(
                                  ['daily', 'countdown', 'checklist', 'past']),
                              optionLabels: [
                                'Daily',
                                'Countdown',
                                'Checklists',
                                'Past events'
                              ],
                              onChanged: (val) => safeSetState(
                                  () => _model.dropDownValue = val),
                              width: 230.0,
                              height: 40.0,
                              textStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                    letterSpacing: 0.0,
                                  ),
                              hintText: 'Select a calendar view',
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: FlutterFlowTheme.of(context)
                                    .secondaryBackground,
                                size: 24.0,
                              ),
                              fillColor: FlutterFlowTheme.of(context).secondary,
                              elevation: 5.0,
                              borderColor: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              borderWidth: 2.0,
                              borderRadius: 12.0,
                              margin: EdgeInsetsDirectional.fromSTEB(
                                  12.0, 0.0, 12.0, 0.0),
                              hidesUnderline: true,
                              isOverButton: false,
                              isSearchable: false,
                              isMultiSelect: false,
                            ),
                            Visibility(
                              visible: currentUserDocument?.isAdmin == true ||
                                  currentUserDocument?.isIndependent == true,
                              child: FlutterFlowIconButton(
                                borderRadius: 8.0,
                                buttonSize: 40.0,
                                fillColor:
                                    FlutterFlowTheme.of(context).secondary,
                                icon: Icon(
                                  Icons.picture_as_pdf_outlined,
                                  color: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  size: 20.0,
                                ),
                                onPressed: () async {
                                  context.pushNamed(
                                      PdfScheduleImportWidget.routeName);
                                },
                              ),
                            ),
                            FlutterFlowIconButton(
                              borderRadius: 8.0,
                              buttonSize: 40.0,
                              fillColor: FlutterFlowTheme.of(context).primary,
                              icon: Icon(
                                Icons.add_outlined,
                                color: FlutterFlowTheme.of(context)
                                    .primaryBackground,
                                size: 20.0,
                              ),
                              onPressed: () async {
                                context.pushNamed(AddEventWidget.routeName);
                              },
                            ),
                          ].divide(SizedBox(width: 16.0)),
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
              Container(
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  shape: BoxShape.rectangle,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(24.0, 0.0, 24.0, 0.0),
                  child: Container(
                    child: Container(
                      width: 0.0,
                      height: 0.0,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (_model.dropDownValue == 'checklist')
                      wrapWithModel(
                        model: _model.checklistScrollModel,
                        updateCallback: () => safeSetState(() {}),
                        child: ChecklistScrollWidget(),
                      ),
                    if (_model.dropDownValue == 'countdown')
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            20.0, 0.0, 20.0, 0.0),
                        child: StreamBuilder<List<TimelineEventsRecord>>(
                          stream: queryTimelineEventsRecord(
                            parent: null,
                            queryBuilder: (timelineEventsRecord) =>
                                timelineEventsRecord
                                    .where(
                                      'attendeeRefs',
                                      arrayContains: currentUserReference,
                                    )
                                    .where(
                                      'start',
                                      isGreaterThanOrEqualTo:
                                          getCurrentTimestamp,
                                    )
                                    .orderBy('start'),
                          ),
                          builder: (context, snapshot) {
                            // Customize what your widget looks like when it's loading.
                            if (!snapshot.hasData) {
                              return CalEmptyStateWidget();
                            }
                            List<TimelineEventsRecord>
                                listViewTimelineEventsRecordList =
                                filterAndSortList(
                              items: snapshot.data!,
                              query: _listSearchController.text,
                              searchableText: (event) =>
                                  '${event.title} ${event.location} ${event.notes}',
                              date: (event) => event.start,
                              sort: _listSort,
                            );
                            if (listViewTimelineEventsRecordList.isEmpty) {
                              return CalEmptyStateWidget();
                            }

                            return Column(
                              children: <Widget>[
                                GlobalListControls(
                                  controller: _listSearchController,
                                  sort: _listSort,
                                  hintText: 'Search events...',
                                  onQueryChanged: (_) => safeSetState(() {}),
                                  onSortChanged: (value) =>
                                      safeSetState(() => _listSort = value),
                                ),
                                ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  scrollDirection: Axis.vertical,
                                  itemCount:
                                      listViewTimelineEventsRecordList.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 5.0),
                                  itemBuilder: (context, listViewIndex) {
                                    final listViewTimelineEventsRecord =
                                        listViewTimelineEventsRecordList[
                                            listViewIndex];
                                    return EventCountdownWidget(
                                      key: Key(
                                          'Keyalu_${listViewIndex}_of_${listViewTimelineEventsRecordList.length}'),
                                      eventR: listViewTimelineEventsRecord,
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    if (_model.dropDownValue == 'daily')
                      StreamBuilder<List<TimelineEventsRecord>>(
                        stream: queryTimelineEventsRecord(
                          parent: null,
                          queryBuilder: (timelineEventsRecord) =>
                              timelineEventsRecord
                                  .where(
                                    'attendeeRefs',
                                    arrayContains: currentUserReference,
                                  )
                                  .where(
                                    'start',
                                    isGreaterThanOrEqualTo: getCurrentTimestamp,
                                  )
                                  .orderBy('start'),
                        ),
                        builder: (context, snapshot) {
                          // Customize what your widget looks like when it's loading.
                          if (!snapshot.hasData) {
                            return CalEmptyStateWidget();
                          }
                          List<TimelineEventsRecord>
                              listViewTimelineEventsRecordList =
                              filterAndSortList(
                            items: snapshot.data!,
                            query: _listSearchController.text,
                            searchableText: (event) =>
                                '${event.title} ${event.location} ${event.notes}',
                            date: (event) => event.start,
                            sort: _listSort,
                          );
                          if (listViewTimelineEventsRecordList.isEmpty) {
                            return CalEmptyStateWidget();
                          }

                          return Column(
                            children: [
                              GlobalListControls(
                                controller: _listSearchController,
                                sort: _listSort,
                                hintText: 'Search events...',
                                onQueryChanged: (_) => safeSetState(() {}),
                                onSortChanged: (value) =>
                                    safeSetState(() => _listSort = value),
                              ),
                              ListView.separated(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                scrollDirection: Axis.vertical,
                                itemCount:
                                    listViewTimelineEventsRecordList.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 5.0),
                                itemBuilder: (context, listViewIndex) {
                                  final listViewTimelineEventsRecord =
                                      listViewTimelineEventsRecordList[
                                          listViewIndex];
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        20.0, 0.0, 20.0, 0.0),
                                    child: EventTileWidget(
                                      key: Key(
                                          'Key01n_${listViewIndex}_of_${listViewTimelineEventsRecordList.length}'),
                                      title: listViewTimelineEventsRecord.title,
                                      start:
                                          listViewTimelineEventsRecord.start!,
                                      priority:
                                          listViewTimelineEventsRecord.priority,
                                      eventR: listViewTimelineEventsRecord,
                                      end: listViewTimelineEventsRecord.end!,
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    if (_model.dropDownValue == 'past')
                      StreamBuilder<List<TimelineEventsRecord>>(
                        stream: queryTimelineEventsRecord(
                          parent: null,
                          queryBuilder: (timelineEventsRecord) =>
                              timelineEventsRecord
                                  .where(
                                    'attendeeRefs',
                                    arrayContains: currentUserReference,
                                  )
                                  .where(
                                    'start',
                                    isLessThan: getCurrentTimestamp,
                                  )
                                  .orderBy('start', descending: true),
                        ),
                        builder: (context, snapshot) {
                          // Customize what your widget looks like when it's loading.
                          if (!snapshot.hasData) {
                            return CalEmptyStateWidget();
                          }
                          List<TimelineEventsRecord>
                              listViewTimelineEventsRecordList =
                              filterAndSortList(
                            items: snapshot.data!,
                            query: _listSearchController.text,
                            searchableText: (event) =>
                                '${event.title} ${event.location} ${event.notes}',
                            date: (event) => event.start,
                            sort: _listSort,
                          );
                          if (listViewTimelineEventsRecordList.isEmpty) {
                            return CalEmptyStateWidget();
                          }

                          return Column(
                            children: [
                              GlobalListControls(
                                controller: _listSearchController,
                                sort: _listSort,
                                hintText: 'Search events...',
                                onQueryChanged: (_) => safeSetState(() {}),
                                onSortChanged: (value) =>
                                    safeSetState(() => _listSort = value),
                              ),
                              ListView.separated(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                scrollDirection: Axis.vertical,
                                itemCount:
                                    listViewTimelineEventsRecordList.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 5.0),
                                itemBuilder: (context, listViewIndex) {
                                  final listViewTimelineEventsRecord =
                                      listViewTimelineEventsRecordList[
                                          listViewIndex];
                                  return Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        20.0, 0.0, 20.0, 0.0),
                                    child: EventTileWidget(
                                      key: Key(
                                          'Keyb8j_${listViewIndex}_of_${listViewTimelineEventsRecordList.length}'),
                                      title: listViewTimelineEventsRecord.title,
                                      start:
                                          listViewTimelineEventsRecord.start!,
                                      priority:
                                          listViewTimelineEventsRecord.priority,
                                      eventR: listViewTimelineEventsRecord,
                                      end: listViewTimelineEventsRecord.end!,
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    if (valueOrDefault<bool>(
                        currentUserDocument?.isAdmin, false))
                      AuthUserStreamWidget(
                        builder: (context) => Container(
                          width: 280.0,
                          height: 60.0,
                          decoration: BoxDecoration(
                            color: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 2.0,
                                color: Color(0xFF3B1245),
                                offset: Offset(
                                  0.0,
                                  1.0,
                                ),
                                spreadRadius: 0.0,
                              )
                            ],
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: FlutterFlowTheme.of(context).tertiary,
                              width: 3.0,
                            ),
                          ),
                          alignment: AlignmentDirectional(1.0, 0.0),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                5.0, 0.0, 5.0, 0.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 35.0,
                                  fillColor:
                                      FlutterFlowTheme.of(context).tertiary,
                                  icon: Icon(
                                    Icons.share_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                    size: 17.0,
                                  ),
                                  onPressed: () async {
                                    await Future.wait([
                                      Future(() async {
                                        if (isAndroid) {
                                          await Clipboard.setData(ClipboardData(
                                              text:
                                                  'thought you might like this! it\'s called danZING and it\'s made specifically for comp teams. i use it to keep track of comp stuff.  https://play.google.com/store/apps/details?id=com.mycompany.danzing&pcampaignid=web_share'));
                                        } else {
                                          await Clipboard.setData(ClipboardData(
                                              text:
                                                  'thought you might like this! it\'s called danZING and it\'s made specifically for comp teams. i use it to keep track of comp stuff.  https://apps.apple.com/us/app/danzing/id6756503285'));
                                        }

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'danZING link copied to clipboard!',
                                              style: TextStyle(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                              ),
                                            ),
                                            duration:
                                                Duration(milliseconds: 4000),
                                            backgroundColor:
                                                FlutterFlowTheme.of(context)
                                                    .success,
                                          ),
                                        );

                                        await currentUserReference!.update({
                                          ...mapToFirestore(
                                            {
                                              'sharedWith':
                                                  FieldValue.increment(1),
                                            },
                                          ),
                                        });
                                      }),
                                      Future(() async {
                                        HapticFeedback.mediumImpact();
                                      }),
                                    ]);
                                  },
                                ),
                                Text(
                                  'know a studio director who\'d love this?',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyLarge
                                      .override(
                                        fontFamily: 'Garet',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (valueOrDefault(currentUserDocument?.userRole, '') ==
                        'teacher')
                      AuthUserStreamWidget(
                        builder: (context) => Container(
                          width: 280.0,
                          height: 60.0,
                          decoration: BoxDecoration(
                            color: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 2.0,
                                color: Color(0xFF3B1245),
                                offset: Offset(
                                  0.0,
                                  1.0,
                                ),
                                spreadRadius: 0.0,
                              )
                            ],
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: FlutterFlowTheme.of(context).tertiary,
                              width: 3.0,
                            ),
                          ),
                          alignment: AlignmentDirectional(1.0, 0.0),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                5.0, 0.0, 5.0, 0.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 35.0,
                                  fillColor:
                                      FlutterFlowTheme.of(context).tertiary,
                                  icon: Icon(
                                    Icons.share_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                    size: 17.0,
                                  ),
                                  onPressed: () async {
                                    await Future.wait([
                                      Future(() async {
                                        if (isAndroid) {
                                          await Clipboard.setData(ClipboardData(
                                              text:
                                                  'thought you might like this! it\'s called danZING and it\'s made specifically for comp teams. i use it to keep track of comp stuff. https://play.google.com/store/apps/details?id=com.mycompany.danzing&pcampaignid=web_share'));
                                        } else {
                                          await Clipboard.setData(ClipboardData(
                                              text:
                                                  'thought you might like this! it\'s called danZING and it\'s made specifically for comp teams. i use it to keep track of comp stuff.  https://apps.apple.com/us/app/danzing/id6756503285'));
                                        }

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'danZING link copied to clipboard!',
                                              style: TextStyle(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryBackground,
                                              ),
                                            ),
                                            duration:
                                                Duration(milliseconds: 4000),
                                            backgroundColor:
                                                FlutterFlowTheme.of(context)
                                                    .success,
                                          ),
                                        );

                                        await currentUserReference!.update({
                                          ...mapToFirestore(
                                            {
                                              'sharedWith':
                                                  FieldValue.increment(1),
                                            },
                                          ),
                                        });
                                      }),
                                      Future(() async {
                                        HapticFeedback.mediumImpact();
                                      }),
                                    ]);
                                  },
                                ),
                                Text(
                                  'know a teacher who\'d love this?',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyLarge
                                      .override(
                                        fontFamily: 'Garet',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ].divide(SizedBox(height: 24.0)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
