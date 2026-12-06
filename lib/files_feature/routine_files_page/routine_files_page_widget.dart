import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/files/routine_file_access.dart';
import '/files_feature/edit_audio_name/edit_audio_name_widget.dart';
import '/files_feature/edit_music_audio/edit_music_audio_widget.dart';
import '/files_feature/edit_vid_name/edit_vid_name_widget.dart';
import '/files_feature/upload_picker/upload_picker_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_audio_player.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/components/global_list_controls/global_list_controls.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'routine_files_page_model.dart';
export 'routine_files_page_model.dart';

class RoutineFilesPageWidget extends StatefulWidget {
  const RoutineFilesPageWidget({
    super.key,
    required this.routineRef,
    this.filesRef,
    this.musicAudio,
    this.musicName,
    this.files,
  });

  final DocumentReference? routineRef;
  final DocumentReference? filesRef;
  final String? musicAudio;
  final String? musicName;
  final FilesRecord? files;

  static String routeName = 'RoutineFilesPage';
  static String routePath = '/routineFilesPage';

  @override
  State<RoutineFilesPageWidget> createState() => _RoutineFilesPageWidgetState();
}

class _RoutineFilesPageWidgetState extends State<RoutineFilesPageWidget>
    with TickerProviderStateMixin {
  late RoutineFilesPageModel _model;
  final _listSearchController = TextEditingController();
  GlobalListSort _listSort = GlobalListSort.latest;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RoutineFilesPageModel());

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      safeSetState(() {});
      unawaited(_openRequestedFile());
    });
  }

  Future<void> _openRequestedFile() async {
    final fileRef = widget.filesRef;
    final routineRef = widget.routineRef;
    if (fileRef == null || routineRef == null) return;

    try {
      final routineSnapshot = await routineRef.get();
      if (!mounted) return;
      if (!routineSnapshot.exists) {
        _showUnavailableFileMessage();
        return;
      }

      final fileSnapshot = await fileRef.get();
      if (!mounted) return;
      if (!fileSnapshot.exists) {
        _showUnavailableFileMessage();
        return;
      }
      final file = FilesRecord.fromSnapshot(fileSnapshot);
      if (file.routineRef?.path != routineRef.path) {
        _showUnavailableFileMessage();
        return;
      }

      if (file.hasVideoUrl()) {
        context.pushNamed(
          VideoPlayerPageWidget.routeName,
          queryParameters: {
            'routineRef': serializeParam(
              routineRef,
              ParamType.DocumentReference,
            ),
            'videoURL': serializeParam(file.videoUrl, ParamType.String),
            'videoName': serializeParam(file.fileName, ParamType.String),
            'fileRef': serializeParam(
              file.reference,
              ParamType.DocumentReference,
            ),
            'isClass': serializeParam(
              RoutinesRecord.fromSnapshot(routineSnapshot).isClass,
              ParamType.bool,
            ),
          }.withoutNulls,
        );
      } else if (file.hasAudioUrl()) {
        context.pushNamed(
          AudioPlayerPageWidget.routeName,
          queryParameters: {
            'routineRef': serializeParam(
              routineRef,
              ParamType.DocumentReference,
            ),
            'audioURL': serializeParam(file.audioUrl, ParamType.String),
            'audioName': serializeParam(file.fileName, ParamType.String),
            'fileRef': serializeParam(
              file.reference,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
        );
      } else {
        _showUnavailableFileMessage();
      }
    } on FirebaseException catch (error, stackTrace) {
      if (!mounted) return;
      if (error.code == 'permission-denied' || error.code == 'not-found') {
        _showUnavailableFileMessage();
        return;
      }
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'routine file notification navigation',
        ),
      );
      _showUnavailableFileMessage();
    }
  }

  void _showUnavailableFileMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This file is no longer available.')),
    );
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
                    context.pushNamed(FileStoragePageWidget.routeName);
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
          child: StreamBuilder<RoutinesRecord>(
            stream: RoutinesRecord.getDocument(widget!.routineRef!),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('These files are not available.'),
                );
              }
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
                      FlutterFlowTheme.of(context).fileGradientStop,
                    ],
                    stops: [0.0, 0.75],
                    begin: AlignmentDirectional(-0.34, 1.0),
                    end: AlignmentDirectional(0.34, -1.0),
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    30.0,
                    10.0,
                    30.0,
                    10.0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          RichText(
                            textScaler: MediaQuery.of(context).textScaler,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: containerRoutinesRecord.routineName,
                                  style: FlutterFlowTheme.of(context).bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(
                                          context,
                                        ).video,
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                        fontStyle: FontStyle.italic,
                                      ),
                                ),
                                TextSpan(
                                  text: ' Files',
                                  style: TextStyle(
                                    color: FlutterFlowTheme.of(context).video,
                                  ),
                                ),
                              ],
                              style: FlutterFlowTheme.of(context).bodyMedium
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(context).video,
                                    fontSize: 24.0,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            textAlign: TextAlign.center,
                          ).animateOnPageLoad(
                            animationsMap['richTextOnPageLoadAnimation']!,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Builder(
                                  builder: (context) => FlutterFlowIconButton(
                                    borderRadius: 12.0,
                                    borderWidth: 40.0,
                                    buttonSize: 40.0,
                                    fillColor: FlutterFlowTheme.of(
                                      context,
                                    ).secondary,
                                    icon: Icon(
                                      Icons.upload,
                                      color: FlutterFlowTheme.of(
                                        context,
                                      ).primaryBackground,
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
                                            alignment:
                                                AlignmentDirectional(
                                                  0.0,
                                                  0.0,
                                                ).resolve(
                                                  Directionality.of(context),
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
                              ],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          if ((containerRoutinesRecord.musicName != null &&
                                  containerRoutinesRecord.musicName != '') &&
                              (containerRoutinesRecord.musicPath != null &&
                                  containerRoutinesRecord.musicPath != '') &&
                              (containerRoutinesRecord.isClass != true))
                            Builder(
                              builder: (context) => InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onLongPress: () async {
                                  if ((valueOrDefault(
                                            currentUserDocument?.userRole,
                                            '',
                                          ) !=
                                          'parent') ||
                                      valueOrDefault<bool>(
                                        currentUserDocument?.isIndependent,
                                        false,
                                      )) {
                                    var confirmDialogResponse =
                                        await showDialog<bool>(
                                          context: context,
                                          builder: (alertDialogContext) {
                                            return AlertDialog(
                                              content: Text(
                                                'Do you want to change the routine audio name?',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        alertDialogContext,
                                                        false,
                                                      ),
                                                  child: Text('No'),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        alertDialogContext,
                                                        true,
                                                      ),
                                                  child: Text('Yes'),
                                                ),
                                              ],
                                            );
                                          },
                                        ) ??
                                        false;
                                    if (confirmDialogResponse) {
                                      await showDialog(
                                        context: context,
                                        builder: (dialogContext) {
                                          return Dialog(
                                            elevation: 0,
                                            insetPadding: EdgeInsets.zero,
                                            backgroundColor: Colors.transparent,
                                            alignment:
                                                AlignmentDirectional(
                                                  0.0,
                                                  0.0,
                                                ).resolve(
                                                  Directionality.of(context),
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
                                              child: EditMusicAudioWidget(
                                                musicName:
                                                    containerRoutinesRecord
                                                        .musicName,
                                                musicPath:
                                                    containerRoutinesRecord
                                                        .musicPath,
                                                routineRef:
                                                    containerRoutinesRecord
                                                        .reference,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'This action has been canceled!',
                                            style: TextStyle(
                                              color: FlutterFlowTheme.of(
                                                context,
                                              ).secondaryBackground,
                                            ),
                                          ),
                                          duration: Duration(
                                            milliseconds: 4000,
                                          ),
                                          backgroundColor: FlutterFlowTheme.of(
                                            context,
                                          ).secondary,
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.0),
                                    border: Border.all(
                                      color: FlutterFlowTheme.of(context).audio,
                                      width: 3.0,
                                    ),
                                  ),
                                  child: FlutterFlowAudioPlayer(
                                    audio: Audio.network(
                                      containerRoutinesRecord.musicPath,
                                      metas: Metas(
                                        title:
                                            containerRoutinesRecord.musicName,
                                      ),
                                    ),
                                    titleTextStyle: FlutterFlowTheme.of(context)
                                        .titleLarge
                                        .override(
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
                                    playInBackground: PlayInBackground.enabled,
                                    enablePlaybackEnhancements: true,
                                  ),
                                ),
                              ),
                            ),
                          if ((containerRoutinesRecord.musicName == null ||
                                  containerRoutinesRecord.musicName == '') &&
                              (containerRoutinesRecord.musicPath == null ||
                                  containerRoutinesRecord.musicPath == '') &&
                              (containerRoutinesRecord.isClass != true))
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Align(
                                      alignment: AlignmentDirectional(1.0, 1.0),
                                      child:
                                          AutoSizeText(
                                            'No routine music set',
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            minFontSize: 12.0,
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Garet',
                                                  color: FlutterFlowTheme.of(
                                                    context,
                                                  ).primaryText,
                                                  fontSize: 20.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ).animateOnPageLoad(
                                            animationsMap['textOnPageLoadAnimation']!,
                                          ),
                                    ),
                                    Text(
                                      'Upload an audio file below, then tap\n \'Set as Routine Music',
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily: 'Garet',
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                                Lottie.asset(
                                  'assets/jsons/player_music.json',
                                  width: 100.0,
                                  height: 100.0,
                                  fit: BoxFit.contain,
                                  animate: true,
                                ),
                              ],
                            ),
                        ],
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
                        onChanged: (val) =>
                            safeSetState(() => _model.dropDownValue = val),
                        width: 500.0,
                        height: 40.0,
                        textStyle: FlutterFlowTheme.of(context).bodyMedium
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
                        fillColor: FlutterFlowTheme.of(context).tertiary,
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
                      StreamBuilder<List<FilesRecord>>(
                        stream: queryRoutineFiles(
                          containerRoutinesRecord.reference,
                          currentUserReference!,
                          subFolder: _model.dropDownValue,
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
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                scrollDirection: Axis.vertical,
                                itemCount: listViewFilesRecordList.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 5.0),
                                itemBuilder: (context, listViewIndex) {
                                  final listViewFilesRecord =
                                      listViewFilesRecordList[listViewIndex];
                                  return Column(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Builder(
                                        builder: (context) => InkWell(
                                          splashColor: Colors.transparent,
                                          focusColor: Colors.transparent,
                                          hoverColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          onTap: () async {
                                            if (listViewFilesRecord
                                                .hasVideoUrl()) {
                                              context.pushNamed(
                                                VideoPlayerPageWidget.routeName,
                                                queryParameters: {
                                                  'routineRef': serializeParam(
                                                    listViewFilesRecord
                                                        .routineRef,
                                                    ParamType.DocumentReference,
                                                  ),
                                                  'videoURL': serializeParam(
                                                    listViewFilesRecord
                                                        .videoUrl,
                                                    ParamType.String,
                                                  ),
                                                  'videoName': serializeParam(
                                                    listViewFilesRecord
                                                        .fileName,
                                                    ParamType.String,
                                                  ),
                                                  'fileRef': serializeParam(
                                                    listViewFilesRecord
                                                        .reference,
                                                    ParamType.DocumentReference,
                                                  ),
                                                }.withoutNulls,
                                              );
                                            } else {
                                              context.pushNamed(
                                                AudioPlayerPageWidget.routeName,
                                                queryParameters: {
                                                  'routineRef': serializeParam(
                                                    listViewFilesRecord
                                                        .routineRef,
                                                    ParamType.DocumentReference,
                                                  ),
                                                  'audioURL': serializeParam(
                                                    listViewFilesRecord
                                                        .audioUrl,
                                                    ParamType.String,
                                                  ),
                                                  'audioName': serializeParam(
                                                    listViewFilesRecord
                                                        .fileName,
                                                    ParamType.String,
                                                  ),
                                                  'fileRef': serializeParam(
                                                    listViewFilesRecord
                                                        .reference,
                                                    ParamType.DocumentReference,
                                                  ),
                                                }.withoutNulls,
                                              );
                                            }
                                          },
                                          onLongPress: () async {
                                            if (valueOrDefault(
                                                  currentUserDocument?.userRole,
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
                                                          EdgeInsets.zero,
                                                      backgroundColor:
                                                          Colors.transparent,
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
                                                          isClass:
                                                              containerRoutinesRecord
                                                                  .isClass,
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
                                                          EdgeInsets.zero,
                                                      backgroundColor:
                                                          Colors.transparent,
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
                                            borderRadius: BorderRadius.circular(
                                              12.0,
                                            ),
                                            child: Container(
                                              height: 90.0,
                                              decoration: BoxDecoration(
                                                color: FlutterFlowTheme.of(
                                                  context,
                                                ).secondaryBackground,
                                                borderRadius:
                                                    BorderRadius.circular(12.0),
                                                shape: BoxShape.rectangle,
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
                                                      } else if (listViewFilesRecord
                                                              .fileType ==
                                                          'full out') {
                                                        return Color(
                                                          0x00000000,
                                                        );
                                                      } else {
                                                        return FlutterFlowTheme.of(
                                                          context,
                                                        ).tertiary;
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
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SingleChildScrollView(
                                                    scrollDirection:
                                                        Axis.horizontal,
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Row(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                if (listViewFilesRecord
                                                                    .isRecording)
                                                                  Icon(
                                                                    Icons
                                                                        .mic_rounded,
                                                                    color: Color(
                                                                      0xFFB84CD2,
                                                                    ),
                                                                    size: 50.0,
                                                                  ),
                                                                if ((listViewFilesRecord
                                                                            .isRecording !=
                                                                        true) &&
                                                                    (listViewFilesRecord.audioUrl !=
                                                                            null &&
                                                                        listViewFilesRecord.audioUrl !=
                                                                            ''))
                                                                  Icon(
                                                                    Icons
                                                                        .graphic_eq_rounded,
                                                                    color: Color(
                                                                      0xFF693476,
                                                                    ),
                                                                    size: 50.0,
                                                                  ),
                                                                if (listViewFilesRecord
                                                                            .videoUrl !=
                                                                        null &&
                                                                    listViewFilesRecord
                                                                            .videoUrl !=
                                                                        '')
                                                                  Icon(
                                                                    Icons
                                                                        .videocam,
                                                                    color: Color(
                                                                      0xFF650B7E,
                                                                    ),
                                                                    size: 50.0,
                                                                  ),
                                                                if (listViewFilesRecord
                                                                        .vidClassify ==
                                                                    'full out')
                                                                  Icon(
                                                                    Icons
                                                                        .bolt_rounded,
                                                                    color: FlutterFlowTheme.of(
                                                                      context,
                                                                    ).fullOut,
                                                                    size: 40.0,
                                                                  ),
                                                                if (listViewFilesRecord
                                                                        .vidClassify ==
                                                                    'walkthrough')
                                                                  Icon(
                                                                    Icons
                                                                        .spoke_outlined,
                                                                    color: FlutterFlowTheme.of(
                                                                      context,
                                                                    ).walkthrough,
                                                                    size: 40.0,
                                                                  ),
                                                                if (listViewFilesRecord
                                                                        .vidClassify ==
                                                                    'mark')
                                                                  Icon(
                                                                    Icons
                                                                        .draw_rounded,
                                                                    color:
                                                                        FlutterFlowTheme.of(
                                                                          context,
                                                                        ).mark,
                                                                    size: 40.0,
                                                                  ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                        AutoSizeText(
                                                          listViewFilesRecord
                                                              .fileName,
                                                          maxLines: 1,
                                                          minFontSize: 12.0,
                                                          style:
                                                              FlutterFlowTheme.of(
                                                                context,
                                                              ).bodyMedium.override(
                                                                fontFamily:
                                                                    'Garet',
                                                                color:
                                                                    FlutterFlowTheme.of(
                                                                      context,
                                                                    ).primaryText,
                                                                fontSize: 18.0,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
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
                                                              fontSize: 12.0,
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
                              ),
                            ].divide(SizedBox(height: 3.0)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
