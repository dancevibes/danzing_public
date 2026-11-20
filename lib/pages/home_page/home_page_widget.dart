import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/calendar/event_tile/event_tile_widget.dart';
import '/components/cal_empty_state/cal_empty_state_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/pages/settings_wheel/settings_wheel_widget.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/random_data_util.dart' as random_data;
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'home_page_model.dart';
export 'home_page_model.dart';

class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  static String routeName = 'HomePage';
  static String routePath = '/homePage';

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget>
    with TickerProviderStateMixin {
  late HomePageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => HomePageModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      unawaited(
        () async {
          await actions.checkPendingQuickAction(
            context,
          );
        }(),
      );
      FFAppState().currentQuote = functions.getRandomDanceQuote()!;
      FFAppState().currentAppIndex = random_data.randomInteger(0, 5);
      FFAppState().directorTip = functions.getRandomDanceDirectorTip()!;
      FFAppState().teacherTip = functions.getRandomDanceTeacherTip()!;
      FFAppState().parentTip = functions.getRandomParentTip()!;
      safeSetState(() {});
      _model.userdetails =
          await UsersRecord.getDocumentOnce(currentUserReference!);
      if ((_model.userdetails?.displayName == 'New Member') ||
          (currentUserDisplayName == null || currentUserDisplayName == '')) {
        context.pushNamed(TeamSetupPageWidget.routeName);
      }
    });

    animationsMap.addAll({
      'richTextOnPageLoadAnimation1': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOutQuint,
            delay: 0.0.ms,
            duration: 1500.0.ms,
            color: FlutterFlowTheme.of(context).primary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation2': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation3': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation4': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation5': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation6': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOutQuint,
            delay: 0.0.ms,
            duration: 1500.0.ms,
            color: FlutterFlowTheme.of(context).primary,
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
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          top: true,
          child: Stack(
            children: [
              Align(
                alignment: AlignmentDirectional(0.0, -1.0),
                child: AuthUserStreamWidget(
                  builder: (context) => Container(
                    width: MediaQuery.sizeOf(context).width,
                    height: MediaQuery.sizeOf(context).height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          valueOrDefault<Color>(
                            () {
                              if (valueOrDefault(
                                      currentUserDocument?.userRole, '') ==
                                  'teacher') {
                                return Color(0xFFD4E5FE);
                              } else if (valueOrDefault(
                                      currentUserDocument?.userRole, '') ==
                                  'parent') {
                                return Color(0xFFD1F4E0);
                              } else if (valueOrDefault<bool>(
                                  currentUserDocument?.isAdmin, false)) {
                                return Color(0xFFCDEDF3);
                              } else {
                                return FlutterFlowTheme.of(context)
                                    .gradientPurple;
                              }
                            }(),
                            FlutterFlowTheme.of(context).gradientPurple,
                          ),
                          FlutterFlowTheme.of(context).gradientBase
                        ],
                        stops: [0.03, 0.97],
                        begin: AlignmentDirectional(-0.34, 1.0),
                        end: AlignmentDirectional(0.34, -1.0),
                      ),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                          30.0, 30.0, 30.0, 10.0),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  30.0, 30.0, 30.0, 10.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0.0, 0.0, 0.0, 12.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Builder(
                                          builder: (context) => InkWell(
                                            splashColor: Colors.transparent,
                                            focusColor: Colors.transparent,
                                            hoverColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            onTap: () async {
                                              await showDialog(
                                                context: context,
                                                builder: (dialogContext) {
                                                  return Dialog(
                                                    elevation: 0,
                                                    insetPadding:
                                                        EdgeInsets.zero,
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    alignment:
                                                        AlignmentDirectional(
                                                                0.0, 0.0)
                                                            .resolve(
                                                                Directionality.of(
                                                                    context)),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        FocusScope.of(
                                                                dialogContext)
                                                            .unfocus();
                                                        FocusManager.instance
                                                            .primaryFocus
                                                            ?.unfocus();
                                                      },
                                                      child:
                                                          SettingsWheelWidget(),
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                              child: Image.network(
                                                valueOrDefault<String>(
                                                  currentUserPhoto,
                                                  'https://images.unsplash.com/photo-1547153760-18fc86324498?ixid=M3w4MjcwNjd8MHwxfHNlYXJjaHwxfHxkYW5jZXJ8ZW58MHx8fHwxNzcyNDE2NTIyfDA&ixlib=rb-4.1.0&fit=max&q=80',
                                                ),
                                                width: 40.0,
                                                height: 40.0,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                        stackTrace) =>
                                                    Image.asset(
                                                  'assets/images/error_image.png',
                                                  width: 40.0,
                                                  height: 40.0,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(width: 8.0)),
                                    ),
                                  ),
                                  RichText(
                                    textScaler:
                                        MediaQuery.of(context).textScaler,
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: valueOrDefault<String>(
                                            (valueOrDefault(
                                                            currentUserDocument
                                                                ?.userRole,
                                                            '') ==
                                                        'dancer') ||
                                                    valueOrDefault<bool>(
                                                        currentUserDocument
                                                            ?.isIndependent,
                                                        false)
                                                ? functions
                                                    .getRandomWelcomeMessage()
                                                : 'Happy ${dateTimeFormat("EEEE", getCurrentTimestamp)}',
                                            'Happy Day',
                                          ),
                                          style: TextStyle(),
                                        ),
                                        TextSpan(
                                          text: ' ',
                                          style: TextStyle(),
                                        ),
                                        TextSpan(
                                          text: currentUserDisplayName,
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
                                    textAlign: TextAlign.center,
                                  ).animateOnPageLoad(animationsMap[
                                      'richTextOnPageLoadAnimation1']!),
                                  Stack(
                                    children: [
                                      Align(
                                        alignment:
                                            AlignmentDirectional(0.0, 0.0),
                                        child: Container(
                                          width:
                                              MediaQuery.sizeOf(context).width,
                                          height: 140.0,
                                          child: custom_widgets.DanceVibesWave(
                                            width: MediaQuery.sizeOf(context)
                                                .width,
                                            height: 140.0,
                                          ),
                                        ),
                                      ),
                                      if (valueOrDefault(
                                              currentUserDocument?.userRole,
                                              '') ==
                                          'teacher')
                                        Align(
                                          alignment: AlignmentDirectional(
                                              -0.96, -0.87),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        FFAppState().teacherTip,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation2']!),
                                          ),
                                        ),
                                      Align(
                                        alignment:
                                            AlignmentDirectional(0.94, 0.79),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  0.0, 100.0, 0.0, 0.0),
                                          child: FlutterFlowIconButton(
                                            borderColor:
                                                FlutterFlowTheme.of(context)
                                                    .primaryBackground,
                                            borderRadius: 8.0,
                                            buttonSize: 33.0,
                                            fillColor:
                                                FlutterFlowTheme.of(context)
                                                    .secondary,
                                            icon: Icon(
                                              Icons.refresh,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryBackground,
                                              size: 20.0,
                                            ),
                                            onPressed: () async {
                                              if (valueOrDefault<bool>(
                                                      currentUserDocument
                                                          ?.isIndependent,
                                                      false) ||
                                                  (valueOrDefault(
                                                          currentUserDocument
                                                              ?.userRole,
                                                          '') ==
                                                      'dancer')) {
                                                FFAppState().currentQuote =
                                                    functions
                                                        .getRandomDanceQuote()!;
                                                safeSetState(() {});
                                              } else {
                                                if (valueOrDefault(
                                                        currentUserDocument
                                                            ?.userRole,
                                                        '') ==
                                                    'teacher') {
                                                  FFAppState().teacherTip =
                                                      functions
                                                          .getRandomDanceTeacherTip()!;
                                                  safeSetState(() {});
                                                } else {
                                                  if (valueOrDefault(
                                                          currentUserDocument
                                                              ?.userRole,
                                                          '') ==
                                                      'parent') {
                                                    FFAppState().parentTip =
                                                        functions
                                                            .getRandomParentTip()!;
                                                    safeSetState(() {});
                                                  } else {
                                                    if (valueOrDefault<bool>(
                                                        currentUserDocument
                                                            ?.isAdmin,
                                                        false)) {
                                                      FFAppState().directorTip =
                                                          functions
                                                              .getRandomDanceDirectorTip()!;
                                                      safeSetState(() {});
                                                    }
                                                  }
                                                }
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                      if (valueOrDefault<bool>(
                                              currentUserDocument
                                                  ?.isIndependent,
                                              false) ||
                                          (valueOrDefault(
                                                  currentUserDocument?.userRole,
                                                  '') ==
                                              'dancer'))
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-0.94, -1.0),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: FFAppState()
                                                        .currentQuote,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation3']!),
                                          ),
                                        ),
                                      if (valueOrDefault<bool>(
                                          currentUserDocument?.isAdmin, false))
                                        Align(
                                          alignment: AlignmentDirectional(
                                              -0.97, -0.95),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: FFAppState()
                                                        .directorTip,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation4']!),
                                          ),
                                        ),
                                      if (valueOrDefault(
                                              currentUserDocument?.userRole,
                                              '') ==
                                          'parent')
                                        Align(
                                          alignment: AlignmentDirectional(
                                              -0.97, -0.95),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        FFAppState().parentTip,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation5']!),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            RichText(
                              textScaler: MediaQuery.of(context).textScaler,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Next on the schedule:',
                                    style: TextStyle(),
                                  )
                                ],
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
                              textAlign: TextAlign.center,
                            ).animateOnPageLoad(
                                animationsMap['richTextOnPageLoadAnimation6']!),
                            StreamBuilder<List<TimelineEventsRecord>>(
                              stream: queryTimelineEventsRecord(
                                parent: currentUserReference,
                                queryBuilder: (timelineEventsRecord) =>
                                    timelineEventsRecord
                                        .where(
                                          'start',
                                          isGreaterThanOrEqualTo:
                                              getCurrentTimestamp,
                                        )
                                        .orderBy('start'),
                                limit: 20,
                              ),
                              builder: (context, snapshot) {
                                // Customize what your widget looks like when it's loading.
                                if (!snapshot.hasData) {
                                  return CalEmptyStateWidget();
                                }
                                List<TimelineEventsRecord>
                                    listViewTimelineEventsRecordList =
                                    snapshot.data!;
                                if (listViewTimelineEventsRecordList.isEmpty) {
                                  return CalEmptyStateWidget();
                                }

                                return ListView.separated(
                                  padding: EdgeInsets.zero,
                                  primary: false,
                                  physics: NeverScrollableScrollPhysics(),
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
                                            'Keydia_${listViewIndex}_of_${listViewTimelineEventsRecordList.length}'),
                                        title:
                                            listViewTimelineEventsRecord.title,
                                        start:
                                            listViewTimelineEventsRecord.start!,
                                        priority: listViewTimelineEventsRecord
                                            .priority,
                                        eventR: listViewTimelineEventsRecord,
                                        end: listViewTimelineEventsRecord.end,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ].divide(SizedBox(height: 5.0)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (currentUserDocument?.onboarding == false &&
                  currentUserDocument?.teamRef != null)
                Align(
                  alignment: AlignmentDirectional(0.0, 0.0),
                  child: AuthUserStreamWidget(
                    builder: (context) => StreamBuilder<TeamsRecord>(
                      stream: TeamsRecord.getDocument(
                          currentUserDocument!.teamRef!),
                      builder: (context, snapshot) {
                        // Customize what your widget looks like when it's loading.
                        if (!snapshot.hasData) {
                          return Center(
                            child: LinearProgressIndicator(
                              color: FlutterFlowTheme.of(context).primary,
                            ),
                          );
                        }

                        final danzingOnboardingWidgetTeamsRecord =
                            snapshot.data!;

                        return Container(
                          width: 500.0,
                          height: 600.0,
                          child: custom_widgets.DanzingOnboardingWidget(
                            width: 500.0,
                            height: 600.0,
                            displayName: currentUserDisplayName,
                            userRole: valueOrDefault(
                                currentUserDocument?.userRole, ''),
                            isAdmin: valueOrDefault<bool>(
                                currentUserDocument?.isAdmin, false),
                            isIndependent: valueOrDefault<bool>(
                                currentUserDocument?.isIndependent, false),
                            userId: currentUserUid,
                            initialStep: valueOrDefault(
                                currentUserDocument?.onboardingStep, 0),
                            joinCode:
                                danzingOnboardingWidgetTeamsRecord.joinCode,
                            onComplete: () async {
                              await currentUserReference!
                                  .update(createUsersRecordData(
                                onboarding: true,
                              ));
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
