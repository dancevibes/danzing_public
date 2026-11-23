import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/archive_empty_state/archive_empty_state_widget.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/files_feature/edit_audio_name/edit_audio_name_widget.dart';
import '/files_feature/edit_vid_name/edit_vid_name_widget.dart';
import '/flutter_flow/flutter_flow_audio_player.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'archive_routine_model.dart';
export 'archive_routine_model.dart';

class ArchiveRoutineWidget extends StatefulWidget {
  const ArchiveRoutineWidget({
    super.key,
    required this.routineRef,
    required this.filesRef,
    this.musicAudio,
    this.musicName,
    this.musicPath,
    required this.routineName,
  });

  final DocumentReference? routineRef;
  final DocumentReference? filesRef;
  final String? musicAudio;
  final String? musicName;
  final String? musicPath;
  final String? routineName;

  static String routeName = 'ArchiveRoutine';
  static String routePath = '/archiveRoutine';

  @override
  State<ArchiveRoutineWidget> createState() => _ArchiveRoutineWidgetState();
}

class _ArchiveRoutineWidgetState extends State<ArchiveRoutineWidget>
    with TickerProviderStateMixin {
  late ArchiveRoutineModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ArchiveRoutineModel());

    _model.tabBarController = TabController(
      vsync: this,
      length: 2,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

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
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(70.0),
          child: AppBar(
            backgroundColor: FlutterFlowTheme.of(context).primary,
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
            title: Text(
              valueOrDefault<String>(widget!.routineName, 'solo'),
              style: Theme.of(context).appBarTheme.titleTextStyle,
            ),
            actions: [],
            centerTitle: true,
          ),
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Container(
                  width: MediaQuery.sizeOf(context).width,
                  height: MediaQuery.sizeOf(context).height,
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment(0.0, 0),
                        child: TabBar(
                          labelColor: FlutterFlowTheme.of(context).primaryText,
                          unselectedLabelColor: FlutterFlowTheme.of(
                            context,
                          ).secondaryText,
                          labelStyle: FlutterFlowTheme.of(context).titleMedium
                              .override(
                                fontFamily: 'Garet',
                                letterSpacing: 0.0,
                              ),
                          unselectedLabelStyle: FlutterFlowTheme.of(context)
                              .titleMedium
                              .override(
                                fontFamily: 'Garet',
                                letterSpacing: 0.0,
                              ),
                          indicatorColor: FlutterFlowTheme.of(context).primary,
                          tabs: [
                            Tab(text: 'Corrections'),
                            Tab(text: 'Files'),
                          ],
                          controller: _model.tabBarController,
                          onTap: (i) async {
                            [() async {}, () async {}][i]();
                          },
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _model.tabBarController,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                12.0,
                                12.0,
                                12.0,
                                0.0,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  StreamBuilder<List<FeedbackSessionRecord>>(
                                    stream: queryFeedbackSessionRecord(
                                      queryBuilder: (feedbackSessionRecord) =>
                                          feedbackSessionRecord
                                              .where(
                                                'routineRef',
                                                isEqualTo: widget!.routineRef,
                                              )
                                              .orderBy(
                                                'sessionDate',
                                                descending: true,
                                              ),
                                    ),
                                    builder: (context, snapshot) {
                                      // Customize what your widget looks like when it's loading.
                                      if (!snapshot.hasData) {
                                        return LoadingOverlayWidget();
                                      }
                                      List<FeedbackSessionRecord>
                                      listViewFeedbackSessionRecordList =
                                          snapshot.data!;
                                      if (listViewFeedbackSessionRecordList
                                          .isEmpty) {
                                        return Center(
                                          child: ArchiveEmptyStateWidget(),
                                        );
                                      }

                                      return ReorderableListView.builder(
                                        padding: EdgeInsets.zero,
                                        primary: false,
                                        proxyDecorator:
                                            (
                                              Widget child,
                                              int index,
                                              Animation<double> animation,
                                            ) => Material(
                                              color: Colors.transparent,
                                              child: child,
                                            ),
                                        buildDefaultDragHandles: false,
                                        shrinkWrap: true,
                                        scrollDirection: Axis.vertical,
                                        itemCount:
                                            listViewFeedbackSessionRecordList
                                                .length,
                                        itemBuilder: (context, listViewIndex) {
                                          final listViewFeedbackSessionRecord =
                                              listViewFeedbackSessionRecordList[listViewIndex];
                                          return MouseRegion(
                                            key: ValueKey(
                                              "ListView_tb82lm7s" +
                                                  '_' +
                                                  listViewIndex.toString(),
                                            ),
                                            cursor: SystemMouseCursors.grab,
                                            child: ReorderableDragStartListener(
                                              index: listViewIndex,
                                              child: InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  context.pushNamed(
                                                    ViewCorrectionItemsPageWidget
                                                        .routeName,
                                                    queryParameters: {
                                                      'sessionRef': serializeParam(
                                                        listViewFeedbackSessionRecord
                                                            .reference,
                                                        ParamType
                                                            .DocumentReference,
                                                      ),
                                                      'routineRef': serializeParam(
                                                        widget!.routineRef,
                                                        ParamType
                                                            .DocumentReference,
                                                      ),
                                                      'audioUrl':
                                                          serializeParam(
                                                            widget!.musicAudio,
                                                            ParamType.String,
                                                          ),
                                                    }.withoutNulls,
                                                  );
                                                },
                                                child: Container(
                                                  width: 50.0,
                                                  height: 50.0,
                                                  decoration: BoxDecoration(
                                                    color: FlutterFlowTheme.of(
                                                      context,
                                                    ).secondaryBackground,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12.0,
                                                        ),
                                                    shape: BoxShape.rectangle,
                                                    border: Border.all(
                                                      color: Color(0xFF26215C),
                                                      width: 4.0,
                                                    ),
                                                  ),
                                                  child: Align(
                                                    alignment:
                                                        AlignmentDirectional(
                                                          0.0,
                                                          0.0,
                                                        ),
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional.fromSTEB(
                                                            16.0,
                                                            0.0,
                                                            16.0,
                                                            0.0,
                                                          ),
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
                                                            dateTimeFormat(
                                                              "yMMMd",
                                                              listViewFeedbackSessionRecord
                                                                  .sessionDate!,
                                                            ),
                                                            style:
                                                                FlutterFlowTheme.of(
                                                                  context,
                                                                ).bodyMedium.override(
                                                                  fontFamily:
                                                                      'Garet',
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
                                            ),
                                          );
                                        },
                                        onReorder:
                                            (
                                              int reorderableOldIndex,
                                              int reorderableNewIndex,
                                            ) async {},
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                if ((widget!.musicName != null &&
                                        widget!.musicName != '') &&
                                    (widget!.musicPath != null &&
                                        widget!.musicPath != ''))
                                  Container(
                                    width: 365.0,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.0),
                                      border: Border.all(
                                        color: FlutterFlowTheme.of(
                                          context,
                                        ).audio,
                                        width: 3.0,
                                      ),
                                    ),
                                    child: FlutterFlowAudioPlayer(
                                      audio: Audio.network(
                                        widget!.musicPath!,
                                        metas: Metas(title: widget!.musicName),
                                      ),
                                      titleTextStyle:
                                          FlutterFlowTheme.of(
                                            context,
                                          ).titleLarge.override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(
                                              context,
                                            ).audio,
                                            letterSpacing: 0.0,
                                          ),
                                      playbackDurationTextStyle:
                                          FlutterFlowTheme.of(
                                            context,
                                          ).labelMedium.override(
                                            fontFamily: 'Garet',
                                            letterSpacing: 0.0,
                                          ),
                                      fillColor: FlutterFlowTheme.of(
                                        context,
                                      ).secondaryBackground,
                                      playbackButtonColor: FlutterFlowTheme.of(
                                        context,
                                      ).audio,
                                      activeTrackColor: FlutterFlowTheme.of(
                                        context,
                                      ).tertiary,
                                      inactiveTrackColor: FlutterFlowTheme.of(
                                        context,
                                      ).alternate,
                                      elevation: 0.0,
                                      pauseOnNavigate: false,
                                      playInBackground:
                                          PlayInBackground.enabled,
                                    ),
                                  ),
                                FlutterFlowDropDown<String>(
                                  controller: _model.dropDownValueController ??=
                                      FormFieldController<String>(
                                        _model.dropDownValue ??= 'choreography',
                                      ),
                                  options: List<String>.from([
                                    'choreography',
                                    'rehearsal',
                                    'performance',
                                  ]),
                                  optionLabels: [
                                    'Choreography',
                                    'Rehearsal',
                                    'Performance',
                                  ],
                                  onChanged: (val) => safeSetState(
                                    () => _model.dropDownValue = val,
                                  ),
                                  width: 365.0,
                                  height: 40.0,
                                  textStyle: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(
                                          context,
                                        ).secondaryBackground,
                                        letterSpacing: 0.0,
                                      ),
                                  hintText: 'Select a subfolder',
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).secondaryBackground,
                                    size: 24.0,
                                  ),
                                  fillColor: FlutterFlowTheme.of(
                                    context,
                                  ).tertiary,
                                  elevation: 5.0,
                                  borderColor: FlutterFlowTheme.of(
                                    context,
                                  ).secondaryBackground,
                                  borderWidth: 2.0,
                                  borderRadius: 12.0,
                                  margin: EdgeInsetsDirectional.fromSTEB(
                                    12.0,
                                    0.0,
                                    12.0,
                                    0.0,
                                  ),
                                  hidesUnderline: true,
                                  isOverButton: false,
                                  isSearchable: false,
                                  isMultiSelect: false,
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                    10.0,
                                    0.0,
                                    10.0,
                                    0.0,
                                  ),
                                  child: StreamBuilder<List<FilesRecord>>(
                                    stream: queryFilesRecord(
                                      queryBuilder: (filesRecord) => filesRecord
                                          .where(
                                            'routineRef',
                                            isEqualTo: widget!.routineRef,
                                          )
                                          .where(
                                            'subFolder',
                                            isEqualTo: _model.dropDownValue,
                                          ),
                                    ),
                                    builder: (context, snapshot) {
                                      // Customize what your widget looks like when it's loading.
                                      if (!snapshot.hasData) {
                                        return Center(
                                          child: LinearProgressIndicator(
                                            color: FlutterFlowTheme.of(
                                              context,
                                            ).primary,
                                          ),
                                        );
                                      }
                                      List<FilesRecord>
                                      listViewFilesRecordList = snapshot.data!;

                                      return ListView.separated(
                                        padding: EdgeInsets.zero,
                                        primary: false,
                                        shrinkWrap: true,
                                        scrollDirection: Axis.vertical,
                                        itemCount:
                                            listViewFilesRecordList.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(height: 5.0),
                                        itemBuilder: (context, listViewIndex) {
                                          final listViewFilesRecord =
                                              listViewFilesRecordList[listViewIndex];
                                          return Column(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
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
                                                  onTap: () async {
                                                    if (listViewFilesRecord
                                                        .hasVideoUrl()) {
                                                      context.pushNamed(
                                                        VideoPlayerPageWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'routineRef': serializeParam(
                                                            listViewFilesRecord
                                                                .routineRef,
                                                            ParamType
                                                                .DocumentReference,
                                                          ),
                                                          'videoURL':
                                                              serializeParam(
                                                                listViewFilesRecord
                                                                    .videoUrl,
                                                                ParamType
                                                                    .String,
                                                              ),
                                                          'videoName':
                                                              serializeParam(
                                                                listViewFilesRecord
                                                                    .fileName,
                                                                ParamType
                                                                    .String,
                                                              ),
                                                          'fileRef': serializeParam(
                                                            listViewFilesRecord
                                                                .reference,
                                                            ParamType
                                                                .DocumentReference,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    } else {
                                                      context.pushNamed(
                                                        AudioPlayerPageWidget
                                                            .routeName,
                                                        queryParameters: {
                                                          'routineRef': serializeParam(
                                                            listViewFilesRecord
                                                                .routineRef,
                                                            ParamType
                                                                .DocumentReference,
                                                          ),
                                                          'audioURL':
                                                              serializeParam(
                                                                listViewFilesRecord
                                                                    .audioUrl,
                                                                ParamType
                                                                    .String,
                                                              ),
                                                          'audioName':
                                                              serializeParam(
                                                                listViewFilesRecord
                                                                    .fileName,
                                                                ParamType
                                                                    .String,
                                                              ),
                                                          'fileRef': serializeParam(
                                                            listViewFilesRecord
                                                                .reference,
                                                            ParamType
                                                                .DocumentReference,
                                                          ),
                                                        }.withoutNulls,
                                                      );
                                                    }
                                                  },
                                                  onLongPress: () async {
                                                    if (valueOrDefault(
                                                          currentUserDocument
                                                              ?.userRole,
                                                          '',
                                                        ) !=
                                                        'parent') {
                                                      if (listViewFilesRecord
                                                          .hasVideoUrl()) {
                                                        await showDialog(
                                                          context: context,
                                                          builder: (dialogContext) {
                                                            return Dialog(
                                                              elevation: 0,
                                                              insetPadding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                    0.0,
                                                                    0.0,
                                                                  ).resolve(
                                                                    Directionality.of(
                                                                      context,
                                                                    ),
                                                                  ),
                                                              child: GestureDetector(
                                                                onTap: () {
                                                                  FocusScope.of(
                                                                    dialogContext,
                                                                  ).unfocus();
                                                                  FocusManager
                                                                      .instance
                                                                      .primaryFocus
                                                                      ?.unfocus();
                                                                },
                                                                child: EditVidNameWidget(
                                                                  fileName:
                                                                      listViewFilesRecord
                                                                          .fileName,
                                                                  filePath:
                                                                      listViewFilesRecord
                                                                          .filePath,
                                                                  videoUrl:
                                                                      listViewFilesRecord
                                                                          .videoUrl,
                                                                  filesRef:
                                                                      listViewFilesRecord
                                                                          .reference,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        );
                                                      } else {
                                                        await showDialog(
                                                          context: context,
                                                          builder: (dialogContext) {
                                                            return Dialog(
                                                              elevation: 0,
                                                              insetPadding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                    0.0,
                                                                    0.0,
                                                                  ).resolve(
                                                                    Directionality.of(
                                                                      context,
                                                                    ),
                                                                  ),
                                                              child: GestureDetector(
                                                                onTap: () {
                                                                  FocusScope.of(
                                                                    dialogContext,
                                                                  ).unfocus();
                                                                  FocusManager
                                                                      .instance
                                                                      .primaryFocus
                                                                      ?.unfocus();
                                                                },
                                                                child: EditAudioNameWidget(
                                                                  fileName:
                                                                      listViewFilesRecord
                                                                          .fileName,
                                                                  filePath:
                                                                      listViewFilesRecord
                                                                          .filePath,
                                                                  audioUrl:
                                                                      listViewFilesRecord
                                                                          .audioUrl,
                                                                  filesRef:
                                                                      listViewFilesRecord
                                                                          .reference,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        );
                                                      }
                                                    }
                                                  },
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12.0,
                                                        ),
                                                    child: Container(
                                                      width: 500.0,
                                                      height: 90.0,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            FlutterFlowTheme.of(
                                                              context,
                                                            ).secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12.0,
                                                            ),
                                                        shape:
                                                            BoxShape.rectangle,
                                                        border: Border.all(
                                                          color: valueOrDefault<Color>(
                                                            () {
                                                              if (listViewFilesRecord
                                                                      .fileType ==
                                                                  'mark') {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).mark;
                                                              } else if (listViewFilesRecord
                                                                      .fileType ==
                                                                  'walkthrough') {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).walkthrough;
                                                              } else {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).fullOut;
                                                              }
                                                            }(),
                                                            FlutterFlowTheme.of(
                                                              context,
                                                            ).tertiary,
                                                          ),
                                                          width: 4.0,
                                                        ),
                                                      ),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              FutureBuilder<
                                                                int
                                                              >(
                                                                future: queryFilesRecordCount(
                                                                  queryBuilder:
                                                                      (
                                                                        filesRecord,
                                                                      ) => filesRecord.where(
                                                                        'routineRef',
                                                                        isEqualTo:
                                                                            widget!.routineRef,
                                                                      ),
                                                                ),
                                                                builder:
                                                                    (
                                                                      context,
                                                                      snapshot,
                                                                    ) {
                                                                      // Customize what your widget looks like when it's loading.
                                                                      if (!snapshot
                                                                          .hasData) {
                                                                        return Center(
                                                                          child: LinearProgressIndicator(
                                                                            color: FlutterFlowTheme.of(
                                                                              context,
                                                                            ).primary,
                                                                          ),
                                                                        );
                                                                      }
                                                                      int
                                                                      rowCount =
                                                                          snapshot
                                                                              .data!;

                                                                      return Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.min,
                                                                            children: [
                                                                              if (listViewFilesRecord.isRecording)
                                                                                Icon(
                                                                                  Icons.mic_rounded,
                                                                                  color: Color(
                                                                                    0xFFB84CD2,
                                                                                  ),
                                                                                  size: 50.0,
                                                                                ),
                                                                              if ((listViewFilesRecord.isRecording !=
                                                                                      true) &&
                                                                                  (listViewFilesRecord.audioUrl !=
                                                                                          null &&
                                                                                      listViewFilesRecord.audioUrl !=
                                                                                          ''))
                                                                                Icon(
                                                                                  Icons.graphic_eq_rounded,
                                                                                  color: Color(
                                                                                    0xFF693476,
                                                                                  ),
                                                                                  size: 50.0,
                                                                                ),
                                                                              if (listViewFilesRecord.videoUrl !=
                                                                                      null &&
                                                                                  listViewFilesRecord.videoUrl !=
                                                                                      '')
                                                                                Icon(
                                                                                  Icons.videocam,
                                                                                  color: Color(
                                                                                    0xFF650B7E,
                                                                                  ),
                                                                                  size: 50.0,
                                                                                ),
                                                                              if (listViewFilesRecord.vidClassify ==
                                                                                  'full out')
                                                                                Icon(
                                                                                  Icons.bolt_rounded,
                                                                                  color: FlutterFlowTheme.of(
                                                                                    context,
                                                                                  ).fullOut,
                                                                                  size: 40.0,
                                                                                ),
                                                                              if (listViewFilesRecord.vidClassify ==
                                                                                  'walkthrough')
                                                                                Icon(
                                                                                  Icons.spoke_outlined,
                                                                                  color: FlutterFlowTheme.of(
                                                                                    context,
                                                                                  ).walkthrough,
                                                                                  size: 40.0,
                                                                                ),
                                                                              if (listViewFilesRecord.vidClassify ==
                                                                                  'mark')
                                                                                Icon(
                                                                                  Icons.draw_rounded,
                                                                                  color: FlutterFlowTheme.of(
                                                                                    context,
                                                                                  ).mark,
                                                                                  size: 40.0,
                                                                                ),
                                                                            ],
                                                                          ),
                                                                        ],
                                                                      );
                                                                    },
                                                              ),
                                                              Text(
                                                                listViewFilesRecord
                                                                    .fileName,
                                                                style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                  fontFamily:
                                                                      'Garet',
                                                                  color: FlutterFlowTheme.of(
                                                                    context,
                                                                  ).primaryText,
                                                                  fontSize:
                                                                      18.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Text(
                                                                dateTimeFormat(
                                                                  "yMd",
                                                                  listViewFilesRecord
                                                                      .createdAt!,
                                                                ),
                                                                style:
                                                                    FlutterFlowTheme.of(
                                                                      context,
                                                                    ).bodyMedium.override(
                                                                      fontFamily:
                                                                          'Garet',
                                                                      fontSize:
                                                                          12.0,
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .normal,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
