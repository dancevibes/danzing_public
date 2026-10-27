import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/global_list_controls/global_list_controls.dart';
import '/files_feature/edit_vid_name/edit_vid_name_widget.dart';
import '/files_feature/upload_picker/upload_picker_widget.dart';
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
import 'class_files_page_model.dart';
export 'class_files_page_model.dart';

class ClassFilesPageWidget extends StatefulWidget {
  const ClassFilesPageWidget({
    super.key,
    required this.routineRef,
    this.filesRef,
    this.files,
  });

  final DocumentReference? routineRef;
  final DocumentReference? filesRef;
  final FilesRecord? files;

  static String routeName = 'ClassFilesPage';
  static String routePath = '/ClassFilesPag';

  @override
  State<ClassFilesPageWidget> createState() => _ClassFilesPageWidgetState();
}

class _ClassFilesPageWidgetState extends State<ClassFilesPageWidget>
    with TickerProviderStateMixin {
  late ClassFilesPageModel _model;
  final _listSearchController = TextEditingController();
  GlobalListSort _listSort = GlobalListSort.latest;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ClassFilesPageModel());

    animationsMap.addAll({
      'richTextOnPageLoadAnimation': AnimationInfo(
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
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              StreamBuilder<RoutinesRecord>(
                stream: RoutinesRecord.getDocument(widget!.routineRef!),
                builder: (context, snapshot) {
                  // Customize what your widget looks like when it's loading.
                  if (!snapshot.hasData) {
                    return Center(
                      child: LinearProgressIndicator(
                        color: FlutterFlowTheme.of(context).primary,
                      ),
                    );
                  }

                  final containerRoutinesRecord = snapshot.data!;

                  return Container(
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
                      padding: EdgeInsetsDirectional.fromSTEB(
                          30.0, 10.0, 30.0, 10.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          RichText(
                            textScaler: MediaQuery.of(context).textScaler,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: containerRoutinesRecord.routineName,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                        fontStyle: FontStyle.italic,
                                      ),
                                ),
                                TextSpan(
                                  text: '  Files',
                                  style: TextStyle(
                                    color: FlutterFlowTheme.of(context).primary,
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
                            textAlign: TextAlign.center,
                          ).animateOnPageLoad(
                              animationsMap['richTextOnPageLoadAnimation']!),
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      blurRadius: 8.0,
                                      color: Color(0xFF0B005A),
                                      offset: Offset(
                                        0.0,
                                        4.0,
                                      ),
                                      spreadRadius: 0.0,
                                    )
                                  ],
                                ),
                                child: Builder(
                                  builder: (context) => FlutterFlowIconButton(
                                    borderRadius: 12.0,
                                    borderWidth: 40.0,
                                    buttonSize: 40.0,
                                    fillColor:
                                        FlutterFlowTheme.of(context).primary,
                                    icon: Icon(
                                      Icons.upload,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      size: 27.0,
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
                                                FocusManager
                                                    .instance.primaryFocus
                                                    ?.unfocus();
                                              },
                                              child: UploadPickerWidget(
                                                routineRef:
                                                    containerRoutinesRecord
                                                        .reference,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          StreamBuilder<List<FilesRecord>>(
                            stream: queryFilesRecord(
                              queryBuilder: (filesRecord) => filesRecord
                                  .where(
                                    'routineRef',
                                    isEqualTo: widget!.routineRef,
                                  )
                                  .where(
                                    'fileType',
                                    isEqualTo: 'video',
                                  ),
                            ),
                            builder: (context, snapshot) {
                              // Customize what your widget looks like when it's loading.
                              if (!snapshot.hasData) {
                                return Center(
                                  child: LinearProgressIndicator(
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                );
                              }
                              List<FilesRecord> listViewFilesRecordList =
                                  filterAndSortList(
                                    items: snapshot.data!,
                                    query: _listSearchController.text,
                                    searchableText: (file) =>
                                        '${file.fileName} ${file.musicName}',
                                    date: (file) => file.createdAt,
                                    sort: _listSort,
                                  );

                              return Column(
                                children: [
                                  GlobalListControls(
                                    controller: _listSearchController,
                                    sort: _listSort,
                                    hintText: 'Search files...',
                                    onQueryChanged: (_) => safeSetState(() {}),
                                    onSortChanged: (value) =>
                                        safeSetState(() => _listSort = value),
                                  ),
                                  ListView.separated(
                                padding: EdgeInsets.fromLTRB(
                                  0,
                                  5.0,
                                  0,
                                  0,
                                ),
                                shrinkWrap: true,
                                scrollDirection: Axis.vertical,
                                itemCount: listViewFilesRecordList.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 10.0),
                                itemBuilder: (context, listViewIndex) {
                                  final listViewFilesRecord =
                                      listViewFilesRecordList[listViewIndex];
                                  return Builder(
                                    builder: (context) => InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        if (listViewFilesRecord.hasVideoUrl()) {
                                          context.pushNamed(
                                            VideoPlayerPageWidget.routeName,
                                            queryParameters: {
                                              'routineRef': serializeParam(
                                                widget!.routineRef,
                                                ParamType.DocumentReference,
                                              ),
                                              'videoURL': serializeParam(
                                                listViewFilesRecord.videoUrl,
                                                ParamType.String,
                                              ),
                                              'videoName': serializeParam(
                                                listViewFilesRecord.fileName,
                                                ParamType.String,
                                              ),
                                              'fileRef': serializeParam(
                                                listViewFilesRecord.reference,
                                                ParamType.DocumentReference,
                                              ),
                                            }.withoutNulls,
                                          );
                                        }
                                      },
                                      onLongPress: () async {
                                        if (valueOrDefault(
                                                currentUserDocument?.userRole,
                                                '') !=
                                            'parent') {
                                          if (listViewFilesRecord
                                              .hasVideoUrl()) {
                                            await showDialog(
                                              context: context,
                                              builder: (dialogContext) {
                                                return Dialog(
                                                  elevation: 0,
                                                  insetPadding: EdgeInsets.zero,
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
                                                      FocusManager
                                                          .instance.primaryFocus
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
                                                      isClass:
                                                          containerRoutinesRecord
                                                              .isClass,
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
                                            BorderRadius.circular(12.0),
                                        child: Container(
                                          width: 500.0,
                                          height: 90.0,
                                          decoration: BoxDecoration(
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryBackground,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            shape: BoxShape.rectangle,
                                            border: Border.all(
                                              color:
                                                  FlutterFlowTheme.of(context)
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
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Icon(
                                                    Icons.videocam,
                                                    color: Color(0xFF650B7E),
                                                    size: 50.0,
                                                  ),
                                                  Text(
                                                    listViewFilesRecord
                                                        .fileName,
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .primaryText,
                                                          fontSize: 18.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ].addToEnd(
                                                    SizedBox(width: 5.0)),
                                              ),
                                              Text(
                                                dateTimeFormat(
                                                    "yMd",
                                                    listViewFilesRecord
                                                        .createdAt!),
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          fontSize: 12.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.normal,
                                                        ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                            },
                          ),
                        ].divide(SizedBox(height: 3.0)),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
