import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/components/global_list_controls/global_list_controls.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'archive_home_model.dart';
export 'archive_home_model.dart';

class ArchiveHomeWidget extends StatefulWidget {
  const ArchiveHomeWidget({
    super.key,
    this.filesRef,
  });

  final DocumentReference? filesRef;

  static String routeName = 'ArchiveHome';
  static String routePath = '/archiveHome';

  @override
  State<ArchiveHomeWidget> createState() => _ArchiveHomeWidgetState();
}

class _ArchiveHomeWidgetState extends State<ArchiveHomeWidget>
    with TickerProviderStateMixin {
  late ArchiveHomeModel _model;
  final _listSearchController = TextEditingController();
  GlobalListSort _listSort = GlobalListSort.latest;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ArchiveHomeModel());

    animationsMap.addAll({
      'textOnPageLoadAnimation': AnimationInfo(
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
              color: FlutterFlowTheme.of(context).secondaryBackground,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(30.0, 10.0, 30.0, 10.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GradientText(
                          '2025- 2026\ndanZING Archive',
                          textAlign: TextAlign.center,
                          style:
                              FlutterFlowTheme.of(context).bodyMedium.override(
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
                          overflow: TextOverflow.clip,
                        ).animateOnPageLoad(
                            animationsMap['textOnPageLoadAnimation']!),
                      ],
                    ),
                    if (valueOrDefault(currentUserDocument?.userRole, '') !=
                        'parent')
                      Align(
                        alignment: AlignmentDirectional(0.0, 0.0),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              20.0, 10.0, 0.0, 10.0),
                          child: AuthUserStreamWidget(
                            builder: (context) =>
                                StreamBuilder<List<RoutinesRecord>>(
                              stream: queryRoutinesRecord(
                                queryBuilder: (routinesRecord) => routinesRecord
                                    .where(
                                      'isArchive',
                                      isEqualTo: true,
                                    )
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
                                  return LoadingOverlayWidget(
                                    loader: '',
                                  );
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
                                      hintText: 'Search archived routines...',
                                      onQueryChanged: (_) =>
                                          safeSetState(() {}),
                                      onSortChanged: (value) =>
                                          safeSetState(() => _listSort = value),
                                    ),
                                    ReorderableListView.builder(
                                      padding: EdgeInsets.zero,
                                      primary: false,
                                      proxyDecorator: (Widget child, int index,
                                              Animation<double> animation) =>
                                          Material(
                                              color: Colors.transparent,
                                              child: child),
                                      buildDefaultDragHandles: false,
                                      shrinkWrap: true,
                                      scrollDirection: Axis.vertical,
                                      itemCount:
                                          listViewRoutinesRecordList.length,
                                      itemBuilder: (context, listViewIndex) {
                                        final listViewRoutinesRecord =
                                            listViewRoutinesRecordList[
                                                listViewIndex];
                                        return MouseRegion(
                                          key: ValueKey("ListView_54oz0gnt" +
                                              '_' +
                                              listViewIndex.toString()),
                                          cursor: SystemMouseCursors.grab,
                                          child: ReorderableDragStartListener(
                                            index: listViewIndex,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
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
                                                    context.goNamed(
                                                      ArchiveRoutineWidget
                                                          .routeName,
                                                      queryParameters: {
                                                        'routineRef':
                                                            serializeParam(
                                                          listViewRoutinesRecord
                                                              .reference,
                                                          ParamType
                                                              .DocumentReference,
                                                        ),
                                                        'filesRef':
                                                            serializeParam(
                                                          widget!.filesRef,
                                                          ParamType
                                                              .DocumentReference,
                                                        ),
                                                        'routineName':
                                                            serializeParam(
                                                          listViewRoutinesRecord
                                                              .routineName,
                                                          ParamType.String,
                                                        ),
                                                      }.withoutNulls,
                                                    );
                                                  },
                                                  child: Container(
                                                    width: MediaQuery.sizeOf(
                                                                context)
                                                            .width *
                                                        0.6,
                                                    height: 50.0,
                                                    decoration: BoxDecoration(
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .secondaryBackground,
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
                                                        width: 4.0,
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
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              valueOrDefault<
                                                                  String>(
                                                                listViewRoutinesRecord
                                                                    .routineName,
                                                                'solo',
                                                              ),
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyMedium
                                                                  .override(
                                                                    fontFamily:
                                                                        'Garet',
                                                                    color: Color(
                                                                        0xFF888780),
                                                                    fontSize:
                                                                        16.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      onReorder: (int reorderableOldIndex,
                                          int reorderableNewIndex) async {},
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
                              20.0, 10.0, 0.0, 10.0),
                          child: AuthUserStreamWidget(
                            builder: (context) =>
                                StreamBuilder<List<RoutinesRecord>>(
                              stream: queryRoutinesRecord(
                                queryBuilder: (routinesRecord) => routinesRecord
                                    .where(
                                      'isArchive',
                                      isEqualTo: true,
                                    )
                                    .where(
                                      'teamRef',
                                      isEqualTo: currentUserDocument?.teamRef,
                                    )
                                    .whereArrayContainsAny(
                                        'invitedUsers',
                                        (currentUserDocument?.parentOf
                                                ?.toList() ??
                                            [])),
                              ),
                              builder: (context, snapshot) {
                                // Customize what your widget looks like when it's loading.
                                if (!snapshot.hasData) {
                                  return LoadingOverlayWidget(
                                    loader: '',
                                  );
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
                                      hintText: 'Search archived routines...',
                                      onQueryChanged: (_) =>
                                          safeSetState(() {}),
                                      onSortChanged: (value) =>
                                          safeSetState(() => _listSort = value),
                                    ),
                                    ReorderableListView.builder(
                                      padding: EdgeInsets.zero,
                                      primary: false,
                                      proxyDecorator: (Widget child, int index,
                                              Animation<double> animation) =>
                                          Material(
                                              color: Colors.transparent,
                                              child: child),
                                      buildDefaultDragHandles: false,
                                      shrinkWrap: true,
                                      scrollDirection: Axis.vertical,
                                      itemCount:
                                          listViewRoutinesRecordList.length,
                                      itemBuilder: (context, listViewIndex) {
                                        final listViewRoutinesRecord =
                                            listViewRoutinesRecordList[
                                                listViewIndex];
                                        return MouseRegion(
                                          key: ValueKey("ListView_cdvd6pss" +
                                              '_' +
                                              listViewIndex.toString()),
                                          cursor: SystemMouseCursors.grab,
                                          child: ReorderableDragStartListener(
                                            index: listViewIndex,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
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
                                                    context.goNamed(
                                                      ArchiveRoutineWidget
                                                          .routeName,
                                                      queryParameters: {
                                                        'routineRef':
                                                            serializeParam(
                                                          listViewRoutinesRecord
                                                              .reference,
                                                          ParamType
                                                              .DocumentReference,
                                                        ),
                                                        'filesRef':
                                                            serializeParam(
                                                          widget!.filesRef,
                                                          ParamType
                                                              .DocumentReference,
                                                        ),
                                                        'routineName':
                                                            serializeParam(
                                                          listViewRoutinesRecord
                                                              .routineName,
                                                          ParamType.String,
                                                        ),
                                                      }.withoutNulls,
                                                    );
                                                  },
                                                  child: Container(
                                                    width: MediaQuery.sizeOf(
                                                                context)
                                                            .width *
                                                        0.6,
                                                    height: 50.0,
                                                    decoration: BoxDecoration(
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .secondaryBackground,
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
                                                        width: 4.0,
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
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              valueOrDefault<
                                                                  String>(
                                                                listViewRoutinesRecord
                                                                    .routineName,
                                                                'solo',
                                                              ),
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyMedium
                                                                  .override(
                                                                    fontFamily:
                                                                        'Garet',
                                                                    color: Color(
                                                                        0xFF888780),
                                                                    fontSize:
                                                                        16.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      onReorder: (int reorderableOldIndex,
                                          int reorderableNewIndex) async {},
                                    ),
                                  ],
                                );
                              },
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
