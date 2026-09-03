import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/corrections_empty_state/corrections_empty_state_widget.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/components/routines_empty_state/routines_empty_state_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'dancer_corrections_model.dart';
export 'dancer_corrections_model.dart';

class DancerCorrectionsWidget extends StatefulWidget {
  const DancerCorrectionsWidget({
    super.key,
    required this.routineRef,
    this.audioUrl,
  });

  final DocumentReference? routineRef;
  final String? audioUrl;

  static String routeName = 'dancerCorrections';
  static String routePath = '/dancerCorrections';

  @override
  State<DancerCorrectionsWidget> createState() =>
      _DancerCorrectionsWidgetState();
}

class _DancerCorrectionsWidgetState extends State<DancerCorrectionsWidget>
    with TickerProviderStateMixin {
  late DancerCorrectionsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DancerCorrectionsModel());

    animationsMap.addAll({
      'textOnPageLoadAnimation1': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 650.0.ms,
            duration: 600.0.ms,
            color: Color(0x80FFFFFF),
            angle: 0.524,
          ),
        ],
      ),
      'textOnPageLoadAnimation2': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 650.0.ms,
            duration: 600.0.ms,
            color: Color(0x80FFFFFF),
            angle: 0.524,
          ),
        ],
      ),
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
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
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(12.0, 12.0, 0.0, 0.0),
                child: FlutterFlowIconButton(
                  borderColor: Colors.transparent,
                  borderRadius: 12.0,
                  borderWidth: 1.0,
                  buttonSize: 40.0,
                  fillColor: Color(0x1E1800AD),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: FlutterFlowTheme.of(context).primary,
                    size: 20.0,
                  ),
                  onPressed: () async {
                    context.pushNamed(
                        DanceRoutinesCorrectionsPageWidget.routeName);
                  },
                ),
              ),
            ],
          ),
          actions: [],
          centerTitle: true,
        ),
        body: SafeArea(
          top: true,
          child: Container(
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
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(30.0, 0.0, 30.0, 10.0),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(30.0, 10.0, 30.0, 10.0),
                    child: StreamBuilder<RoutinesRecord>(
                      stream: RoutinesRecord.getDocument(widget!.routineRef!),
                      builder: (context, snapshot) {
                        // Customize what your widget looks like when it's loading.
                        if (!snapshot.hasData) {
                          return Container(
                            width: 500.0,
                            height: 500.0,
                            child: LoadingOverlayWidget(
                              loader: '',
                            ),
                          );
                        }

                        final columnRoutinesRecord = snapshot.data!;

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                GradientText(
                                  columnRoutinesRecord.routineName,
                                  textAlign: TextAlign.center,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                  colors: [
                                    FlutterFlowTheme.of(context).primary,
                                    FlutterFlowTheme.of(context).secondary
                                  ],
                                  gradientDirection: GradientDirection.ltr,
                                  gradientType: GradientType.linear,
                                ).animateOnPageLoad(
                                    animationsMap['textOnPageLoadAnimation1']!),
                                GradientText(
                                  'Corrections',
                                  textAlign: TextAlign.center,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                  colors: [
                                    FlutterFlowTheme.of(context).primary,
                                    FlutterFlowTheme.of(context).secondary
                                  ],
                                  gradientDirection: GradientDirection.ltr,
                                  gradientType: GradientType.linear,
                                ).animateOnPageLoad(
                                    animationsMap['textOnPageLoadAnimation2']!),
                              ].divide(SizedBox(height: 0.0)),
                            ),
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  0.0, 0.0, 0.0, 10.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (columnRoutinesRecord.musicName != null &&
                                      columnRoutinesRecord.musicName != '')
                                    FlutterFlowIconButton(
                                      borderRadius: 12.0,
                                      buttonSize: 40.0,
                                      fillColor: FlutterFlowTheme.of(context)
                                          .secondary,
                                      icon: Icon(
                                        Icons.live_help_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        size: 24.0,
                                      ),
                                      onPressed: () async {
                                        await launchURL(
                                            'https://dancevibes.notion.site/danZING-Docs-363872fe57c680d8b56ed173977a170b?source=copy_link');
                                      },
                                    ),
                                ],
                              ),
                            ),
                            if (currentUserUid ==
                                'lbrkstfwDZO7jAIV9kGsfPDqfsC3')
                              Container(
                                width: 500.0,
                                height: 200.0,
                                decoration: BoxDecoration(
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  boxShadow: [
                                    BoxShadow(
                                      blurRadius: 12.0,
                                      color: Color(0xFF450061),
                                      offset: Offset(
                                        0.0,
                                        3.0,
                                      ),
                                      spreadRadius: 0.0,
                                    )
                                  ],
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(
                                    color:
                                        FlutterFlowTheme.of(context).secondary,
                                    width: 2.0,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      'Your most recent corrections',
                                      textAlign: TextAlign.center,
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(context)
                                                .secondary,
                                            fontSize: 20.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          10.0, 0.0, 10.0, 0.0),
                                      child: StreamBuilder<
                                          List<CorrectionItemRecord>>(
                                        stream: queryCorrectionItemRecord(
                                          queryBuilder:
                                              (correctionItemRecord) =>
                                                  correctionItemRecord.orderBy(
                                                      'created_time',
                                                      descending: true),
                                          limit: 1,
                                        ),
                                        builder: (context, snapshot) {
                                          // Customize what your widget looks like when it's loading.
                                          if (!snapshot.hasData) {
                                            return Center(
                                              child: LinearProgressIndicator(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                              ),
                                            );
                                          }
                                          List<CorrectionItemRecord>
                                              columnCorrectionItemRecordList =
                                              snapshot.data!;

                                          return Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: List.generate(
                                                columnCorrectionItemRecordList
                                                    .length, (columnIndex) {
                                              final columnCorrectionItemRecord =
                                                  columnCorrectionItemRecordList[
                                                      columnIndex];
                                              return ListView(
                                                padding: EdgeInsets.zero,
                                                shrinkWrap: true,
                                                scrollDirection: Axis.vertical,
                                                children: [
                                                  RichText(
                                                    textScaler:
                                                        MediaQuery.of(context)
                                                            .textScaler,
                                                    text: TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: columnCorrectionItemRecord
                                                              .correctionText,
                                                          style: FlutterFlowTheme
                                                                  .of(context)
                                                              .bodyMedium
                                                              .override(
                                                                fontFamily:
                                                                    'Garet',
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                        ),
                                                        TextSpan(
                                                          text: '\n',
                                                          style: TextStyle(),
                                                        )
                                                      ],
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .bodyMedium
                                                          .override(
                                                            fontFamily: 'Garet',
                                                            letterSpacing: 0.0,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  0.0, 10.0, 0.0, 0.0),
                              child: StreamBuilder<List<FeedbackSessionRecord>>(
                                stream: queryFeedbackSessionRecord(
                                  queryBuilder: (feedbackSessionRecord) =>
                                      feedbackSessionRecord
                                          .where(
                                            'routineRef',
                                            isEqualTo: widget!.routineRef,
                                          )
                                          .orderBy('sessionDate',
                                              descending: true),
                                ),
                                builder: (context, snapshot) {
                                  // Customize what your widget looks like when it's loading.
                                  if (!snapshot.hasData) {
                                    return CorrectionsEmptyStateWidget();
                                  }
                                  List<FeedbackSessionRecord>
                                      listViewFeedbackSessionRecordList =
                                      snapshot.data!;
                                  if (listViewFeedbackSessionRecordList
                                      .isEmpty) {
                                    return Center(
                                      child: RoutinesEmptyStateWidget(),
                                    );
                                  }

                                  return ListView.separated(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    itemCount: listViewFeedbackSessionRecordList
                                        .length,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: 24.0),
                                    itemBuilder: (context, listViewIndex) {
                                      final listViewFeedbackSessionRecord =
                                          listViewFeedbackSessionRecordList[
                                              listViewIndex];
                                      return InkWell(
                                        splashColor: Colors.transparent,
                                        focusColor: Colors.transparent,
                                        hoverColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                        onTap: () async {
                                          context.pushNamed(
                                            ViewCorrectionItemsPageWidget
                                                .routeName,
                                            queryParameters: {
                                              'sessionRef': serializeParam(
                                                listViewFeedbackSessionRecord
                                                    .reference,
                                                ParamType.DocumentReference,
                                              ),
                                              'routineRef': serializeParam(
                                                widget!.routineRef,
                                                ParamType.DocumentReference,
                                              ),
                                              'audioUrl': serializeParam(
                                                widget!.audioUrl,
                                                ParamType.String,
                                              ),
                                            }.withoutNulls,
                                          );
                                        },
                                        onLongPress: () async {
                                          if (valueOrDefault(
                                                  currentUserDocument?.userRole,
                                                  '') !=
                                              'parent') {
                                            var confirmDialogResponse =
                                                await showDialog<bool>(
                                                      context: context,
                                                      builder:
                                                          (alertDialogContext) {
                                                        return AlertDialog(
                                                          title: Text(
                                                              'Delete Correction'),
                                                          content: Text(
                                                              'Are you sure you want to delete this correction?'),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      alertDialogContext,
                                                                      false),
                                                              child: Text(
                                                                  'Cancel'),
                                                            ),
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      alertDialogContext,
                                                                      true),
                                                              child: Text(
                                                                  'Confirm'),
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    ) ??
                                                    false;
                                            if (confirmDialogResponse) {
                                              await listViewFeedbackSessionRecord
                                                  .reference
                                                  .delete();
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Correction Deleted Succesfully',
                                                    style: TextStyle(
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                    ),
                                                  ),
                                                  duration: Duration(
                                                      milliseconds: 4000),
                                                  backgroundColor:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .error,
                                                ),
                                              );

                                              context.pushNamed(
                                                DancerCorrectionsWidget
                                                    .routeName,
                                                queryParameters: {
                                                  'routineRef': serializeParam(
                                                    listViewFeedbackSessionRecord
                                                        .routineRef,
                                                    ParamType.DocumentReference,
                                                  ),
                                                }.withoutNulls,
                                              );
                                            }
                                          }
                                        },
                                        child: Container(
                                          width: 70.0,
                                          height: 50.0,
                                          decoration: BoxDecoration(
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryBackground,
                                            boxShadow: [
                                              BoxShadow(
                                                blurRadius: 8.0,
                                                color:
                                                    columnRoutinesRecord.color!,
                                                offset: Offset(
                                                  0.0,
                                                  4.0,
                                                ),
                                              )
                                            ],
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            shape: BoxShape.rectangle,
                                            border: Border.all(
                                              color: valueOrDefault<Color>(
                                                () {
                                                  if (listViewFeedbackSessionRecord
                                                          .doneCount >=
                                                      listViewFeedbackSessionRecord
                                                          .correctionCount) {
                                                    return FlutterFlowTheme.of(
                                                            context)
                                                        .completedCorrections;
                                                  } else if ((listViewFeedbackSessionRecord
                                                              .doneCount <
                                                          listViewFeedbackSessionRecord
                                                              .correctionCount) &&
                                                      (listViewFeedbackSessionRecord
                                                              .doneCount !=
                                                          0.0)) {
                                                    return FlutterFlowTheme.of(
                                                            context)
                                                        .partialCorrections;
                                                  } else if (listViewFeedbackSessionRecord
                                                          .doneCount ==
                                                      0.0) {
                                                    return FlutterFlowTheme.of(
                                                            context)
                                                        .notStartedCorrections;
                                                  } else {
                                                    return columnRoutinesRecord
                                                        .color;
                                                  }
                                                }(),
                                                FlutterFlowTheme.of(context)
                                                    .primary,
                                              ),
                                              width: 2.0,
                                            ),
                                          ),
                                          child: Align(
                                            alignment:
                                                AlignmentDirectional(0.0, 0.0),
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      16.0, 0.0, 16.0, 0.0),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    dateTimeFormat(
                                                        "yMMMd",
                                                        listViewFeedbackSessionRecord
                                                            .sessionDate!),
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          fontSize: 16.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
