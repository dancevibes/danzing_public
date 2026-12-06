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
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'upload_video_model.dart';
export 'upload_video_model.dart';

class UploadVideoWidget extends StatefulWidget {
  const UploadVideoWidget({
    super.key,
    this.routineRef,
    this.isClass,
    this.uploadSource,
  });

  final DocumentReference? routineRef;
  final bool? isClass;
  final String? uploadSource;

  static String routeName = 'uploadVideo';
  static String routePath = '/uploadVideo';

  @override
  State<UploadVideoWidget> createState() => _UploadVideoWidgetState();
}

class _UploadVideoWidgetState extends State<UploadVideoWidget>
    with TickerProviderStateMixin {
  late UploadVideoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UploadVideoModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (widget!.uploadSource == 'gallery') {
        final selectedMedia = await selectFiles(
          allowedExtensions: ['mp4'],
        );
        if (selectedMedia != null &&
            selectedMedia
                .every((m) => validateFileFormat(m.storagePath, context))) {
          safeSetState(() => _model.isDataUploading_galleryURL12 = true);
          var selectedUploadedFiles = <FFUploadedFile>[];

          var downloadUrls = <String>[];
          try {
            showUploadMessage(
              context,
              'Uploading file...',
              showLoading: true,
            );
            selectedUploadedFiles = selectedMedia
                .map((m) => FFUploadedFile(
                      name: m.storagePath.split('/').last,
                      bytes: m.bytes,
                      height: m.dimensions?.height,
                      width: m.dimensions?.width,
                      blurHash: m.blurHash,
                      originalFilename: m.originalFilename,
                    ))
                .toList();

            downloadUrls = (await Future.wait(
              selectedMedia.map(
                (m) async => await uploadData(m.storagePath, m.bytes),
              ),
            ))
                .where((u) => u != null)
                .map((u) => u!)
                .toList();
          } finally {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            _model.isDataUploading_galleryURL12 = false;
          }
          if (selectedUploadedFiles.length == selectedMedia.length &&
              downloadUrls.length == selectedMedia.length) {
            safeSetState(() {
              _model.uploadedLocalFile_galleryURL12 =
                  selectedUploadedFiles.first;
              _model.uploadedFileUrl_galleryURL12 = downloadUrls.first;
            });
            showUploadMessage(context, 'Success!');
          } else {
            safeSetState(() {});
            showUploadMessage(context, 'Failed to upload data');
            return;
          }
        }

        _model.tempFileURL = _model.uploadedFileUrl_galleryURL12;
        _model.tempFilePath = _model.uploadedFileUrl_galleryURL12;
        safeSetState(() {});
      }
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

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
    _model.dispose();

    super.dispose();
  }

  Future<List<DocumentReference>> _chooseCorrectionSessions(
    DocumentReference routineRef,
  ) async {
    final snapshots = await FeedbackSessionRecord.collection
        .where('routineRef', isEqualTo: routineRef)
        .get();
    final available = snapshots.docs
        .map(FeedbackSessionRecord.fromSnapshot)
        .where((session) => session.videoRef == null)
        .toList();
    if (!mounted || available.isEmpty) return [];

    final selected = <DocumentReference>{};
    return await showDialog<List<DocumentReference>>(
          context: context,
          builder: (dialogContext) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('Link existing corrections?'),
              content: SizedBox(
                width: 420,
                child: ListView(
                  shrinkWrap: true,
                  children: available
                      .map(
                        (session) => CheckboxListTile(
                          value: selected.contains(session.reference),
                          title: Text(
                            session.displayName.isEmpty
                                ? 'Correction session'
                                : session.displayName,
                          ),
                          subtitle: Text(
                            session.sessionDate == null
                                ? 'No date'
                                : dateTimeFormat('yMMMd', session.sessionDate!),
                          ),
                          onChanged: (checked) => setDialogState(() {
                            if (checked == true) {
                              selected.add(session.reference);
                            } else {
                              selected.remove(session.reference);
                            }
                          }),
                        ),
                      )
                      .toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, <DocumentReference>[]),
                  child: const Text('Skip'),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, selected.toList()),
                  child: const Text('Link selected'),
                ),
              ],
            ),
          ),
        ) ??
        [];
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
                begin: AlignmentDirectional(-0.34, 1.0),
                end: AlignmentDirectional(0.34, -1.0),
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
                      Text(
                        'Upload Video',
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily: 'Garet',
                              color: FlutterFlowTheme.of(context).video,
                              fontSize: 24.0,
                              letterSpacing: 0.0,
                              fontWeight: FontWeight.w600,
                            ),
                        overflow: TextOverflow.clip,
                      ).animateOnPageLoad(
                          animationsMap['textOnPageLoadAnimation']!),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.max,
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
                          Text(
                            'File uploaded!',
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: 'Garet',
                                  fontSize: 16.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w500,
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
                                color: FlutterFlowTheme.of(context).secondary,
                                width: 3.0,
                              ),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: FlutterFlowTheme.of(context).primary,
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
                          style:
                              FlutterFlowTheme.of(context).bodyMedium.override(
                                    fontFamily: 'Garet',
                                    fontSize: 24.0,
                                    letterSpacing: 0.0,
                                  ),
                          cursorColor: FlutterFlowTheme.of(context).primaryText,
                          enableInteractiveSelection: true,
                          validator: _model.textControllerValidator
                              .asValidator(context),
                        ),
                      ),
                      if (widget!.isClass != true)
                        Align(
                          alignment: AlignmentDirectional(0.0, 0.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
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
                                              _model.choiceChipsValue1 =
                                                  val?.firstOrNull);
                                          _model.selectedSubFolder =
                                              _model.choiceChipsValue1!;
                                          safeSetState(() {});
                                        },
                                        selectedChipStyle: ChipStyle(
                                          backgroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .cTAs,
                                          textStyle: FlutterFlowTheme.of(
                                                  context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                letterSpacing: 0.0,
                                              ),
                                          iconColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          iconSize: 16.0,
                                          labelPadding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  12.0, 4.0, 12.0, 4.0),
                                          elevation: 0.0,
                                          borderColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                        ),
                                        unselectedChipStyle: ChipStyle(
                                          backgroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          textStyle: FlutterFlowTheme.of(
                                                  context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                letterSpacing: 0.0,
                                              ),
                                          iconColor:
                                              FlutterFlowTheme.of(context)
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
                                        controller: _model
                                                .choiceChipsValueController1 ??=
                                            FormFieldController<List<String>>(
                                          [],
                                        ),
                                        wrapped: false,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ].divide(SizedBox(height: 12.0)),
                          ),
                        ),
                      if (widget!.isClass != true)
                        Align(
                          alignment: AlignmentDirectional(0.0, 0.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: AlignmentDirectional(0.0, 0.0),
                                child: Text(
                                  'Tag the video:',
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
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: AlignmentDirectional(0.0, 0.0),
                                      child: FlutterFlowChoiceChips(
                                        options: [
                                          ChipData('mark', Icons.draw_rounded),
                                          ChipData('walkthrough',
                                              Icons.spoke_outlined),
                                          ChipData(
                                              'full out', Icons.bolt_rounded)
                                        ],
                                        onChanged: (val) async {
                                          safeSetState(() =>
                                              _model.choiceChipsValue2 =
                                                  val?.firstOrNull);
                                          _model.selectedSubFolder =
                                              _model.choiceChipsValue2!;
                                          safeSetState(() {});
                                        },
                                        selectedChipStyle: ChipStyle(
                                          backgroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .tertiary,
                                          textStyle: FlutterFlowTheme.of(
                                                  context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                letterSpacing: 0.0,
                                              ),
                                          iconColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondary,
                                          iconSize: 16.0,
                                          labelPadding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  12.0, 4.0, 12.0, 4.0),
                                          elevation: 0.0,
                                          borderColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                        ),
                                        unselectedChipStyle: ChipStyle(
                                          backgroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          textStyle: FlutterFlowTheme.of(
                                                  context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                letterSpacing: 0.0,
                                              ),
                                          iconColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          iconSize: 16.0,
                                          labelPadding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  12.0, 4.0, 12.0, 4.0),
                                          elevation: 0.0,
                                          borderColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                        ),
                                        chipSpacing: 8.0,
                                        rowSpacing: 8.0,
                                        multiselect: false,
                                        alignment: WrapAlignment.start,
                                        controller: _model
                                                .choiceChipsValueController2 ??=
                                            FormFieldController<List<String>>(
                                          [],
                                        ),
                                        wrapped: false,
                                      ),
                                    ),
                                  ),
                                ],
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
                                  child: FutureBuilder<RoutinesRecord>(
                                    future: RoutinesRecord.getDocumentOnce(
                                        columnRoutinesRecord.reference),
                                    builder: (context, snapshot) {
                                      // Customize what your widget looks like when it's loading.
                                      if (!snapshot.hasData) {
                                        return Center(
                                          child: LinearProgressIndicator(
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                          ),
                                        );
                                      }

                                      final buttonRoutinesRecord =
                                          snapshot.data!;

                                      return FFButtonWidget(
                                        onPressed: ((_model.tempFileURL ==
                                                        null ||
                                                    _model.tempFileURL == '') ||
                                                (_model.textController.text ==
                                                        null ||
                                                    _model.textController
                                                            .text ==
                                                        '') ||
                                                ((columnRoutinesRecord
                                                            .isClass !=
                                                        true) &&
                                                    (_model.selectedSubFolder ==
                                                        '')))
                                            ? null
                                            : () async {
                                                final correctionSessionRefs =
                                                    await _chooseCorrectionSessions(
                                                  buttonRoutinesRecord
                                                      .reference,
                                                );
                                                var filesRecordReference =
                                                    FilesRecord.collection
                                                        .doc();
                                                await filesRecordReference
                                                    .set(shareRoutineFileWithMembers(createFilesRecordData(
                                                  fileName: _model
                                                      .textController.text,
                                                  filePath: _model.tempFilePath,
                                                  routineRef:
                                                      buttonRoutinesRecord
                                                          .reference,
                                                  uploadedBy:
                                                      currentUserReference,
                                                  createdAt:
                                                      getCurrentTimestamp,
                                                  fileType: 'video',
                                                  subFolder:
                                                      _model.choiceChipsValue1,
                                                  displayName:
                                                      buttonRoutinesRecord
                                                          .displayName,
                                                  videoUrl: _model
                                                      .uploadedFileUrl_galleryURL12,
                                                  vidClassify:
                                                      _model.choiceChipsValue2,
                                                )));
                                                _model.filesRef1 = FilesRecord
                                                    .getDocumentFromData(
                                                        createFilesRecordData(
                                                          fileName: _model
                                                              .textController
                                                              .text,
                                                          filePath: _model
                                                              .tempFilePath,
                                                          routineRef:
                                                              buttonRoutinesRecord
                                                                  .reference,
                                                          uploadedBy:
                                                              currentUserReference,
                                                          createdAt:
                                                              getCurrentTimestamp,
                                                          fileType: 'video',
                                                          subFolder: _model
                                                              .choiceChipsValue1,
                                                          displayName:
                                                              buttonRoutinesRecord
                                                                  .displayName,
                                                          videoUrl: _model
                                                              .uploadedFileUrl_galleryURL12,
                                                          vidClassify: _model
                                                              .choiceChipsValue2,
                                                        ),
                                                        filesRecordReference);
                                                if (correctionSessionRefs
                                                    .isNotEmpty) {
                                                  final batch =
                                                      FirebaseFirestore.instance
                                                          .batch();
                                                  for (final sessionRef
                                                      in correctionSessionRefs) {
                                                    batch.update(
                                                      sessionRef,
                                                      {
                                                        'videoRef':
                                                            filesRecordReference
                                                      },
                                                    );
                                                  }
                                                  await batch.commit();
                                                }
                                                if (valueOrDefault<bool>(
                                                    currentUserDocument
                                                        ?.isIndependent,
                                                    false)) {
                                                  triggerPushNotification(
                                                    notificationTitle:
                                                        '📂📂NEW FILE UPLOAD',
                                                    notificationText:
                                                        'a new file has been added to ${buttonRoutinesRecord.routineName} - click here to check it out',
                                                    notificationSound:
                                                        'default',
                                                    userRefs: [
                                                      currentUserReference!
                                                    ],
                                                    initialPageName:
                                                        'RoutineFilesPage',
                                                    parameterData: {
                                                      'routineRef':
                                                          buttonRoutinesRecord
                                                              .reference,
                                                    },
                                                  );
                                                } else {
                                                  triggerPushNotification(
                                                    notificationTitle:
                                                        '📂📂NEW FILE UPLOAD',
                                                    notificationText:
                                                        'a new file has been added to ${buttonRoutinesRecord.routineName} - click here to check it out',
                                                    notificationSound:
                                                        'default',
                                                    userRefs:
                                                        buttonRoutinesRecord
                                                            .invitedUsers
                                                            .toList(),
                                                    initialPageName:
                                                        'RoutineFilesPage',
                                                    parameterData: {
                                                      'routineRef':
                                                          buttonRoutinesRecord
                                                              .reference,
                                                    },
                                                  );
                                                }

                                                context.pushNamed(
                                                  VideoPlayerPageWidget
                                                      .routeName,
                                                  queryParameters: {
                                                    'routineRef': serializeParam(
                                                      buttonRoutinesRecord
                                                          .reference,
                                                      ParamType
                                                          .DocumentReference,
                                                    ),
                                                    'videoURL': serializeParam(
                                                      _model.filesRef1?.videoUrl,
                                                      ParamType.String,
                                                    ),
                                                    'videoName': serializeParam(
                                                      _model.filesRef1?.fileName,
                                                      ParamType.String,
                                                    ),
                                                    'fileRef': serializeParam(
                                                      _model.filesRef1?.reference,
                                                      ParamType
                                                          .DocumentReference,
                                                    ),
                                                    'isClass': serializeParam(
                                                      buttonRoutinesRecord
                                                          .isClass,
                                                      ParamType.bool,
                                                    ),
                                                  }.withoutNulls,
                                                );

                                                safeSetState(() {});
                                              },
                                        text: 'Upload video',
                                        options: FFButtonOptions(
                                          width: 30.0,
                                          height: 30.0,
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  16.0, 0.0, 16.0, 0.0),
                                          iconPadding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  0.0, 0.0, 0.0, 0.0),
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          textStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmall
                                                  .override(
                                                    fontFamily: 'Garet',
                                                    color: Colors.white,
                                                    letterSpacing: 0.0,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                          elevation: 0.0,
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                          disabledColor:
                                              FlutterFlowTheme.of(context)
                                                  .accent1,
                                          disabledTextColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryBackground,
                                        ),
                                      );
                                    },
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
