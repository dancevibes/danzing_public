import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/notifications/notification_service.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/backend/schema/structs/index.dart';
import '/corrections_feature/class_classify/class_classify_widget.dart';
import '/corrections_feature/dancer_names/dancer_names_widget.dart';
import '/corrections_feature/tag_dancers/tag_dancers_widget.dart';
import '/files_feature/music_widget/music_widget_widget.dart';
import '/files_feature/play_widget/play_widget_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'create_correction_session_page_model.dart';
export 'create_correction_session_page_model.dart';

class CreateCorrectionSessionPageWidget extends StatefulWidget {
  const CreateCorrectionSessionPageWidget({
    super.key,
    required this.routineRef,
    required this.audioUrl,
    this.fileRef,
    this.videoStartMs,
  });

  final DocumentReference? routineRef;
  final String? audioUrl;
  final DocumentReference? fileRef;
  final int? videoStartMs;

  static String routeName = 'CreateCorrectionSessionPage';
  static String routePath = '/createCorrectionSessionPage';

  @override
  State<CreateCorrectionSessionPageWidget> createState() =>
      _CreateCorrectionSessionPageWidgetState();
}

class _CreateCorrectionSessionPageWidgetState
    extends State<CreateCorrectionSessionPageWidget> {
  late CreateCorrectionSessionPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreateCorrectionSessionPageModel());
    _model.localStartMs = widget.videoStartMs ?? _model.localStartMs;

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (!(valueOrDefault<bool>(currentUserDocument?.isAdmin, false) ||
          (valueOrDefault(currentUserDocument?.userRole, '') == 'teacher') ||
          valueOrDefault<bool>(currentUserDocument?.isIndependent, false) ||
          (valueOrDefault(currentUserDocument?.userRole, '') == 'dancer'))) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'You do not have permission to create a correction',
              style: TextStyle(
                color: FlutterFlowTheme.of(context).primaryText,
              ),
            ),
            duration: Duration(milliseconds: 4000),
            backgroundColor: FlutterFlowTheme.of(context).accent1,
          ),
        );
        context.safePop();
      }
    });

    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Future<DocumentReference?> _chooseVideoForSession() async {
    if (widget.fileRef != null || widget.routineRef == null) {
      return widget.fileRef;
    }
    final snapshot = await FilesRecord.collection
        .where('routineRef', isEqualTo: widget.routineRef)
        .where('fileType', isEqualTo: 'video')
        .get();
    final videos = snapshot.docs.map(FilesRecord.fromSnapshot).toList();
    if (!mounted || videos.isEmpty) return null;

    DocumentReference? selected;
    return showDialog<DocumentReference?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Link this correction to a video?'),
          content: SizedBox(
            width: 420,
            child: ListView(
              shrinkWrap: true,
              children: [
                RadioListTile<DocumentReference?>(
                  value: null,
                  groupValue: selected,
                  title: const Text('Save without linking'),
                  onChanged: (_) => setDialogState(() => selected = null),
                ),
                ...videos.map(
                  (video) => RadioListTile<DocumentReference?>(
                    value: video.reference,
                    groupValue: selected,
                    title: Text(video.fileName),
                    subtitle: Text(video.vidClassify),
                    onChanged: (value) =>
                        setDialogState(() => selected = value),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Continue'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, selected),
              child: const Text('Link and save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return StreamBuilder<RoutinesRecord>(
      stream: RoutinesRecord.getDocument(widget!.routineRef!),
      builder: (context, snapshot) {
        // Customize what your widget looks like when it's loading.
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Center(
              child: LinearProgressIndicator(
                color: FlutterFlowTheme.of(context).primary,
              ),
            ),
          );
        }

        final createCorrectionSessionPageRoutinesRecord = snapshot.data!;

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
              leading: Padding(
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
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    RichText(
                      textScaler: MediaQuery.of(context).textScaler,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Refine ',
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: 'Garet',
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontSize: 24.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          TextSpan(
                            text: createCorrectionSessionPageRoutinesRecord
                                .routineName,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        ],
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily: 'Garet',
                              color: FlutterFlowTheme.of(context).primary,
                              fontSize: 24.0,
                              letterSpacing: 0.0,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Padding(
                      padding:
                          EdgeInsetsDirectional.fromSTEB(15.0, 0.0, 15.0, 0.0),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  24.0, 0.0, 24.0, 0.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 400.0,
                                    height: 600.0,
                                    decoration: BoxDecoration(
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      boxShadow: [
                                        BoxShadow(
                                          blurRadius: 12.0,
                                          color: Color(0xFF450061),
                                          offset: Offset(
                                            0.0,
                                            3.0,
                                          ),
                                          spreadRadius: 0.0,
                                        )
                                      ],
                                      borderRadius: BorderRadius.circular(12.0),
                                      border: Border.all(
                                        color: FlutterFlowTheme.of(context)
                                            .secondary,
                                        width: 3.0,
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        0.0, 5.0, 0.0, 0.0),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Expanded(
                                                      child: Builder(
                                                        builder: (context) =>
                                                            Container(
                                                          width:
                                                              MediaQuery.sizeOf(
                                                                          context)
                                                                      .width *
                                                                  1.0,
                                                          child: TextFormField(
                                                            controller: _model
                                                                .textController,
                                                            focusNode: _model
                                                                .textFieldFocusNode,
                                                            onFieldSubmitted:
                                                                (_) async {
                                                              if (createCorrectionSessionPageRoutinesRecord
                                                                  .isClass) {
                                                                await showDialog(
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (dialogContext) {
                                                                    return Dialog(
                                                                      elevation:
                                                                          0,
                                                                      insetPadding:
                                                                          EdgeInsets
                                                                              .zero,
                                                                      backgroundColor:
                                                                          Colors
                                                                              .transparent,
                                                                      alignment: AlignmentDirectional(
                                                                              0.0,
                                                                              0.0)
                                                                          .resolve(
                                                                              Directionality.of(context)),
                                                                      child:
                                                                          GestureDetector(
                                                                        onTap:
                                                                            () {
                                                                          FocusScope.of(dialogContext)
                                                                              .unfocus();
                                                                          FocusManager
                                                                              .instance
                                                                              .primaryFocus
                                                                              ?.unfocus();
                                                                        },
                                                                        child:
                                                                            ClassClassifyWidget(
                                                                          correctionItem: _model
                                                                              .textController
                                                                              .text,
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                );
                                                              }
                                                              if (valueOrDefault<
                                                                          bool>(
                                                                      currentUserDocument
                                                                          ?.isIndependent,
                                                                      false) ==
                                                                  true) {
                                                                if (createCorrectionSessionPageRoutinesRecord
                                                                            .musicPath !=
                                                                        null &&
                                                                    createCorrectionSessionPageRoutinesRecord
                                                                            .musicPath !=
                                                                        '') {
                                                                  await showDialog(
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (dialogContext) {
                                                                      return Dialog(
                                                                        elevation:
                                                                            0,
                                                                        insetPadding:
                                                                            EdgeInsets.zero,
                                                                        backgroundColor:
                                                                            Colors
                                                                                .transparent,
                                                                        alignment:
                                                                            AlignmentDirectional(0.0, 0.0).resolve(Directionality.of(context)),
                                                                        child:
                                                                            GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            FocusScope.of(dialogContext).unfocus();
                                                                            FocusManager.instance.primaryFocus?.unfocus();
                                                                          },
                                                                          child:
                                                                              MusicWidgetWidget(
                                                                            startMs:
                                                                                _model.localStartMs!,
                                                                            endMs:
                                                                                _model.localEndMs!,
                                                                            musicPath:
                                                                                createCorrectionSessionPageRoutinesRecord.musicPath,
                                                                          ),
                                                                        ),
                                                                      );
                                                                    },
                                                                  );

                                                                  _model.localStartMs =
                                                                      FFAppState()
                                                                          .pendingStartMs;
                                                                  _model.localEndMs =
                                                                      FFAppState()
                                                                          .pendingEndMs;
                                                                  safeSetState(
                                                                      () {});
                                                                }
                                                                _model.addToTempCorrectionItems(
                                                                    CorrectionStructStruct(
                                                                  text: _model
                                                                      .textController
                                                                      .text,
                                                                  classNoteCS:
                                                                      FFAppState()
                                                                          .selectedNoteTypeAS,
                                                                ));
                                                                safeSetState(
                                                                    () {});
                                                                FFAppState()
                                                                    .selectedNoteTypeAS = '';
                                                                safeSetState(
                                                                    () {});
                                                              } else {
                                                                if (createCorrectionSessionPageRoutinesRecord
                                                                            .musicPath !=
                                                                        null &&
                                                                    createCorrectionSessionPageRoutinesRecord
                                                                            .musicPath !=
                                                                        '') {
                                                                  await showDialog(
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (dialogContext) {
                                                                      return Dialog(
                                                                        elevation:
                                                                            0,
                                                                        insetPadding:
                                                                            EdgeInsets.zero,
                                                                        backgroundColor:
                                                                            Colors
                                                                                .transparent,
                                                                        alignment:
                                                                            AlignmentDirectional(0.0, 0.0).resolve(Directionality.of(context)),
                                                                        child:
                                                                            GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            FocusScope.of(dialogContext).unfocus();
                                                                            FocusManager.instance.primaryFocus?.unfocus();
                                                                          },
                                                                          child:
                                                                              MusicWidgetWidget(
                                                                            startMs:
                                                                                _model.localStartMs!,
                                                                            endMs:
                                                                                _model.localEndMs!,
                                                                            musicPath:
                                                                                createCorrectionSessionPageRoutinesRecord.musicPath,
                                                                          ),
                                                                        ),
                                                                      );
                                                                    },
                                                                  );

                                                                  _model.localStartMs =
                                                                      FFAppState()
                                                                          .pendingStartMs;
                                                                  _model.localEndMs =
                                                                      FFAppState()
                                                                          .pendingEndMs;
                                                                  safeSetState(
                                                                      () {});
                                                                  await showDialog(
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (dialogContext) {
                                                                      return Dialog(
                                                                        elevation:
                                                                            0,
                                                                        insetPadding:
                                                                            EdgeInsets.zero,
                                                                        backgroundColor:
                                                                            Colors
                                                                                .transparent,
                                                                        alignment:
                                                                            AlignmentDirectional(0.0, 0.0).resolve(Directionality.of(context)),
                                                                        child:
                                                                            GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            FocusScope.of(dialogContext).unfocus();
                                                                            FocusManager.instance.primaryFocus?.unfocus();
                                                                          },
                                                                          child:
                                                                              TagDancersWidget(
                                                                            routineRef:
                                                                                createCorrectionSessionPageRoutinesRecord.reference,
                                                                          ),
                                                                        ),
                                                                      );
                                                                    },
                                                                  );

                                                                  _model.addToTempCorrectionItems(
                                                                      CorrectionStructStruct(
                                                                    text: _model
                                                                        .textController
                                                                        .text,
                                                                    targetUserRefCS:
                                                                        FFAppState()
                                                                            .targetUserRefAS,
                                                                    taggedNameCS:
                                                                        FFAppState()
                                                                            .taggedNameAS,
                                                                  ));
                                                                  safeSetState(
                                                                      () {});
                                                                  FFAppState()
                                                                      .deleteTaggedNameAS();
                                                                  FFAppState()
                                                                      .taggedNameAS = [];

                                                                  FFAppState()
                                                                      .deleteTargetUserRefAS();
                                                                  FFAppState()
                                                                      .targetUserRefAS = [];

                                                                  safeSetState(
                                                                      () {});
                                                                } else {
                                                                  await showDialog(
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (dialogContext) {
                                                                      return Dialog(
                                                                        elevation:
                                                                            0,
                                                                        insetPadding:
                                                                            EdgeInsets.zero,
                                                                        backgroundColor:
                                                                            Colors
                                                                                .transparent,
                                                                        alignment:
                                                                            AlignmentDirectional(0.0, 0.0).resolve(Directionality.of(context)),
                                                                        child:
                                                                            GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            FocusScope.of(dialogContext).unfocus();
                                                                            FocusManager.instance.primaryFocus?.unfocus();
                                                                          },
                                                                          child:
                                                                              TagDancersWidget(
                                                                            routineRef:
                                                                                createCorrectionSessionPageRoutinesRecord.reference,
                                                                          ),
                                                                        ),
                                                                      );
                                                                    },
                                                                  );

                                                                  _model.addToTempCorrectionItems(
                                                                      CorrectionStructStruct(
                                                                    text: _model
                                                                        .textController
                                                                        .text,
                                                                    targetUserRefCS:
                                                                        FFAppState()
                                                                            .targetUserRefAS,
                                                                    taggedNameCS:
                                                                        FFAppState()
                                                                            .taggedNameAS,
                                                                    classNoteCS:
                                                                        FFAppState()
                                                                            .selectedNoteTypeAS,
                                                                  ));
                                                                  safeSetState(
                                                                      () {});
                                                                  FFAppState()
                                                                      .deleteTaggedNameAS();
                                                                  FFAppState()
                                                                      .taggedNameAS = [];

                                                                  FFAppState()
                                                                      .deleteTargetUserRefAS();
                                                                  FFAppState()
                                                                      .targetUserRefAS = [];

                                                                  FFAppState()
                                                                      .selectedNoteTypeAS = '';
                                                                  safeSetState(
                                                                      () {});
                                                                }
                                                              }

                                                              _model
                                                                  .textController
                                                                  ?.text = '';
                                                              _model
                                                                  .textFieldFocusNode
                                                                  ?.requestFocus();
                                                              WidgetsBinding
                                                                  .instance
                                                                  .addPostFrameCallback(
                                                                      (_) {
                                                                _model.textController
                                                                        ?.selection =
                                                                    TextSelection
                                                                        .collapsed(
                                                                  offset: _model
                                                                      .textController!
                                                                      .text
                                                                      .length,
                                                                );
                                                              });
                                                            },
                                                            autofocus: false,
                                                            obscureText: false,
                                                            decoration:
                                                                InputDecoration(
                                                              isDense: true,
                                                              labelStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .override(
                                                                        fontFamily:
                                                                            'Garet',
                                                                        color: FlutterFlowTheme.of(context)
                                                                            .secondaryBackground,
                                                                        fontSize:
                                                                            12.0,
                                                                        letterSpacing:
                                                                            0.0,
                                                                      ),
                                                              hintText:
                                                                  'Add correction',
                                                              hintStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .override(
                                                                        fontFamily:
                                                                            'Garet',
                                                                        fontSize:
                                                                            12.0,
                                                                        letterSpacing:
                                                                            0.0,
                                                                      ),
                                                              enabledBorder:
                                                                  OutlineInputBorder(
                                                                borderSide:
                                                                    BorderSide(
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .tertiary,
                                                                  width: 1.0,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12.0),
                                                              ),
                                                              focusedBorder:
                                                                  OutlineInputBorder(
                                                                borderSide:
                                                                    BorderSide(
                                                                  color: Color(
                                                                      0x00000000),
                                                                  width: 1.0,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12.0),
                                                              ),
                                                              errorBorder:
                                                                  OutlineInputBorder(
                                                                borderSide:
                                                                    BorderSide(
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .error,
                                                                  width: 1.0,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12.0),
                                                              ),
                                                              focusedErrorBorder:
                                                                  OutlineInputBorder(
                                                                borderSide:
                                                                    BorderSide(
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .error,
                                                                  width: 1.0,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12.0),
                                                              ),
                                                              filled: true,
                                                              fillColor: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primaryBackground,
                                                            ),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .bodyMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Garet',
                                                                  fontSize:
                                                                      12.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                ),
                                                            cursorColor:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryText,
                                                            enableInteractiveSelection:
                                                                true,
                                                            validator: _model
                                                                .textControllerValidator
                                                                .asValidator(
                                                                    context),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ].divide(
                                                      SizedBox(width: 16.0)),
                                                ),
                                              ),
                                            ].divide(SizedBox(height: 5.0)),
                                          ),
                                          Builder(
                                            builder: (context) {
                                              final eventDetails = _model
                                                  .tempCorrectionItems
                                                  .toList();

                                              return ListView.separated(
                                                padding: EdgeInsets.zero,
                                                primary: false,
                                                shrinkWrap: true,
                                                physics:
                                                    NeverScrollableScrollPhysics(),
                                                scrollDirection: Axis.vertical,
                                                itemCount: eventDetails.length,
                                                separatorBuilder: (_, __) =>
                                                    SizedBox(height: 5.0),
                                                itemBuilder: (context,
                                                    eventDetailsIndex) {
                                                  final eventDetailsItem =
                                                      eventDetails[
                                                          eventDetailsIndex];
                                                  return Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    children: [
                                                      Flex(
                                                        direction:
                                                            Axis.vertical,
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceAround,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .center,
                                                            children: [
                                                              if ((widget!.audioUrl !=
                                                                          null &&
                                                                      widget!.audioUrl !=
                                                                          '') &&
                                                                  (createCorrectionSessionPageRoutinesRecord
                                                                          .isClass !=
                                                                      true))
                                                                Builder(
                                                                  builder:
                                                                      (context) =>
                                                                          FlutterFlowIconButton(
                                                                    borderRadius:
                                                                        8.0,
                                                                    buttonSize:
                                                                        30.0,
                                                                    fillColor: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                    icon: Icon(
                                                                      Icons
                                                                          .play_arrow_rounded,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .secondaryBackground,
                                                                      size:
                                                                          15.0,
                                                                    ),
                                                                    onPressed:
                                                                        () async {
                                                                      await showDialog(
                                                                        context:
                                                                            context,
                                                                        builder:
                                                                            (dialogContext) {
                                                                          return Dialog(
                                                                            elevation:
                                                                                0,
                                                                            insetPadding:
                                                                                EdgeInsets.zero,
                                                                            backgroundColor:
                                                                                Colors
                                                                                    .transparent,
                                                                            alignment:
                                                                                AlignmentDirectional(0.0, 0.0).resolve(Directionality.of(context)),
                                                                            child:
                                                                                GestureDetector(
                                                                              onTap: () {
                                                                                FocusScope.of(dialogContext).unfocus();
                                                                                FocusManager.instance.primaryFocus?.unfocus();
                                                                              },
                                                                              child: PlayWidgetWidget(
                                                                                startMs: _model.localStartMs!,
                                                                                endMs: _model.localEndMs!,
                                                                                audioUrl: widget!.audioUrl!,
                                                                              ),
                                                                            ),
                                                                          );
                                                                        },
                                                                      );
                                                                    },
                                                                  ),
                                                                ),
                                                              Align(
                                                                alignment:
                                                                    AlignmentDirectional(
                                                                        0.0,
                                                                        0.0),
                                                                child:
                                                                    Container(
                                                                  width: 180.0,
                                                                  height: 50.0,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            12.0),
                                                                    border:
                                                                        Border
                                                                            .all(
                                                                      color:
                                                                          () {
                                                                        if (eventDetailsItem.classNoteCS ==
                                                                            'mindset') {
                                                                          return FlutterFlowTheme.of(context)
                                                                              .mindset;
                                                                        } else if (eventDetailsItem.classNoteCS ==
                                                                            'drill') {
                                                                          return FlutterFlowTheme.of(context)
                                                                              .drill;
                                                                        } else if (eventDetailsItem.classNoteCS ==
                                                                            'idea') {
                                                                          return FlutterFlowTheme.of(context)
                                                                              .idea;
                                                                        } else {
                                                                          return FlutterFlowTheme.of(context)
                                                                              .secondaryBackground;
                                                                        }
                                                                      }(),
                                                                    ),
                                                                  ),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .max,
                                                                    children: [
                                                                      if (eventDetailsItem
                                                                              .classNoteCS ==
                                                                          'drill')
                                                                        Icon(
                                                                          Icons
                                                                              .fitness_center_rounded,
                                                                          color:
                                                                              FlutterFlowTheme.of(context).drill,
                                                                          size:
                                                                              24.0,
                                                                        ),
                                                                      if (eventDetailsItem
                                                                              .classNoteCS ==
                                                                          'idea')
                                                                        Icon(
                                                                          Icons
                                                                              .lightbulb_rounded,
                                                                          color:
                                                                              FlutterFlowTheme.of(context).idea,
                                                                          size:
                                                                              24.0,
                                                                        ),
                                                                      if (eventDetailsItem
                                                                              .classNoteCS ==
                                                                          'mindset')
                                                                        Icon(
                                                                          Icons
                                                                              .note_add_rounded,
                                                                          color:
                                                                              FlutterFlowTheme.of(context).mindset,
                                                                          size:
                                                                              24.0,
                                                                        ),
                                                                      Container(
                                                                        width:
                                                                            180.0,
                                                                        height:
                                                                            50.0,
                                                                        child: custom_widgets
                                                                            .WrappingCorrectionText(
                                                                          width:
                                                                              180.0,
                                                                          height:
                                                                              50.0,
                                                                          text:
                                                                              valueOrDefault<String>(
                                                                            eventDetailsItem.text,
                                                                            'Ex: higher leg hold',
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional(
                                                                            1.0,
                                                                            1.0),
                                                                    child:
                                                                        FlutterFlowIconButton(
                                                                      borderColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .error,
                                                                      borderRadius:
                                                                          8.0,
                                                                      buttonSize:
                                                                          30.0,
                                                                      icon:
                                                                          Icon(
                                                                        Icons
                                                                            .delete_forever,
                                                                        color: Color(
                                                                            0x7EB00020),
                                                                        size:
                                                                            15.0,
                                                                      ),
                                                                      onPressed:
                                                                          () async {
                                                                        _model.removeAtIndexFromTempCorrectionItems(
                                                                            eventDetailsIndex);
                                                                        safeSetState(
                                                                            () {});
                                                                      },
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                      Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          SizedBox(
                                                            width: 300.0,
                                                            child: Divider(
                                                              thickness: 1.0,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primaryText,
                                                            ),
                                                          ),
                                                          if (eventDetailsItem
                                                              .taggedNameCS
                                                              .isNotEmpty)
                                                            Align(
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                      1.0, 0.0),
                                                              child:
                                                                  DancerNamesWidget(
                                                                key: Key(
                                                                    'Keyqjk_${eventDetailsIndex}_of_${eventDetails.length}'),
                                                                dancerNames:
                                                                    eventDetailsItem
                                                                        .taggedNameCS,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                          onPressed: (_model.tempCorrectionItems
                                                      .length ==
                                                  0)
                                              ? null
                                              : () async {
                                                  final selectedVideoRef =
                                                      await _chooseVideoForSession();
                                                  var feedbackSessionRecordReference =
                                                      FeedbackSessionRecord
                                                          .collection
                                                          .doc();
                                                  await feedbackSessionRecordReference
                                                      .set(
                                                          createFeedbackSessionRecordData(
                                                    routineRef:
                                                        widget!.routineRef,
                                                    videoRef: selectedVideoRef,
                                                    sessionDate:
                                                        getCurrentTimestamp,
                                                    createdBy:
                                                        currentUserReference,
                                                    correctionCount: _model
                                                        .tempCorrectionItems
                                                        .length
                                                        .toDouble(),
                                                    doneCount: 0.0,
                                                    displayName:
                                                        currentUserDisplayName,
                                                  ));
                                                  _model.newSessionRef =
                                                      FeedbackSessionRecord
                                                          .getDocumentFromData(
                                                              createFeedbackSessionRecordData(
                                                                routineRef: widget!
                                                                    .routineRef,
                                                                videoRef:
                                                                    selectedVideoRef,
                                                                sessionDate:
                                                                    getCurrentTimestamp,
                                                                createdBy:
                                                                    currentUserReference,
                                                                correctionCount: _model
                                                                    .tempCorrectionItems
                                                                    .length
                                                                    .toDouble(),
                                                                doneCount: 0.0,
                                                                displayName:
                                                                    currentUserDisplayName,
                                                              ),
                                                              feedbackSessionRecordReference);

                                                  await _model
                                                      .newSessionRef!.reference
                                                      .update({
                                                    ...mapToFirestore(
                                                      {
                                                        'totalCount': FieldValue
                                                            .increment(1),
                                                      },
                                                    ),
                                                  });
                                                  final createdItemRefs =
                                                      <DocumentReference>[];
                                                  for (int loop1Index = 0;
                                                      loop1Index <
                                                          _model
                                                              .tempCorrectionItems
                                                              .length;
                                                      loop1Index++) {
                                                    final currentLoop1Item =
                                                        _model.tempCorrectionItems[
                                                            loop1Index];

                                                    final itemRef =
                                                        CorrectionItemRecord
                                                            .collection
                                                            .doc();
                                                    await itemRef.set({
                                                      ...createCorrectionItemRecordData(
                                                        sessionRef: _model
                                                            .newSessionRef
                                                            ?.reference,
                                                        correctionText:
                                                            currentLoop1Item
                                                                .text,
                                                        isDone: false,
                                                        createdBy:
                                                            currentUserReference,
                                                        startMs:
                                                            _model.localStartMs,
                                                        endMs:
                                                            _model.localEndMs,
                                                        createdTime:
                                                            getCurrentTimestamp,
                                                        audioUrl:
                                                            createCorrectionSessionPageRoutinesRecord
                                                                .musicAudio,
                                                        noteType:
                                                            currentLoop1Item
                                                                .classNoteCS,
                                                      ),
                                                      ...mapToFirestore(
                                                        {
                                                          'targetUserRef':
                                                              currentLoop1Item
                                                                  .targetUserRefCS,
                                                          'taggedNames':
                                                              currentLoop1Item
                                                                  .taggedNameCS,
                                                        },
                                                      ),
                                                    });
                                                    createdItemRefs.add(itemRef);
                                                  }
                                                  await notifyCorrectionCreated(
                                                    sessionRef: _model
                                                        .newSessionRef!
                                                        .reference,
                                                    itemRefs: createdItemRefs,
                                                  );
                                                  FFAppState()
                                                      .deleteTaggedNameAS();
                                                  FFAppState().taggedNameAS =
                                                      [];

                                                  FFAppState()
                                                      .deleteTargetUserRefAS();
                                                  FFAppState().targetUserRefAS =
                                                      [];

                                                  FFAppState()
                                                      .selectedNoteTypeAS = '';
                                                  safeSetState(() {});

                                                  context.pushNamed(
                                                    ViewCorrectionItemsPageWidget
                                                        .routeName,
                                                    queryParameters: {
                                                      'sessionRef':
                                                          serializeParam(
                                                        _model.newSessionRef
                                                            ?.reference,
                                                        ParamType
                                                            .DocumentReference,
                                                      ),
                                                      'routineRef':
                                                          serializeParam(
                                                        widget!.routineRef,
                                                        ParamType
                                                            .DocumentReference,
                                                      ),
                                                      'audioUrl':
                                                          serializeParam(
                                                        createCorrectionSessionPageRoutinesRecord
                                                            .musicAudio,
                                                        ParamType.String,
                                                      ),
                                                    }.withoutNulls,
                                                  );

                                                  await Future.wait([
                                                    Future(() async {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Great job noting your corrections!',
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
                                                                  .success,
                                                        ),
                                                      );
                                                    }),
                                                    Future(() async {
                                                      HapticFeedback
                                                          .mediumImpact();
                                                    }),
                                                  ]);
                                                  _model.localStartMs = 0;
                                                  _model.localEndMs = 0;
                                                  safeSetState(() {});
                                                  if (valueOrDefault<bool>(
                                                      currentUserDocument
                                                          ?.isIndependent,
                                                      false)) {
                                                    triggerPushNotification(
                                                      notificationTitle:
                                                          'YOUR NEW CORRECTIONS',
                                                      notificationText:
                                                          'you just uploaded new corrections to ${createCorrectionSessionPageRoutinesRecord.routineName}- click here to review',
                                                      notificationSound:
                                                          'default',
                                                      userRefs: [
                                                        currentUserReference!
                                                      ],
                                                      initialPageName:
                                                          'RoutineDetailsPage',
                                                      parameterData: {
                                                        'routineRef':
                                                            createCorrectionSessionPageRoutinesRecord
                                                                .reference,
                                                      },
                                                    );
                                                  } else {
                                                    triggerPushNotification(
                                                      notificationTitle:
                                                          'YOUR NEW CORRECTIONS',
                                                      notificationText:
                                                          '${currentUserDisplayName}  uploaded new corrections to ${createCorrectionSessionPageRoutinesRecord.routineName}- click here to review',
                                                      notificationSound:
                                                          'default',
                                                      userRefs:
                                                          createCorrectionSessionPageRoutinesRecord
                                                              .invitedUsers
                                                              .toList(),
                                                      initialPageName:
                                                          'RoutineDetailsPage',
                                                      parameterData: {
                                                        'routineRef':
                                                            createCorrectionSessionPageRoutinesRecord
                                                                .reference,
                                                      },
                                                    );
                                                  }

                                                  safeSetState(() {});
                                                },
                                          text: 'Review corrections',
                                          options: FFButtonOptions(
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
                                                      fontSize: 14.0,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                            elevation: 0.0,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            disabledColor:
                                                FlutterFlowTheme.of(context)
                                                    .cTAs,
                                          ),
                                        ),
                                      ),
                                    ].divide(SizedBox(width: 8.0)),
                                  ),
                                ].divide(SizedBox(height: 5.0)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
