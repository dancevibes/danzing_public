import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/corrections_empty_state/corrections_empty_state_widget.dart';
import '/components/global_list_controls/global_list_controls.dart';
import '/diaries/edit_notes/edit_notes_widget.dart';
import '/diaries/edit_recording_name/edit_recording_name_widget.dart';
import '/diaries/note_picker/note_picker_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/audio_features.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'diaries_home_model.dart';
export 'diaries_home_model.dart';

/// Build a home screen displaying a large header image, motivational heading,
/// and a vertically scrolling list of notes.
///
/// Each note appears as a rounded card with a randomly assigned blue or
/// purple background, title, and date. Include a floating "+" button to
/// create a new note and tap-to-open navigation.
class DiariesHomeWidget extends StatefulWidget {
  const DiariesHomeWidget({super.key});

  static String routeName = 'DiariesHome';
  static String routePath = '/diariesHome';

  @override
  State<DiariesHomeWidget> createState() => _DiariesHomeWidgetState();
}

class _DiariesHomeWidgetState extends State<DiariesHomeWidget> {
  late DiariesHomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final _listSearchController = TextEditingController();
  GlobalListSort _listSort = GlobalListSort.latest;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DiariesHomeModel());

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
          backgroundColor: FlutterFlowTheme.of(context).primary,
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(12.0, 12.0, 0.0, 0.0),
                child: FlutterFlowIconButton(
                  borderRadius: 8.0,
                  buttonSize: 40.0,
                  fillColor: Color(0x1E1800AD),
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    color: FlutterFlowTheme.of(context).primary,
                    size: 24.0,
                  ),
                  onPressed: () async {
                    context.safePop();
                  },
                ),
              ),
            ],
          ),
          actions: [],
          centerTitle: false,
          elevation: 2.0,
        ),
        body: Stack(
          alignment: AlignmentDirectional(-1.0, -1.0),
          children: [
            Container(
              width: MediaQuery.sizeOf(context).width,
              height: MediaQuery.sizeOf(context).height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    FlutterFlowTheme.of(context).softblue,
                    FlutterFlowTheme.of(context).anotherblue,
                    FlutterFlowTheme.of(context).calmblue,
                    FlutterFlowTheme.of(context).gentlelavendar,
                    FlutterFlowTheme.of(context).finish
                  ],
                  stops: [0.0, 0.28, 0.58, 0.82, 1.0],
                  begin: AlignmentDirectional(-0.64, 1.0),
                  end: AlignmentDirectional(0.64, -1.0),
                ),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(20.0, 0.0, 20.0, 0.0),
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 110.0,
                        child: Stack(
                          alignment: AlignmentDirectional(-1.0, 0.0),
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.asset(
                                'assets/images/diaries.png',
                                width: 500.0,
                                height: 100.0,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional(-1.0, 0.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .labelLarge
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
                                              text: '\'s',
                                              style: TextStyle(),
                                            )
                                          ],
                                          style: FlutterFlowTheme.of(context)
                                              .labelLarge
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
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: AlignmentDirectional(-1.0, 0.0),
                                    child: Text(
                                      'Diary',
                                      style: FlutterFlowTheme.of(context)
                                          .labelLarge
                                          .override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            fontSize: 24.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ].divide(SizedBox(height: 4.0)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Builder(
                            builder: (context) => FlutterFlowIconButton(
                              borderRadius: 8.0,
                              buttonSize: 40.0,
                              fillColor: FlutterFlowTheme.of(context).primary,
                              icon: Icon(
                                Icons.assignment_add,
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
                                      alignment: AlignmentDirectional(0.0, 0.0)
                                          .resolve(Directionality.of(context)),
                                      child: GestureDetector(
                                        onTap: () {
                                          FocusScope.of(dialogContext)
                                              .unfocus();
                                          FocusManager.instance.primaryFocus
                                              ?.unfocus();
                                        },
                                        child: NotePickerWidget(),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                FlutterFlowDropDown<String>(
                                  controller: _model.dropDownValueController ??=
                                      FormFieldController<String>(
                                    _model.dropDownValue ??= 'notes',
                                  ),
                                  options: List<String>.from(
                                    audioFeaturesEnabled
                                        ? ['notes', 'recordings']
                                        : ['notes'],
                                  ),
                                  optionLabels: audioFeaturesEnabled
                                      ? ['Notes', 'Recordings']
                                      : ['Notes'],
                                  onChanged: (val) => safeSetState(
                                      () => _model.dropDownValue = val),
                                  width: 230.0,
                                  height: 40.0,
                                  textStyle: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        letterSpacing: 0.0,
                                      ),
                                  hintText: 'Sort through your notes',
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                    size: 24.0,
                                  ),
                                  fillColor:
                                      FlutterFlowTheme.of(context).tertiary,
                                  elevation: 5.0,
                                  borderColor: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  borderWidth: 2.0,
                                  borderRadius: 12.0,
                                  margin: EdgeInsetsDirectional.fromSTEB(
                                      12.0, 0.0, 12.0, 0.0),
                                  hidesUnderline: true,
                                  isOverButton: false,
                                  isSearchable: false,
                                  isMultiSelect: false,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_model.dropDownValue == 'notes')
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              0.0, 0.0, 0.0, 10.0),
                          child: StreamBuilder<List<NotesRecord>>(
                            stream: queryNotesRecord(
                              queryBuilder: (notesRecord) => notesRecord
                                  .where(
                                    'userRef',
                                    isEqualTo: currentUserReference,
                                  )
                                  .orderBy('createdAt', descending: true),
                            ),
                            builder: (context, snapshot) {
                              // Customize what your widget looks like when it's loading.
                              if (!snapshot.hasData) {
                                return CorrectionsEmptyStateWidget();
                              }
                              List<NotesRecord> columnNotesRecordList =
                                  filterAndSortList(
                                items: snapshot.data!.where((note) =>
                                    note.audioTitle == null ||
                                    note.audioTitle == ''),
                                query: _listSearchController.text,
                                searchableText: (note) => note.title,
                                date: (note) => note.updatedAt ?? note.createdAt,
                                sort: _listSort,
                              );

                              return Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  GlobalListControls(
                                    controller: _listSearchController,
                                    sort: _listSort,
                                    hintText: 'Search notes...',
                                    onQueryChanged: (_) => safeSetState(() {}),
                                    onSortChanged: (value) =>
                                        safeSetState(() => _listSort = value),
                                  ),
                                  ...List.generate(columnNotesRecordList.length,
                                      (columnIndex) {
                                    final columnNotesRecord =
                                        columnNotesRecordList[columnIndex];
                                    return Visibility(
                                      visible: columnNotesRecord.audioTitle ==
                                              null ||
                                          columnNotesRecord.audioTitle == '',
                                      child: Builder(
                                        builder: (context) => InkWell(
                                          splashColor: Colors.transparent,
                                          focusColor: Colors.transparent,
                                          hoverColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          onTap: () async {
                                            context.pushNamed(
                                              ViewNotesWidget.routeName,
                                              queryParameters: {
                                                'noteRef': serializeParam(
                                                  columnNotesRecord,
                                                  ParamType.Document,
                                                ),
                                              }.withoutNulls,
                                              extra: <String, dynamic>{
                                                'noteRef': columnNotesRecord,
                                              },
                                            );
                                          },
                                          onLongPress: () async {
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
                                                    child: EditNotesWidget(
                                                      noteRef:
                                                          columnNotesRecord,
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                          child: Container(
                                            width: 500.0,
                                            height: 100.0,
                                            decoration: BoxDecoration(
                                              color: columnNotesRecord.tone,
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(10.0, 10.0,
                                                          10.0, 0.0),
                                                  child: SingleChildScrollView(
                                                    scrollDirection:
                                                        Axis.horizontal,
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          columnNotesRecord
                                                              .title,
                                                          style: FlutterFlowTheme
                                                                  .of(context)
                                                              .bodyMedium
                                                              .override(
                                                                fontFamily:
                                                                    'Garet',
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .secondaryBackground,
                                                                fontSize: 18.0,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                        ),
                                                        Icon(
                                                          Icons
                                                              .content_paste_rounded,
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          size: 30.0,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  dateTimeFormat(
                                                      "yMd",
                                                      columnNotesRecord
                                                          .createdAt!),
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily: 'Garet',
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        fontSize: 14.0,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).divide(
                                    SizedBox(height: 5.0),
                                    filterFn: (columnIndex) {
                                      final columnNotesRecord =
                                          columnNotesRecordList[columnIndex];
                                      return columnNotesRecord.audioTitle ==
                                              null ||
                                          columnNotesRecord.audioTitle == '';
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      if (_model.dropDownValue == 'recordings')
                        StreamBuilder<List<NotesRecord>>(
                          stream: queryNotesRecord(
                            queryBuilder: (notesRecord) => notesRecord
                                .where(
                                  'userRef',
                                  isEqualTo: currentUserReference,
                                )
                                .orderBy('createdAt', descending: true),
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
                            List<NotesRecord> columnNotesRecordList =
                                filterAndSortList(
                              items: snapshot.data!.where((note) =>
                                  note.audioTitle != null &&
                                  note.audioTitle != ''),
                              query: _listSearchController.text,
                              searchableText: (note) => note.audioTitle,
                              date: (note) => note.updatedAt ?? note.createdAt,
                              sort: _listSort,
                            );

                            return Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                GlobalListControls(
                                  controller: _listSearchController,
                                  sort: _listSort,
                                  hintText: 'Search recordings...',
                                  onQueryChanged: (_) => safeSetState(() {}),
                                  onSortChanged: (value) =>
                                      safeSetState(() => _listSort = value),
                                ),
                                ...List.generate(columnNotesRecordList.length,
                                    (columnIndex) {
                                  final columnNotesRecord =
                                      columnNotesRecordList[columnIndex];
                                  return Visibility(
                                    visible:
                                        columnNotesRecord.audioTitle != null &&
                                            columnNotesRecord.audioTitle != '',
                                    child: Builder(
                                      builder: (context) => InkWell(
                                        splashColor: Colors.transparent,
                                        focusColor: Colors.transparent,
                                        hoverColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                        onTap: () async {
                                          context.pushNamed(
                                            RecordingPlayerWidget.routeName,
                                            queryParameters: {
                                              'noteRef': serializeParam(
                                                columnNotesRecord,
                                                ParamType.Document,
                                              ),
                                              'notesRef': serializeParam(
                                                columnNotesRecord.reference,
                                                ParamType.DocumentReference,
                                              ),
                                            }.withoutNulls,
                                            extra: <String, dynamic>{
                                              'noteRef': columnNotesRecord,
                                            },
                                          );
                                        },
                                        onLongPress: () async {
                                          await showDialog(
                                            context: context,
                                            builder: (dialogContext) {
                                              return Dialog(
                                                elevation: 0,
                                                insetPadding: EdgeInsets.zero,
                                                backgroundColor:
                                                    Colors.transparent,
                                                alignment: AlignmentDirectional(
                                                        0.0, 0.0)
                                                    .resolve(Directionality.of(
                                                        context)),
                                                child: GestureDetector(
                                                  onTap: () {
                                                    FocusScope.of(dialogContext)
                                                        .unfocus();
                                                    FocusManager
                                                        .instance.primaryFocus
                                                        ?.unfocus();
                                                  },
                                                  child:
                                                      EditRecordingNameWidget(
                                                    noteRef: columnNotesRecord,
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                        child: Container(
                                          width: 500.0,
                                          height: 100.0,
                                          decoration: BoxDecoration(
                                            color: columnNotesRecord.tone,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        10.0, 10.0, 10.0, 0.0),
                                                child: SingleChildScrollView(
                                                  scrollDirection:
                                                      Axis.horizontal,
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        columnNotesRecord
                                                            .audioTitle,
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Garet',
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .secondaryBackground,
                                                                  fontSize:
                                                                      18.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                      ),
                                                      Icon(
                                                        Icons.mic_rounded,
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        size: 30.0,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                dateTimeFormat(
                                                    "yMd",
                                                    columnNotesRecord
                                                        .createdAt!),
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).divide(
                                  SizedBox(height: 5.0),
                                  filterFn: (columnIndex) {
                                    final columnNotesRecord =
                                        columnNotesRecordList[columnIndex];
                                    return columnNotesRecord.audioTitle !=
                                            null &&
                                        columnNotesRecord.audioTitle != '';
                                  },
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
          ],
        ),
      ),
    );
  }
}
