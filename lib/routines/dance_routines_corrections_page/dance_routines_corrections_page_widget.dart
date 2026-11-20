import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/routines_empty_state/routines_empty_state_widget.dart';
import '/components/global_list_controls/global_list_controls.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/routines/create_type_selector/create_type_selector_widget.dart';
import '/routines/routine_change/routine_change_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dance_routines_corrections_page_model.dart';
export 'dance_routines_corrections_page_model.dart';

class DanceRoutinesCorrectionsPageWidget extends StatefulWidget {
  const DanceRoutinesCorrectionsPageWidget({super.key});

  static String routeName = 'DanceRoutinesCorrectionsPage';
  static String routePath = '/danceRoutinesCorrectionsPage';

  @override
  State<DanceRoutinesCorrectionsPageWidget> createState() =>
      _DanceRoutinesCorrectionsPageWidgetState();
}

class _DanceRoutinesCorrectionsPageWidgetState
    extends State<DanceRoutinesCorrectionsPageWidget>
    with TickerProviderStateMixin {
  late DanceRoutinesCorrectionsPageModel _model;
  final _listSearchController = TextEditingController();
  GlobalListSort _listSort = GlobalListSort.latest;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DanceRoutinesCorrectionsPageModel());

    animationsMap.addAll({
      'richTextOnPageLoadAnimation1': AnimationInfo(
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
      'richTextOnPageLoadAnimation2': AnimationInfo(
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
      'richTextOnPageLoadAnimation3': AnimationInfo(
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
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                    context.safePop();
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
              padding: EdgeInsetsDirectional.fromSTEB(30.0, 10.0, 30.0, 10.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.asset(
                            'assets/images/corrections.png',
                            width: 500.0,
                            height: 100.0,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional(-1.0, 0.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (valueOrDefault<bool>(
                                      currentUserDocument?.isIndependent,
                                      false) ||
                                  (valueOrDefault(
                                          currentUserDocument?.userRole, '') ==
                                      'dancer'))
                                Align(
                                  alignment: AlignmentDirectional(-1.0, 0.0),
                                  child: AuthUserStreamWidget(
                                    builder: (context) => RichText(
                                      textScaler:
                                          MediaQuery.of(context).textScaler,
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: currentUserDisplayName,
                                            style: TextStyle(),
                                          ),
                                          TextSpan(
                                            text: '\'s',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Garet',
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primary,
                                                  fontSize: 24.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          )
                                        ],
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
                                      textAlign: TextAlign.start,
                                    ).animateOnPageLoad(animationsMap[
                                        'richTextOnPageLoadAnimation1']!),
                                  ),
                                ),
                              Align(
                                alignment: AlignmentDirectional(-1.0, 0.0),
                                child: RichText(
                                  textScaler: MediaQuery.of(context).textScaler,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Corrections',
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
                                  textAlign: TextAlign.start,
                                ).animateOnPageLoad(animationsMap[
                                    'richTextOnPageLoadAnimation2']!),
                              ),
                            ],
                          ),
                        ),
                        if ((valueOrDefault(
                                    currentUserDocument?.userRole, '') ==
                                'teacher') &&
                            valueOrDefault<bool>(
                                currentUserDocument?.isAdmin, false))
                          Align(
                            alignment: AlignmentDirectional(-1.0, 0.0),
                            child: AuthUserStreamWidget(
                              builder: (context) => Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Align(
                                    alignment: AlignmentDirectional(-1.0, 0.0),
                                    child: RichText(
                                      textScaler:
                                          MediaQuery.of(context).textScaler,
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Your Assigned',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Garet',
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primary,
                                                  fontSize: 24.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          TextSpan(
                                            text: '\nCorrections',
                                            style: TextStyle(),
                                          )
                                        ],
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
                                      textAlign: TextAlign.start,
                                    ).animateOnPageLoad(animationsMap[
                                        'richTextOnPageLoadAnimation3']!),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (valueOrDefault(currentUserDocument?.userRole, '') !=
                        'parent')
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 2.0, 0.0, 2.0),
                        child: AuthUserStreamWidget(
                          builder: (context) => Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              FlutterFlowIconButton(
                                borderRadius: 12.0,
                                buttonSize: 40.0,
                                fillColor:
                                    FlutterFlowTheme.of(context).secondary,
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
                              Builder(
                                builder: (context) => FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 40.0,
                                  fillColor:
                                      FlutterFlowTheme.of(context).primary,
                                  icon: Icon(
                                    Icons.add_card,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryBackground,
                                    size: 24.0,
                                  ),
                                  onPressed: () async {
                                    await showDialog(
                                      context: context,
                                      builder: (dialogContext) {
                                        return Dialog(
                                          elevation: 0,
                                          insetPadding: EdgeInsets.zero,
                                          backgroundColor: Colors.transparent,
                                          alignment: AlignmentDirectional(
                                                  0.0, 0.0)
                                              .resolve(
                                                  Directionality.of(context)),
                                          child: GestureDetector(
                                            onTap: () {
                                              FocusScope.of(dialogContext)
                                                  .unfocus();
                                              FocusManager.instance.primaryFocus
                                                  ?.unfocus();
                                            },
                                            child: CreateTypeSelectorWidget(),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Padding(
                      padding:
                          EdgeInsetsDirectional.fromSTEB(0.0, 2.0, 0.0, 2.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          FlutterFlowIconButton(
                            borderRadius: 8.0,
                            buttonSize: 30.0,
                            fillColor: FlutterFlowTheme.of(context).tertiary,
                            icon: Icon(
                              Icons.star_rounded,
                              color: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              size: 15.0,
                            ),
                            onPressed: () async {
                              await launchURL(
                                  'https://dancevibes.notion.site/danZING-Docs-363872fe57c680d8b56ed173977a170b?source=copy_link');
                            },
                          ),
                          Text(
                            'Double-click on your routine to view \nthe new Costume Dashboard!',
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: 'Garet',
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w500,
                                ),
                            overflow: TextOverflow.clip,
                          ),
                        ].divide(SizedBox(width: 10.0)),
                      ),
                    ),
                    if (valueOrDefault(currentUserDocument?.userRole, '') !=
                        'parent')
                      Align(
                        alignment: AlignmentDirectional(0.0, 0.0),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              20.0, 0.0, 20.0, 10.0),
                          child: AuthUserStreamWidget(
                            builder: (context) =>
                                StreamBuilder<List<RoutinesRecord>>(
                              stream: queryRoutinesRecord(
                                queryBuilder: (routinesRecord) =>
                                    routinesRecord.where(
                                  'invitedUsers',
                                  arrayContains: currentUserReference,
                                ),
                              ),
                              builder: (context, snapshot) {
                                // Customize what your widget looks like when it's loading.
                                if (!snapshot.hasData) {
                                  return RoutinesEmptyStateWidget();
                                }
                                List<RoutinesRecord>
                                    listViewRoutinesRecordList =
                                    filterAndSortList(
                                  items: snapshot.data!,
                                  query: _listSearchController.text,
                                  searchableText: (routine) =>
                                      routine.routineName,
                                  date: (routine) => routine.createdTime,
                                  sort: _listSort,
                                );
                                if (listViewRoutinesRecordList.isEmpty) {
                                  return Center(
                                    child: RoutinesEmptyStateWidget(),
                                  );
                                }

                                return Column(
                                  children: [
                                    GlobalListControls(
                                      controller: _listSearchController,
                                      sort: _listSort,
                                      hintText: 'Search routines...',
                                      onQueryChanged: (_) =>
                                          safeSetState(() {}),
                                      onSortChanged: (value) =>
                                          safeSetState(() => _listSort = value),
                                    ),
                                    ListView.separated(
                                      padding: EdgeInsets.zero,
                                      primary: false,
                                      physics: NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      scrollDirection: Axis.vertical,
                                      itemCount:
                                          listViewRoutinesRecordList.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 10.0),
                                      itemBuilder: (context, listViewIndex) {
                                        final listViewRoutinesRecord =
                                            listViewRoutinesRecordList[
                                                listViewIndex];
                                        return Visibility(
                                          visible: (listViewRoutinesRecord
                                                      .isArchive !=
                                                  true) ||
                                              (listViewRoutinesRecord
                                                      .isArchive ==
                                                  null),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Builder(
                                                builder: (context) => InkWell(
                                                  splashColor:
                                                      Colors.transparent,
                                                  focusColor:
                                                      Colors.transparent,
                                                  hoverColor:
                                                      Colors.transparent,
                                                  highlightColor:
                                                      Colors.transparent,
                                                  onDoubleTap: () async {
                                                    context.pushNamed(
                                                      RoutineBriefWidget
                                                          .routeName,
                                                      queryParameters: {
                                                        'routineRef':
                                                            serializeParam(
                                                          listViewRoutinesRecord
                                                              .reference,
                                                          ParamType
                                                              .DocumentReference,
                                                        ),
                                                        'invitedUsers':
                                                            serializeParam(
                                                          listViewRoutinesRecord
                                                              .invitedUsers,
                                                          ParamType
                                                              .DocumentReference,
                                                          isList: true,
                                                        ),
                                                        'routineName':
                                                            serializeParam(
                                                          listViewRoutinesRecord
                                                              .routineName,
                                                          ParamType.String,
                                                        ),
                                                        'color': serializeParam(
                                                          listViewRoutinesRecord
                                                              .color,
                                                          ParamType.Color,
                                                        ),
                                                      }.withoutNulls,
                                                    );
                                                  },
                                                  onLongPress: () async {
                                                    await showDialog(
                                                      context: context,
                                                      builder: (dialogContext) {
                                                        return Dialog(
                                                          elevation: 0,
                                                          insetPadding:
                                                              EdgeInsets.zero,
                                                          backgroundColor:
                                                              Colors
                                                                  .transparent,
                                                          alignment: AlignmentDirectional(
                                                                  0.0, 0.0)
                                                              .resolve(
                                                                  Directionality.of(
                                                                      context)),
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              FocusScope.of(
                                                                      dialogContext)
                                                                  .unfocus();
                                                              FocusManager
                                                                  .instance
                                                                  .primaryFocus
                                                                  ?.unfocus();
                                                            },
                                                            child:
                                                                RoutineChangeWidget(
                                                              routineRef:
                                                                  listViewRoutinesRecord
                                                                      .reference,
                                                              routineName:
                                                                  listViewRoutinesRecord
                                                                      .routineName,
                                                              invitedUsers:
                                                                  listViewRoutinesRecord
                                                                      .invitedUsers,
                                                              color:
                                                                  listViewRoutinesRecord
                                                                      .color!,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  },
                                                  child: Container(
                                                    width: MediaQuery.sizeOf(
                                                                context)
                                                            .width *
                                                        0.7,
                                                    height: 60.0,
                                                    decoration: BoxDecoration(
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .secondaryBackground,
                                                      boxShadow: [
                                                        BoxShadow(
                                                          blurRadius: 8.0,
                                                          color:
                                                              listViewRoutinesRecord
                                                                  .color!,
                                                          offset: Offset(
                                                            0.0,
                                                            4.0,
                                                          ),
                                                        )
                                                      ],
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12.0),
                                                      shape: BoxShape.rectangle,
                                                      border: Border.all(
                                                        color: valueOrDefault<
                                                            Color>(
                                                          listViewRoutinesRecord
                                                              .color,
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primary,
                                                        ),
                                                        width: 2.0,
                                                      ),
                                                    ),
                                                    child: Align(
                                                      alignment:
                                                          AlignmentDirectional(
                                                              0.0, 0.0),
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(
                                                                    16.0,
                                                                    0.0,
                                                                    16.0,
                                                                    0.0),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            if (listViewRoutinesRecord
                                                                .isClass)
                                                              Icon(
                                                                Icons
                                                                    .class_rounded,
                                                                color:
                                                                    listViewRoutinesRecord
                                                                        .color,
                                                                size: 24.0,
                                                              ),
                                                            if ((listViewRoutinesRecord
                                                                        .invitedUsers
                                                                        .length >
                                                                    1) &&
                                                                (listViewRoutinesRecord
                                                                        .isClass ==
                                                                    false))
                                                              Icon(
                                                                Icons
                                                                    .people_alt,
                                                                color:
                                                                    listViewRoutinesRecord
                                                                        .color,
                                                                size: 24.0,
                                                              ),
                                                            if ((listViewRoutinesRecord
                                                                        .invitedUsers
                                                                        .length ==
                                                                    1) &&
                                                                (listViewRoutinesRecord
                                                                        .isClass ==
                                                                    false))
                                                              Icon(
                                                                Icons.person,
                                                                color:
                                                                    listViewRoutinesRecord
                                                                        .color,
                                                                size: 24.0,
                                                              ),
                                                            Text(
                                                              listViewRoutinesRecord
                                                                  .routineName,
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyMedium
                                                                  .override(
                                                                    fontFamily:
                                                                        'Garet',
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primaryText,
                                                                    fontSize:
                                                                        16.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                            InkWell(
                                                              splashColor: Colors
                                                                  .transparent,
                                                              focusColor: Colors
                                                                  .transparent,
                                                              hoverColor: Colors
                                                                  .transparent,
                                                              highlightColor:
                                                                  Colors
                                                                      .transparent,
                                                              onTap: () async {
                                                                context
                                                                    .pushNamed(
                                                                  RoutineDetailsPageWidget
                                                                      .routeName,
                                                                  queryParameters:
                                                                      {
                                                                    'routineRef':
                                                                        serializeParam(
                                                                      listViewRoutinesRecord
                                                                          .reference,
                                                                      ParamType
                                                                          .DocumentReference,
                                                                    ),
                                                                    'audioUrl':
                                                                        serializeParam(
                                                                      listViewRoutinesRecord
                                                                          .musicAudio,
                                                                      ParamType
                                                                          .String,
                                                                    ),
                                                                  }.withoutNulls,
                                                                );
                                                              },
                                                              child: Icon(
                                                                Icons
                                                                    .chevron_right_rounded,
                                                                color:
                                                                    listViewRoutinesRecord
                                                                        .color,
                                                                size: 24.0,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    if (valueOrDefault(currentUserDocument?.userRole, '') ==
                        'parent')
                      Align(
                        alignment: AlignmentDirectional(0.0, 0.0),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              20.0, 0.0, 20.0, 10.0),
                          child: AuthUserStreamWidget(
                            builder: (context) =>
                                StreamBuilder<List<RoutinesRecord>>(
                              stream: queryRoutinesRecord(
                                queryBuilder: (routinesRecord) =>
                                    routinesRecord.where(
                                  'invitedUsers',
                                  arrayContains: currentUserReference,
                                ),
                              ),
                              builder: (context, snapshot) {
                                // Customize what your widget looks like when it's loading.
                                if (!snapshot.hasData) {
                                  return RoutinesEmptyStateWidget();
                                }
                                List<RoutinesRecord>
                                    listViewRoutinesRecordList =
                                    filterAndSortList(
                                  items: snapshot.data!,
                                  query: _listSearchController.text,
                                  searchableText: (routine) =>
                                      routine.routineName,
                                  date: (routine) => routine.createdTime,
                                  sort: _listSort,
                                );
                                if (listViewRoutinesRecordList.isEmpty) {
                                  return Center(
                                    child: RoutinesEmptyStateWidget(),
                                  );
                                }

                                return ListView.separated(
                                  padding: EdgeInsets.zero,
                                  primary: false,
                                  physics: NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  scrollDirection: Axis.vertical,
                                  itemCount: listViewRoutinesRecordList.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 10.0),
                                  itemBuilder: (context, listViewIndex) {
                                    final listViewRoutinesRecord =
                                        listViewRoutinesRecordList[
                                            listViewIndex];
                                    return Visibility(
                                      visible: (listViewRoutinesRecord
                                                  .isArchive !=
                                              true) ||
                                          (listViewRoutinesRecord.isArchive ==
                                              null),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: MediaQuery.sizeOf(context)
                                                    .width *
                                                0.7,
                                            height: 60.0,
                                            decoration: BoxDecoration(
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryBackground,
                                              boxShadow: [
                                                BoxShadow(
                                                  blurRadius: 8.0,
                                                  color: listViewRoutinesRecord
                                                      .color!,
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
                                                  listViewRoutinesRecord.color,
                                                  FlutterFlowTheme.of(context)
                                                      .primary,
                                                ),
                                                width: 2.0,
                                              ),
                                            ),
                                            child: Align(
                                              alignment: AlignmentDirectional(
                                                  0.0, 0.0),
                                              child: Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        16.0, 0.0, 16.0, 0.0),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    if (listViewRoutinesRecord
                                                        .isClass)
                                                      Icon(
                                                        Icons.class_rounded,
                                                        color:
                                                            listViewRoutinesRecord
                                                                .color,
                                                        size: 24.0,
                                                      ),
                                                    if ((listViewRoutinesRecord
                                                                .invitedUsers
                                                                .length >
                                                            1) &&
                                                        (listViewRoutinesRecord
                                                                .isClass ==
                                                            false))
                                                      Icon(
                                                        Icons.people_alt,
                                                        color:
                                                            listViewRoutinesRecord
                                                                .color,
                                                        size: 24.0,
                                                      ),
                                                    if ((listViewRoutinesRecord
                                                                .invitedUsers
                                                                .length ==
                                                            1) &&
                                                        (listViewRoutinesRecord
                                                                .isClass ==
                                                            false))
                                                      Icon(
                                                        Icons.person,
                                                        color:
                                                            listViewRoutinesRecord
                                                                .color,
                                                        size: 24.0,
                                                      ),
                                                    Text(
                                                      listViewRoutinesRecord
                                                          .routineName,
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .bodyMedium
                                                          .override(
                                                            fontFamily: 'Garet',
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .primaryText,
                                                            fontSize: 16.0,
                                                            letterSpacing: 0.0,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                    ),
                                                    InkWell(
                                                      splashColor:
                                                          Colors.transparent,
                                                      focusColor:
                                                          Colors.transparent,
                                                      hoverColor:
                                                          Colors.transparent,
                                                      highlightColor:
                                                          Colors.transparent,
                                                      onTap: () async {
                                                        context.pushNamed(
                                                          DancerCorrectionsWidget
                                                              .routeName,
                                                          queryParameters: {
                                                            'routineRef':
                                                                serializeParam(
                                                              listViewRoutinesRecord
                                                                  .reference,
                                                              ParamType
                                                                  .DocumentReference,
                                                            ),
                                                            'audioUrl':
                                                                serializeParam(
                                                              listViewRoutinesRecord
                                                                  .musicAudio,
                                                              ParamType.String,
                                                            ),
                                                          }.withoutNulls,
                                                        );
                                                      },
                                                      child: Icon(
                                                        Icons
                                                            .chevron_right_rounded,
                                                        color:
                                                            listViewRoutinesRecord
                                                                .color,
                                                        size: 24.0,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    if ((valueOrDefault(currentUserDocument?.userRole, '') ==
                            'dancer') ||
                        valueOrDefault<bool>(
                            currentUserDocument?.isIndependent, false))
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
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onDoubleTap: () async {
                                    await Future.wait([
                                      Future(() async {
                                        await Clipboard.setData(ClipboardData(
                                            text:
                                                'thought you might like this! it\'s called danZING and it\'s made specifically for dancers. i use it to keep track of dance stuff. https://apps.apple.com/us/app/danzing/id6756503285'));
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
                                  child: FlutterFlowIconButton(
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
                                                    'thought you might like this! it\'s called danZING and it\'s made specifically for dancers. i use it to keep track of dance stuff. https://play.google.com/store/apps/details?id=com.mycompany.danzing&pcampaignid=web_share'));
                                          } else {
                                            await Clipboard.setData(ClipboardData(
                                                text:
                                                    'thought you might like this! it\'s called danZING and it\'s made specifically for dancers. i use it to keep track of dance stuff. https://apps.apple.com/us/app/danzing/id6756503285'));
                                          }

                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'danZING link copied to clipboard!',
                                                style: TextStyle(
                                                  color: FlutterFlowTheme.of(
                                                          context)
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
                                ),
                                Text(
                                  'know a dancer who\'d love this?',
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
                  ].divide(SizedBox(height: 10.0)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
