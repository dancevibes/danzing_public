import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/files/routine_file_access.dart';
import '/backend/firebase_storage/storage.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_choice_chips.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/upload_data.dart';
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
import 'upload_audio_model.dart';
export 'upload_audio_model.dart';

class UploadAudioWidget extends StatefulWidget {
  const UploadAudioWidget({super.key, this.routineRef, this.uploadSource});

  final DocumentReference? routineRef;
  final String? uploadSource;

  static String routeName = 'uploadAudio';
  static String routePath = '/uploadAudio';

  @override
  State<UploadAudioWidget> createState() => _UploadAudioWidgetState();
}

class _UploadAudioWidgetState extends State<UploadAudioWidget>
    with TickerProviderStateMixin {
  late UploadAudioModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UploadAudioModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (widget!.uploadSource == 'audio') {
        final selectedFiles = await selectFiles(
          allowedExtensions: ['mp3'],
          multiFile: false,
        );
        if (selectedFiles != null) {
          safeSetState(() => _model.isDataUploading_audioUpload = true);
          var selectedUploadedFiles = <FFUploadedFile>[];

          var downloadUrls = <String>[];
          try {
            selectedUploadedFiles = selectedFiles
                .map(
                  (m) => FFUploadedFile(
                    name: m.storagePath.split('/').last,
                    bytes: m.bytes,
                    originalFilename: m.originalFilename,
                  ),
                )
                .toList();

            downloadUrls = (await Future.wait(
              selectedFiles.map(
                (f) async => await uploadData(f.storagePath, f.bytes),
              ),
            )).where((u) => u != null).map((u) => u!).toList();
          } finally {
            _model.isDataUploading_audioUpload = false;
          }
          if (selectedUploadedFiles.length == selectedFiles.length &&
              downloadUrls.length == selectedFiles.length) {
            safeSetState(() {
              _model.uploadedLocalFile_audioUpload =
                  selectedUploadedFiles.first;
              _model.uploadedFileUrl_audioUpload = downloadUrls.first;
            });
          } else {
            safeSetState(() {});
            return;
          }
        }

        _model.tempAudioURL = _model.uploadedFileUrl_audioUpload;
        safeSetState(() {});
      }
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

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
                    context.pushNamed(
                      AudioPlayerPageWidget.routeName,
                      queryParameters: {
                        'routineRef': serializeParam(
                          widget!.routineRef,
                          ParamType.DocumentReference,
                        ),
                        'audioURL': serializeParam(
                          _model.filesRef5?.audioUrl,
                          ParamType.String,
                        ),
                        'audioName': serializeParam(
                          _model.filesRef5?.fileName,
                          ParamType.String,
                        ),
                        'fileRef': serializeParam(
                          _model.filesRef5?.reference,
                          ParamType.DocumentReference,
                        ),
                      }.withoutNulls,
                    );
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
                  FlutterFlowTheme.of(context).fileGradientStop,
                ],
                stops: [0.0, 0.75],
                begin: AlignmentDirectional(-0.64, 1.0),
                end: AlignmentDirectional(0.64, -1.0),
              ),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(30.0, 10.0, 30.0, 10.0),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      RichText(
                        textScaler: MediaQuery.of(context).textScaler,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Upload ',
                              style: FlutterFlowTheme.of(context).bodyMedium
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(context).audio,
                                    fontSize: 24.0,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            TextSpan(
                              text: 'Audio',
                              style: TextStyle(fontStyle: FontStyle.normal),
                            ),
                          ],
                          style: FlutterFlowTheme.of(context).bodyMedium
                              .override(
                                fontFamily: 'Garet',
                                color: FlutterFlowTheme.of(context).audio,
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
                  Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Align(
                        alignment: AlignmentDirectional(0.0, 0.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.done_rounded,
                                  color: FlutterFlowTheme.of(context).success,
                                  size: 30.0,
                                ),
                                RichText(
                                  textScaler: MediaQuery.of(context).textScaler,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'File',
                                        style: TextStyle(),
                                      ),
                                      TextSpan(
                                        text: ' uploaded!',
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              fontFamily: 'Garet',
                                              letterSpacing: 0.0,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ],
                                    style: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .override(
                                          fontFamily: 'Garet',
                                          fontSize: 16.0,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 500.0,
                              child: TextFormField(
                                controller: _model.textController,
                                focusNode: _model.textFieldFocusNode,
                                autofocus: true,
                                obscureText: false,
                                decoration: InputDecoration(
                                  isDense: true,
                                  alignLabelWithHint: false,
                                  hintText: 'File Name',
                                  hintStyle: FlutterFlowTheme.of(context)
                                      .labelMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                      ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: FlutterFlowTheme.of(
                                        context,
                                      ).secondary,
                                      width: 3.0,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: FlutterFlowTheme.of(
                                        context,
                                      ).primary,
                                      width: 3.0,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: FlutterFlowTheme.of(context).error,
                                      width: 3.0,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: FlutterFlowTheme.of(context).error,
                                      width: 3.0,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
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
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Align(
                                  alignment: AlignmentDirectional(0.0, 0.0),
                                  child: Text(
                                    'Select a subfolder:',
                                    textAlign: TextAlign.center,
                                    style: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .override(
                                          fontFamily: 'Garet',
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).secondary,
                                          fontSize: 20.0,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                Align(
                                  alignment: AlignmentDirectional(0.0, 0.0),
                                  child: FlutterFlowChoiceChips(
                                    options: [
                                      ChipData('choreography'),
                                      ChipData('rehearsal'),
                                      ChipData('performance'),
                                    ],
                                    onChanged: (val) async {
                                      safeSetState(
                                        () => _model.choiceChipsValue =
                                            val?.firstOrNull,
                                      );
                                      _model.selectedSubFolder =
                                          _model.choiceChipsValue;
                                      safeSetState(() {});
                                    },
                                    selectedChipStyle: ChipStyle(
                                      backgroundColor: FlutterFlowTheme.of(
                                        context,
                                      ).cTAs,
                                      textStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(
                                              context,
                                            ).primaryBackground,
                                            letterSpacing: 0.0,
                                          ),
                                      iconColor: FlutterFlowTheme.of(
                                        context,
                                      ).alternate,
                                      iconSize: 16.0,
                                      labelPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                            12.0,
                                            4.0,
                                            12.0,
                                            4.0,
                                          ),
                                      elevation: 0.0,
                                      borderColor: FlutterFlowTheme.of(
                                        context,
                                      ).secondaryBackground,
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    unselectedChipStyle: ChipStyle(
                                      backgroundColor: FlutterFlowTheme.of(
                                        context,
                                      ).secondaryBackground,
                                      textStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(
                                              context,
                                            ).secondaryText,
                                            letterSpacing: 0.0,
                                          ),
                                      iconColor: FlutterFlowTheme.of(
                                        context,
                                      ).secondaryBackground,
                                      iconSize: 16.0,
                                      labelPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                            12.0,
                                            4.0,
                                            12.0,
                                            4.0,
                                          ),
                                      elevation: 0.0,
                                      borderColor: FlutterFlowTheme.of(
                                        context,
                                      ).cTAs,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    chipSpacing: 8.0,
                                    rowSpacing: 8.0,
                                    multiselect: false,
                                    alignment: WrapAlignment.start,
                                    controller:
                                        _model.choiceChipsValueController ??=
                                            FormFieldController<List<String>>(
                                              [],
                                            ),
                                    wrapped: false,
                                  ),
                                ),
                              ].divide(SizedBox(height: 5.0)),
                            ),
                          ].divide(SizedBox(height: 12.0)),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          0.0,
                          20.0,
                          0.0,
                          0.0,
                        ),
                        child: StreamBuilder<RoutinesRecord>(
                          stream: RoutinesRecord.getDocument(
                            widget!.routineRef!,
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

                            final columnRoutinesRecord = snapshot.data!;

                            return Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 8.0,
                                        color: Color(0xFF0B005A),
                                        offset: Offset(0.0, 4.0),
                                        spreadRadius: 0.0,
                                      ),
                                    ],
                                  ),
                                  child: FFButtonWidget(
                                    onPressed: () async {
                                      var filesRecordReference = FilesRecord
                                          .collection
                                          .doc();
                                      await filesRecordReference.set(
                                        shareRoutineFileWithMembers(
                                          createFilesRecordData(
                                            fileName:
                                                _model.textController.text,
                                            subFolder: _model.selectedSubFolder,
                                            routineRef:
                                                columnRoutinesRecord.reference,
                                            uploadedBy: currentUserReference,
                                            createdAt: getCurrentTimestamp,
                                            fileType: 'audio',
                                            audioUrl: _model
                                                .uploadedFileUrl_audioUpload,
                                            displayName: columnRoutinesRecord
                                                .displayName,
                                            filePath: _model.tempAudioURL,
                                          ),
                                        ),
                                      );
                                      _model.filesRef5 =
                                          FilesRecord.getDocumentFromData(
                                            createFilesRecordData(
                                              fileName:
                                                  _model.textController.text,
                                              subFolder:
                                                  _model.selectedSubFolder,
                                              routineRef: columnRoutinesRecord
                                                  .reference,
                                              uploadedBy: currentUserReference,
                                              createdAt: getCurrentTimestamp,
                                              fileType: 'audio',
                                              audioUrl: _model
                                                  .uploadedFileUrl_audioUpload,
                                              displayName: columnRoutinesRecord
                                                  .displayName,
                                              filePath: _model.tempAudioURL,
                                            ),
                                            filesRecordReference,
                                          );
                                      await Future.wait([
                                        Future(() async {
                                          context.pushNamed(
                                            AudioPlayerPageWidget.routeName,
                                            queryParameters: {
                                              'routineRef': serializeParam(
                                                widget!.routineRef,
                                                ParamType.DocumentReference,
                                              ),
                                              'audioURL': serializeParam(
                                                _model
                                                    .uploadedFileUrl_audioUpload,
                                                ParamType.String,
                                              ),
                                              'audioName': serializeParam(
                                                _model.filesRef5?.fileName,
                                                ParamType.String,
                                              ),
                                              'fileRef': serializeParam(
                                                _model.filesRef5?.reference,
                                                ParamType.DocumentReference,
                                              ),
                                            }.withoutNulls,
                                          );
                                        }),
                                        Future(() async {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'File uploaded!',
                                                style: TextStyle(
                                                  color: FlutterFlowTheme.of(
                                                    context,
                                                  ).secondaryBackground,
                                                ),
                                              ),
                                              duration: Duration(
                                                milliseconds: 4000,
                                              ),
                                              backgroundColor:
                                                  FlutterFlowTheme.of(
                                                    context,
                                                  ).success,
                                            ),
                                          );
                                        }),
                                      ]);
                                      if (valueOrDefault<bool>(
                                        currentUserDocument?.isIndependent,
                                        false,
                                      )) {
                                        triggerPushNotification(
                                          notificationTitle:
                                              '📂📂NEW FILE UPLOAD',
                                          notificationText:
                                              'a new file has been added to ${columnRoutinesRecord.routineName} - click here to check it out',
                                          notificationSound: 'default',
                                          userRefs: [currentUserReference!],
                                          initialPageName: 'RoutineFilesPage',
                                          parameterData: {
                                            'routineRef':
                                                columnRoutinesRecord.reference,
                                            'filesRef':
                                                _model.filesRef5?.reference,
                                            'musicAudio':
                                                _model.filesRef6?.musicAudio,
                                            'musicName':
                                                _model.filesRef6?.musicName,
                                          },
                                        );
                                      } else {
                                        triggerPushNotification(
                                          notificationTitle:
                                              '📂📂NEW FILE UPLOAD',
                                          notificationText:
                                              'a new file has been added to ${columnRoutinesRecord.routineName} - click here to check it out',
                                          notificationSound: 'default',
                                          userRefs: columnRoutinesRecord
                                              .invitedUsers
                                              .toList(),
                                          initialPageName: 'RoutineFilesPage',
                                          parameterData: {
                                            'routineRef':
                                                columnRoutinesRecord.reference,
                                            'filesRef':
                                                _model.filesRef5?.reference,
                                            'musicAudio':
                                                _model.filesRef6?.musicAudio,
                                            'musicName':
                                                _model.filesRef6?.musicName,
                                          },
                                        );
                                      }

                                      safeSetState(() {});
                                    },
                                    text: 'Upload audio',
                                    options: FFButtonOptions(
                                      width: 50.0,
                                      height: 30.0,
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                        16.0,
                                        0.0,
                                        16.0,
                                        0.0,
                                      ),
                                      iconPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                            0.0,
                                            0.0,
                                            0.0,
                                            0.0,
                                          ),
                                      color: FlutterFlowTheme.of(
                                        context,
                                      ).primary,
                                      textStyle: FlutterFlowTheme.of(context)
                                          .titleSmall
                                          .override(
                                            fontFamily: 'Garet',
                                            color: Colors.white,
                                            fontSize: 14.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                          ),
                                      elevation: 0.0,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  ),
                                ),
                                if (columnRoutinesRecord.musicName == null ||
                                    columnRoutinesRecord.musicName == '')
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                      0.0,
                                      10.0,
                                      0.0,
                                      0.0,
                                    ),
                                    child: FFButtonWidget(
                                      onPressed: () async {
                                        var filesRecordReference = FilesRecord
                                            .collection
                                            .doc();
                                        await filesRecordReference.set(
                                          shareRoutineFileWithMembers(
                                            createFilesRecordData(
                                              routineRef: columnRoutinesRecord
                                                  .reference,
                                              uploadedBy: currentUserReference,
                                              createdAt: getCurrentTimestamp,
                                              fileName:
                                                  _model.textController.text,
                                              fileType: '',
                                              audioUrl: _model
                                                  .uploadedFileUrl_audioUpload,
                                              displayName: columnRoutinesRecord
                                                  .displayName,
                                            ),
                                          ),
                                        );
                                        _model.filesRef6 =
                                            FilesRecord.getDocumentFromData(
                                              createFilesRecordData(
                                                routineRef: columnRoutinesRecord
                                                    .reference,
                                                uploadedBy:
                                                    currentUserReference,
                                                createdAt: getCurrentTimestamp,
                                                fileName:
                                                    _model.textController.text,
                                                fileType: '',
                                                audioUrl: _model
                                                    .uploadedFileUrl_audioUpload,
                                                displayName:
                                                    columnRoutinesRecord
                                                        .displayName,
                                              ),
                                              filesRecordReference,
                                            );

                                        await columnRoutinesRecord.reference
                                            .update(
                                              createRoutinesRecordData(
                                                musicName:
                                                    _model.textController.text,
                                                musicPath: _model
                                                    .uploadedFileUrl_audioUpload,
                                                musicAudio: _model
                                                    .uploadedFileUrl_audioUpload,
                                              ),
                                            );
                                        await Future.wait([
                                          Future(() async {
                                            context.pushNamed(
                                              RoutineFilesPageWidget.routeName,
                                              queryParameters: {
                                                'routineRef': serializeParam(
                                                  widget!.routineRef,
                                                  ParamType.DocumentReference,
                                                ),
                                              }.withoutNulls,
                                            );
                                          }),
                                          Future(() async {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Routine music uploaded!',
                                                  style: TextStyle(
                                                    color: FlutterFlowTheme.of(
                                                      context,
                                                    ).secondaryBackground,
                                                  ),
                                                ),
                                                duration: Duration(
                                                  milliseconds: 4000,
                                                ),
                                                backgroundColor:
                                                    FlutterFlowTheme.of(
                                                      context,
                                                    ).success,
                                              ),
                                            );
                                          }),
                                        ]);
                                        if (valueOrDefault<bool>(
                                          currentUserDocument?.isIndependent,
                                          false,
                                        )) {
                                          triggerPushNotification(
                                            notificationTitle:
                                                '📂📂NEW FILE UPLOAD',
                                            notificationText:
                                                'a new file has been added to ${columnRoutinesRecord.routineName} - click here to check it out',
                                            notificationSound: 'default',
                                            userRefs: [currentUserReference!],
                                            initialPageName: 'RoutineFilesPage',
                                            parameterData: {
                                              'routineRef': columnRoutinesRecord
                                                  .reference,
                                              'filesRef':
                                                  _model.filesRef5?.reference,
                                              'musicAudio':
                                                  _model.filesRef6?.musicAudio,
                                              'musicName':
                                                  _model.filesRef6?.musicName,
                                            },
                                          );
                                        } else {
                                          triggerPushNotification(
                                            notificationTitle:
                                                '📂📂NEW FILE UPLOAD',
                                            notificationText:
                                                'a new file has been added to ${columnRoutinesRecord.routineName} - click here to check it out',
                                            notificationSound: 'default',
                                            userRefs: columnRoutinesRecord
                                                .invitedUsers
                                                .toList(),
                                            initialPageName: 'RoutineFilesPage',
                                            parameterData: {
                                              'routineRef': columnRoutinesRecord
                                                  .reference,
                                              'filesRef':
                                                  _model.filesRef5?.reference,
                                              'musicAudio':
                                                  _model.filesRef6?.musicAudio,
                                              'musicName':
                                                  _model.filesRef6?.musicName,
                                            },
                                          );
                                        }

                                        safeSetState(() {});
                                      },
                                      text: 'Save as routine music',
                                      options: FFButtonOptions(
                                        width: 50.0,
                                        height: 30.0,
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                          16.0,
                                          0.0,
                                          16.0,
                                          0.0,
                                        ),
                                        iconPadding:
                                            EdgeInsetsDirectional.fromSTEB(
                                              0.0,
                                              0.0,
                                              0.0,
                                              0.0,
                                            ),
                                        color: FlutterFlowTheme.of(
                                          context,
                                        ).secondary,
                                        textStyle: FlutterFlowTheme.of(context)
                                            .titleSmall
                                            .override(
                                              fontFamily: 'Garet',
                                              color: Colors.white,
                                              fontSize: 14.0,
                                              letterSpacing: 0.0,
                                            ),
                                        elevation: 0.0,
                                        borderRadius: BorderRadius.circular(
                                          8.0,
                                        ),
                                      ),
                                    ),
                                  ),
                              ].divide(SizedBox(height: 5.0)),
                            );
                          },
                        ),
                      ),
                    ].divide(SizedBox(height: 10.0)),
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
