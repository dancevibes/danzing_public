import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_choice_chips.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'upload_recording_model.dart';
export 'upload_recording_model.dart';

class UploadRecordingWidget extends StatefulWidget {
  const UploadRecordingWidget({
    super.key,
    required this.routineRef,
    required this.uploadSource,
  });

  final DocumentReference? routineRef;
  final String? uploadSource;

  static String routeName = 'uploadRecording';
  static String routePath = '/uploadRecording';

  @override
  State<UploadRecordingWidget> createState() => _UploadRecordingWidgetState();
}

class _UploadRecordingWidgetState extends State<UploadRecordingWidget>
    with TickerProviderStateMixin {
  late UploadRecordingModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UploadRecordingModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.isRecording = false;
      safeSetState(() {});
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
                      RoutineFilesPageWidget.routeName,
                      queryParameters: {
                        'routineRef': serializeParam(
                          widget!.routineRef,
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
                  FlutterFlowTheme.of(context).fileGradientStop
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
                              style: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(context).audio,
                                    fontSize: 24.0,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            TextSpan(
                              text: 'Recording',
                              style: TextStyle(
                                fontStyle: FontStyle.normal,
                              ),
                            )
                          ],
                          style:
                              FlutterFlowTheme.of(context).bodyMedium.override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(context).audio,
                                    fontSize: 24.0,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        textAlign: TextAlign.center,
                      ).animateOnPageLoad(
                          animationsMap['richTextOnPageLoadAnimation']!),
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
                            Align(
                              alignment: AlignmentDirectional(0.0, 0.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  if (_model.isRecording)
                                    Lottie.asset(
                                      'assets/jsons/Audio&Voice-A-001.json',
                                      width: 500.0,
                                      height: 100.0,
                                      fit: BoxFit.contain,
                                      animate: true,
                                    ),
                                  if (_model.isRecording == false)
                                    Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        FlutterFlowIconButton(
                                          borderRadius: 8.0,
                                          buttonSize: 64.0,
                                          fillColor: valueOrDefault<Color>(
                                            () {
                                              if (_model.isRecording) {
                                                return FlutterFlowTheme.of(
                                                        context)
                                                    .secondary;
                                              } else if (_model.isRecording ==
                                                  false) {
                                                return FlutterFlowTheme.of(
                                                        context)
                                                    .secondaryText;
                                              } else {
                                                return FlutterFlowTheme.of(
                                                        context)
                                                    .primary;
                                              }
                                            }(),
                                            FlutterFlowTheme.of(context)
                                                .primary,
                                          ),
                                          icon: Icon(
                                            Icons.mic_rounded,
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryBackground,
                                            size: 48.0,
                                          ),
                                          onPressed: () async {
                                            await startAudioRecording(
                                              context,
                                              audioRecorder:
                                                  _model.audioRecorder ??=
                                                      AudioRecorder(),
                                            );

                                            _model.isRecording = true;
                                            safeSetState(() {});
                                          },
                                        ),
                                      ],
                                    ),
                                  if (_model.isRecording)
                                    Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        FlutterFlowIconButton(
                                          borderRadius: 8.0,
                                          buttonSize: 64.0,
                                          fillColor: valueOrDefault<Color>(
                                            () {
                                              if (_model.isRecording) {
                                                return FlutterFlowTheme.of(
                                                        context)
                                                    .secondary;
                                              } else if (_model
                                                  .isUploadingRecording) {
                                                return FlutterFlowTheme.of(
                                                        context)
                                                    .secondaryText;
                                              } else {
                                                return FlutterFlowTheme.of(
                                                        context)
                                                    .error;
                                              }
                                            }(),
                                            FlutterFlowTheme.of(context).error,
                                          ),
                                          icon: Icon(
                                            Icons.stop_circle_outlined,
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryBackground,
                                            size: 48.0,
                                          ),
                                          onPressed: () async {
                                            await stopAudioRecording(
                                              audioRecorder:
                                                  _model.audioRecorder,
                                              audioName: 'recordedFileBytes',
                                              onRecordingComplete:
                                                  (audioFilePath, audioBytes) {
                                                _model.audio3 = audioFilePath;
                                                _model.recordedFileBytes =
                                                    audioBytes;
                                              },
                                            );

                                            _model.isUploadingRecording = true;
                                            _model.isRecording = false;
                                            safeSetState(() {});

                                            safeSetState(() {});
                                          },
                                        ),
                                        Text(
                                          'Click to stop audio recording',
                                          style: FlutterFlowTheme.of(context)
                                              .titleSmall
                                              .override(
                                                fontFamily: 'Garet',
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryText,
                                                fontSize: 14.0,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ],
                                    ),
                                ].divide(SizedBox(height: 5.0)),
                              ),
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
                                      color: FlutterFlowTheme.of(context)
                                          .secondary,
                                      width: 3.0,
                                    ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color:
                                          FlutterFlowTheme.of(context).primary,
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
                                  fillColor: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                ),
                                style: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .override(
                                      fontFamily: 'Garet',
                                      fontSize: 24.0,
                                      letterSpacing: 0.0,
                                    ),
                                cursorColor:
                                    FlutterFlowTheme.of(context).primaryText,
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
                                          color: FlutterFlowTheme.of(context)
                                              .secondary,
                                          fontSize: 20.0,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                Expanded(
                                  child: Align(
                                    alignment: AlignmentDirectional(0.0, 0.0),
                                    child: FlutterFlowChoiceChips(
                                      options: [
                                        ChipData('choreography'),
                                        ChipData('rehearsal'),
                                        ChipData('performance')
                                      ],
                                      onChanged: (val) async {
                                        safeSetState(() =>
                                            _model.choiceChipsValue =
                                                val?.firstOrNull);
                                        _model.selectedSubFolder =
                                            _model.choiceChipsValue;
                                        safeSetState(() {});
                                      },
                                      selectedChipStyle: ChipStyle(
                                        backgroundColor:
                                            FlutterFlowTheme.of(context).cTAs,
                                        textStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              fontFamily: 'Garet',
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryBackground,
                                              letterSpacing: 0.0,
                                            ),
                                        iconColor: FlutterFlowTheme.of(context)
                                            .alternate,
                                        iconSize: 16.0,
                                        labelPadding:
                                            EdgeInsetsDirectional.fromSTEB(
                                                12.0, 4.0, 12.0, 4.0),
                                        elevation: 0.0,
                                        borderColor:
                                            FlutterFlowTheme.of(context)
                                                .secondaryBackground,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                      unselectedChipStyle: ChipStyle(
                                        backgroundColor:
                                            FlutterFlowTheme.of(context)
                                                .secondaryBackground,
                                        textStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              fontFamily: 'Garet',
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryText,
                                              letterSpacing: 0.0,
                                            ),
                                        iconColor: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        iconSize: 16.0,
                                        labelPadding:
                                            EdgeInsetsDirectional.fromSTEB(
                                                12.0, 4.0, 12.0, 4.0),
                                        elevation: 0.0,
                                        borderColor:
                                            FlutterFlowTheme.of(context).cTAs,
                                        borderRadius:
                                            BorderRadius.circular(8.0),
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
                                ),
                              ].divide(SizedBox(height: 5.0)),
                            ),
                          ].divide(SizedBox(height: 12.0)),
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 20.0, 0.0, 0.0),
                        child: StreamBuilder<RoutinesRecord>(
                          stream:
                              RoutinesRecord.getDocument(widget!.routineRef!),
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
                                        offset: Offset(
                                          0.0,
                                          4.0,
                                        ),
                                        spreadRadius: 0.0,
                                      )
                                    ],
                                  ),
                                  child: FFButtonWidget(
                                    onPressed: ((_model.isUploadingRecording ==
                                                false) &&
                                            (_model.audio3 != null &&
                                                _model.audio3 != ''))
                                        ? null
                                        : () async {
                                            var filesRecordReference =
                                                FilesRecord.collection.doc();
                                            await filesRecordReference
                                                .set(createFilesRecordData(
                                              fileName:
                                                  _model.textController.text,
                                              subFolder:
                                                  _model.selectedSubFolder,
                                              routineRef: columnRoutinesRecord
                                                  .reference,
                                              uploadedBy: currentUserReference,
                                              createdAt: getCurrentTimestamp,
                                              fileType: 'audio',
                                              audioUrl: _model.audio3,
                                              displayName: columnRoutinesRecord
                                                  .displayName,
                                              isRecording: true,
                                            ));
                                            _model.filesRef5 =
                                                FilesRecord.getDocumentFromData(
                                                    createFilesRecordData(
                                                      fileName: _model
                                                          .textController.text,
                                                      subFolder: _model
                                                          .selectedSubFolder,
                                                      routineRef:
                                                          columnRoutinesRecord
                                                              .reference,
                                                      uploadedBy:
                                                          currentUserReference,
                                                      createdAt:
                                                          getCurrentTimestamp,
                                                      fileType: 'audio',
                                                      audioUrl: _model.audio3,
                                                      displayName:
                                                          columnRoutinesRecord
                                                              .displayName,
                                                      isRecording: true,
                                                    ),
                                                    filesRecordReference);
                                            await Future.wait([
                                              Future(() async {
                                                if (columnRoutinesRecord
                                                    .isClass) {
                                                  context.pushNamed(
                                                    ClassFilesPageWidget
                                                        .routeName,
                                                    queryParameters: {
                                                      'routineRef':
                                                          serializeParam(
                                                        widget!.routineRef,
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
                                                        widget!.routineRef,
                                                        ParamType
                                                            .DocumentReference,
                                                      ),
                                                    }.withoutNulls,
                                                  );
                                                }
                                              }),
                                              Future(() async {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'File uploaded!',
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
                                                            .success,
                                                  ),
                                                );
                                              }),
                                            ]);
                                            if (valueOrDefault<bool>(
                                                currentUserDocument
                                                    ?.isIndependent,
                                                false)) {
                                              triggerPushNotification(
                                                notificationTitle:
                                                    '📂📂NEW FILE UPLOAD',
                                                notificationText:
                                                    'a new file has been added to ${columnRoutinesRecord.routineName} - click here to check it out',
                                                notificationSound: 'default',
                                                userRefs: [
                                                  currentUserReference!
                                                ],
                                                initialPageName:
                                                    'RoutineFilesPage',
                                                parameterData: {
                                                  'routineRef':
                                                      columnRoutinesRecord
                                                          .reference,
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
                                                initialPageName:
                                                    'RoutineFilesPage',
                                                parameterData: {
                                                  'routineRef':
                                                      columnRoutinesRecord
                                                          .reference,
                                                },
                                              );
                                            }

                                            safeSetState(() {});
                                          },
                                    text: 'Upload recording',
                                    options: FFButtonOptions(
                                      width: 50.0,
                                      height: 30.0,
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          16.0, 0.0, 16.0, 0.0),
                                      iconPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                              0.0, 0.0, 0.0, 0.0),
                                      color:
                                          FlutterFlowTheme.of(context).primary,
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
                                      disabledColor:
                                          FlutterFlowTheme.of(context).accent1,
                                      disabledTextColor:
                                          FlutterFlowTheme.of(context)
                                              .primaryBackground,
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
