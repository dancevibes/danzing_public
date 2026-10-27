import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/files_empty_state/files_empty_state_widget.dart';
import '/components/global_list_controls/global_list_controls.dart';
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
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'file_storage_page_model.dart';
export 'file_storage_page_model.dart';

class FileStoragePageWidget extends StatefulWidget {
  const FileStoragePageWidget({super.key});

  static String routeName = 'FileStoragePage';
  static String routePath = '/fileStoragePage';

  @override
  State<FileStoragePageWidget> createState() => _FileStoragePageWidgetState();
}

class _FileStoragePageWidgetState extends State<FileStoragePageWidget>
    with TickerProviderStateMixin {
  late FileStoragePageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => FileStoragePageModel());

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
                  FlutterFlowTheme.of(context).fileGradientBase,
                  FlutterFlowTheme.of(context).fileGradientStop
                ],
                stops: [0.0, 0.75],
                begin: AlignmentDirectional(-0.34, 1.0),
                end: AlignmentDirectional(0.34, -1.0),
              ),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(30.0, 20.0, 30.0, 10.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.asset(
                            'assets/images/files.png',
                            width: 500.0,
                            height: 100.0,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional(-1.0, 0.0),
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
                                      style: TextStyle(
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '\'s',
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
                                    )
                                  ],
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                textAlign: TextAlign.start,
                              ).animateOnPageLoad(animationsMap[
                                  'richTextOnPageLoadAnimation1']!),
                              Align(
                                alignment: AlignmentDirectional(-1.0, 0.0),
                                child: RichText(
                                  textScaler: MediaQuery.of(context).textScaler,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Files',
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
                        Align(
                          alignment: AlignmentDirectional(10.02, 2.15),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 100.0, 0.0, 10.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.end,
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
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (valueOrDefault(currentUserDocument?.userRole, '') !=
                        'parent')
                      AuthUserStreamWidget(
                        builder: (context) =>
                            StreamBuilder<List<RoutinesRecord>>(
                          stream: queryRoutinesRecord(
                            queryBuilder: (routinesRecord) => routinesRecord
                                .where(
                                  'teamRef',
                                  isEqualTo: currentUserDocument?.teamRef,
                                )
                                .where(
                                  'invitedUsers',
                                  arrayContains: currentUserReference,
                                ),
                          ),
                          builder: (context, snapshot) {
                            // Customize what your widget looks like when it's loading.
                            if (!snapshot.hasData) {
                              return FilesEmptyStateWidget();
                            }
                            List<RoutinesRecord> listViewRoutinesRecordList =
                                filterAndSortList(
                              items: snapshot.data!,
                              query: '',
                              searchableText: (routine) =>
                                  routine.routineName,
                              date: (routine) => routine.createdTime,
                            );
                            if (listViewRoutinesRecordList.isEmpty) {
                              return RoutinesEmptyStateWidget();
                            }

                            return ListView.separated(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              scrollDirection: Axis.vertical,
                              itemCount: listViewRoutinesRecordList.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 10.0),
                              itemBuilder: (context, listViewIndex) {
                                final listViewRoutinesRecord =
                                    listViewRoutinesRecordList[listViewIndex];
                                return Visibility(
                                  visible: (listViewRoutinesRecord.isArchive !=
                                          true) ||
                                      (listViewRoutinesRecord.isArchive ==
                                          null),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12.0),
                                    child: Container(
                                      width: 20.0,
                                      height: 90.0,
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        shape: BoxShape.rectangle,
                                        border: Border.all(
                                          color: FlutterFlowTheme.of(context)
                                              .video,
                                          width: 4.0,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.file_copy,
                                                color: listViewRoutinesRecord
                                                    .color,
                                                size: 50.0,
                                              ),
                                              if (listViewRoutinesRecord
                                                  .isClass)
                                                Icon(
                                                  Icons.class_rounded,
                                                  color: listViewRoutinesRecord
                                                      .color,
                                                  size: 40.0,
                                                ),
                                              if ((listViewRoutinesRecord
                                                          .invitedUsers.length >
                                                      1) &&
                                                  (listViewRoutinesRecord
                                                          .isClass ==
                                                      false))
                                                Icon(
                                                  Icons.people_alt,
                                                  color: listViewRoutinesRecord
                                                      .color,
                                                  size: 40.0,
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
                                                  color: listViewRoutinesRecord
                                                      .color,
                                                  size: 40.0,
                                                ),
                                              Text(
                                                listViewRoutinesRecord
                                                    .routineName,
                                                style:
                                                    FlutterFlowTheme.of(context)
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
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  if (listViewRoutinesRecord
                                                          .reference ==
                                                      null) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Unable to show files in this routine.',
                                                          style: TextStyle(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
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
                                                  } else {
                                                    if (listViewRoutinesRecord
                                                        .isClass) {
                                                      context.pushNamed(
                                                        ClassFilesPageWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'routineRef':
                                                              serializeParam(
                                                            listViewRoutinesRecord
                                                                .reference,
                                                            ParamType
                                                                .DocumentReference,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    } else {
                                                      context.pushNamed(
                                                        RoutineFilesPageWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'routineRef':
                                                              serializeParam(
                                                            listViewRoutinesRecord
                                                                .reference,
                                                            ParamType
                                                                .DocumentReference,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    }
                                                  }
                                                },
                                                child: Icon(
                                                  Icons.chevron_right_rounded,
                                                  color: listViewRoutinesRecord
                                                      .color,
                                                  size: 50.0,
                                                ),
                                              ),
                                            ],
                                          ),
                                          FutureBuilder<int>(
                                            future: queryFilesRecordCount(
                                              queryBuilder: (filesRecord) =>
                                                  filesRecord.where(
                                                'routineRef',
                                                isEqualTo:
                                                    listViewRoutinesRecord
                                                        .reference,
                                              ),
                                            ),
                                            builder: (context, snapshot) {
                                              // Customize what your widget looks like when it's loading.
                                              if (!snapshot.hasData) {
                                                return Center(
                                                  child:
                                                      LinearProgressIndicator(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                                  ),
                                                );
                                              }
                                              int rowCount = snapshot.data!;

                                              return Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  RichText(
                                                    textScaler:
                                                        MediaQuery.of(context)
                                                            .textScaler,
                                                    text: TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: rowCount
                                                              .toString(),
                                                          style: FlutterFlowTheme
                                                                  .of(context)
                                                              .bodyMedium
                                                              .override(
                                                                fontFamily:
                                                                    'Garet',
                                                                letterSpacing:
                                                                    0.0,
                                                              ),
                                                        ),
                                                        TextSpan(
                                                          text: ' files',
                                                          style: FlutterFlowTheme
                                                                  .of(context)
                                                              .bodyMedium
                                                              .override(
                                                                fontFamily:
                                                                    'Garet',
                                                                letterSpacing:
                                                                    0.0,
                                                              ),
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
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    if (valueOrDefault(currentUserDocument?.userRole, '') ==
                        'parent')
                      AuthUserStreamWidget(
                        builder: (context) =>
                            StreamBuilder<List<RoutinesRecord>>(
                          stream: queryRoutinesRecord(
                            queryBuilder: (routinesRecord) =>
                                routinesRecord.whereArrayContainsAny(
                                    'invitedUsers',
                                    (currentUserDocument?.parentOf?.toList() ??
                                        [])),
                          ),
                          builder: (context, snapshot) {
                            // Customize what your widget looks like when it's loading.
                            if (!snapshot.hasData) {
                              return LoadingOverlayWidget(
                                loader: '',
                              );
                            }
                            List<RoutinesRecord> listViewRoutinesRecordList =
                                filterAndSortList(
                              items: snapshot.data!,
                              query: '',
                              searchableText: (routine) => routine.routineName,
                              date: (routine) => routine.createdTime,
                            );
                            if (listViewRoutinesRecordList.isEmpty) {
                              return RoutinesEmptyStateWidget();
                            }

                            return ListView.separated(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              scrollDirection: Axis.vertical,
                              itemCount: listViewRoutinesRecordList.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 10.0),
                              itemBuilder: (context, listViewIndex) {
                                final listViewRoutinesRecord =
                                    listViewRoutinesRecordList[listViewIndex];
                                return Visibility(
                                  visible: (listViewRoutinesRecord.isArchive !=
                                          true) ||
                                      (listViewRoutinesRecord.isArchive ==
                                          null),
                                  child: InkWell(
                                    splashColor: Colors.transparent,
                                    focusColor: Colors.transparent,
                                    hoverColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    onTap: () async {
                                      if (listViewRoutinesRecord.reference ==
                                          null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Unable to show files in this routine.',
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
                                                    .error,
                                          ),
                                        );
                                      } else {
                                        if (listViewRoutinesRecord.isClass) {
                                          context.pushNamed(
                                            ClassFilesPageWidget.routeName,
                                            queryParameters: {
                                              'routineRef': serializeParam(
                                                listViewRoutinesRecord
                                                    .reference,
                                                ParamType.DocumentReference,
                                              ),
                                            }.withoutNulls,
                                          );
                                        } else {
                                          context.pushNamed(
                                            RoutineFilesPageWidget.routeName,
                                            queryParameters: {
                                              'routineRef': serializeParam(
                                                listViewRoutinesRecord
                                                    .reference,
                                                ParamType.DocumentReference,
                                              ),
                                            }.withoutNulls,
                                          );
                                        }
                                      }
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12.0),
                                      child: Container(
                                        width: 20.0,
                                        height: 90.0,
                                        decoration: BoxDecoration(
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                          shape: BoxShape.rectangle,
                                          border: Border.all(
                                            color: FlutterFlowTheme.of(context)
                                                .video,
                                            width: 4.0,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.file_copy,
                                                  color: listViewRoutinesRecord
                                                      .color,
                                                  size: 50.0,
                                                ),
                                                if (listViewRoutinesRecord
                                                    .isClass)
                                                  Icon(
                                                    Icons.class_rounded,
                                                    color:
                                                        listViewRoutinesRecord
                                                            .color,
                                                    size: 24.0,
                                                  ),
                                                if (listViewRoutinesRecord
                                                        .invitedUsers.length >
                                                    1)
                                                  Icon(
                                                    Icons.people_alt,
                                                    color:
                                                        listViewRoutinesRecord
                                                            .color,
                                                    size: 24.0,
                                                  ),
                                                if (listViewRoutinesRecord
                                                        .invitedUsers.length ==
                                                    1)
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
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily: 'Garet',
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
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
                                                    if (listViewRoutinesRecord
                                                            .reference ==
                                                        null) {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Unable to show files in this routine.',
                                                            style: TextStyle(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                            ),
                                                          ),
                                                          duration: Duration(
                                                              milliseconds:
                                                                  4000),
                                                          backgroundColor:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .error,
                                                        ),
                                                      );
                                                    } else {
                                                      if (listViewRoutinesRecord
                                                          .isClass) {
                                                        context.pushNamed(
                                                          ClassFilesPageWidget
                                                              .routeName,
                                                          queryParameters: {
                                                            'routineRef':
                                                                serializeParam(
                                                              listViewRoutinesRecord
                                                                  .reference,
                                                              ParamType
                                                                  .DocumentReference,
                                                            ),
                                                          }.withoutNulls,
                                                        );
                                                      } else {
                                                        context.pushNamed(
                                                            FileStoragePageWidget
                                                                .routeName);
                                                      }
                                                    }
                                                  },
                                                  child: Icon(
                                                    Icons.chevron_right_rounded,
                                                    color:
                                                        listViewRoutinesRecord
                                                            .color,
                                                    size: 50.0,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            FutureBuilder<int>(
                                              future: queryFilesRecordCount(
                                                queryBuilder: (filesRecord) =>
                                                    filesRecord.where(
                                                  'routineRef',
                                                  isEqualTo:
                                                      listViewRoutinesRecord
                                                          .reference,
                                                ),
                                              ),
                                              builder: (context, snapshot) {
                                                // Customize what your widget looks like when it's loading.
                                                if (!snapshot.hasData) {
                                                  return Center(
                                                    child:
                                                        LinearProgressIndicator(
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primary,
                                                    ),
                                                  );
                                                }
                                                int rowCount = snapshot.data!;

                                                return Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    RichText(
                                                      textScaler:
                                                          MediaQuery.of(context)
                                                              .textScaler,
                                                      text: TextSpan(
                                                        children: [
                                                          TextSpan(
                                                            text: rowCount
                                                                .toString(),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .bodyMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Garet',
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                          ),
                                                          TextSpan(
                                                            text: ' files',
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .bodyMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Garet',
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                          )
                                                        ],
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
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
                                                    ),
                                                  ],
                                                );
                                              },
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
