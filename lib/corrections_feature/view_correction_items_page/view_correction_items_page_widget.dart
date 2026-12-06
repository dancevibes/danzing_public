import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/components/routines_empty_state/routines_empty_state_widget.dart';
import '/components/global_list_controls/global_list_controls.dart';
import '/corrections_feature/add_correction_item/add_correction_item_widget.dart';
import '/corrections_feature/dancer_names/dancer_names_widget.dart';
import '/corrections_feature/edit_correction_item/edit_correction_item_widget.dart';
import '/corrections_feature/tag_dancers/tag_dancers_widget.dart';
import '/files_feature/music_widget/music_widget_widget.dart';
import '/files_feature/play_widget/play_widget_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'view_correction_items_page_model.dart';
export 'view_correction_items_page_model.dart';

class ViewCorrectionItemsPageWidget extends StatefulWidget {
  const ViewCorrectionItemsPageWidget({
    super.key,
    required this.sessionRef,
    required this.routineRef,
    required this.audioUrl,
  });

  final DocumentReference? sessionRef;
  final DocumentReference? routineRef;
  final String? audioUrl;

  static String routeName = 'ViewCorrectionItemsPage';
  static String routePath = '/viewCorrectionItemsPage';

  @override
  State<ViewCorrectionItemsPageWidget> createState() =>
      _ViewCorrectionItemsPageWidgetState();
}

class _ViewCorrectionItemsPageWidgetState
    extends State<ViewCorrectionItemsPageWidget> with TickerProviderStateMixin {
  late ViewCorrectionItemsPageModel _model;
  final _listSearchController = TextEditingController();
  GlobalListSort _listSort = GlobalListSort.latest;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ViewCorrectionItemsPageModel());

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
    return StreamBuilder<FeedbackSessionRecord>(
      stream: FeedbackSessionRecord.getDocument(widget!.sessionRef!),
      builder: (context, snapshot) {
        if (snapshot.hasError ||
            (snapshot.connectionState == ConnectionState.done &&
                !snapshot.hasData)) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(title: const Text('Corrections unavailable')),
            body: const Center(
              child: Text('These corrections are no longer available.'),
            ),
          );
        }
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

        final viewCorrectionItemsPageFeedbackSessionRecord = snapshot.data!;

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
                    padding:
                        EdgeInsetsDirectional.fromSTEB(12.0, 12.0, 0.0, 0.0),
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
                      FlutterFlowTheme.of(context).gradientPurple,
                      FlutterFlowTheme.of(context).gradientBase
                    ],
                    stops: [0.03, 0.97],
                    begin: AlignmentDirectional(-0.34, 1.0),
                    end: AlignmentDirectional(0.34, -1.0),
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Padding(
                  padding:
                      EdgeInsetsDirectional.fromSTEB(15.0, 0.0, 15.0, 10.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RichText(
                        textScaler: MediaQuery.of(context).textScaler,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: dateTimeFormat(
                                  "yMd",
                                  viewCorrectionItemsPageFeedbackSessionRecord
                                      .sessionDate!),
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
                              text: ' Corrections',
                              style: TextStyle(
                                color: FlutterFlowTheme.of(context).primary,
                              ),
                            )
                          ],
                          style:
                              FlutterFlowTheme.of(context).bodyMedium.override(
                                    fontFamily: 'Garet',
                                    fontSize: 24.0,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        textAlign: TextAlign.center,
                      ).animateOnPageLoad(
                          animationsMap['richTextOnPageLoadAnimation']!),
                      if (valueOrDefault(currentUserDocument?.userRole, '') !=
                          'parent')
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              0.0, 0.0, 10.0, 0.0),
                          child: AuthUserStreamWidget(
                            builder: (context) => FutureBuilder<RoutinesRecord>(
                              future: RoutinesRecord.getDocumentOnce(
                                  viewCorrectionItemsPageFeedbackSessionRecord
                                      .routineRef!),
                              builder: (context, snapshot) {
                                // Customize what your widget looks like when it's loading.
                                if (!snapshot.hasData) {
                                  return Center(
                                    child: LinearProgressIndicator(
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                    ),
                                  );
                                }

                                final rowRoutinesRecord = snapshot.data!;

                                return Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Builder(
                                      builder: (context) =>
                                          FlutterFlowIconButton(
                                        borderColor:
                                            FlutterFlowTheme.of(context)
                                                .secondary,
                                        borderRadius: 8.0,
                                        buttonSize: 30.0,
                                        icon: Icon(
                                          Icons.add,
                                          color: FlutterFlowTheme.of(context)
                                              .secondary,
                                          size: 15.0,
                                        ),
                                        onPressed: () async {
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
                                                      AddCorrectionItemWidget(
                                                    sessionRef:
                                                        widget!.sessionRef!,
                                                    routineR: rowRoutinesRecord,
                                                  ),
                                                ),
                                              );
                                            },
                                          );

                                          if (valueOrDefault<bool>(
                                              currentUserDocument
                                                  ?.isIndependent,
                                              false)) {
                                            if (rowRoutinesRecord
                                                .hasMusicAudio()) {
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
                                                                0.0, 0.0)
                                                            .resolve(
                                                                Directionality.of(
                                                                    context)),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        FocusScope.of(
                                                                dialogContext)
                                                            .unfocus();
                                                        FocusManager.instance
                                                            .primaryFocus
                                                            ?.unfocus();
                                                      },
                                                      child: MusicWidgetWidget(
                                                        startMs: 0,
                                                        endMs: 0,
                                                        musicPath:
                                                            rowRoutinesRecord
                                                                .musicPath,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                            }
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
                                                    child: MusicWidgetWidget(
                                                      startMs: 0,
                                                      endMs: 0,
                                                      musicPath:
                                                          rowRoutinesRecord
                                                              .musicPath,
                                                    ),
                                                  ),
                                                );
                                              },
                                            );

                                            triggerPushNotification(
                                              notificationTitle:
                                                  '🔥🔥NEW CORRECTION',
                                              notificationText:
                                                  'a new correction has been added to ${rowRoutinesRecord.routineName} - click here to check it out',
                                              notificationSound: 'default',
                                              userRefs: [currentUserReference!],
                                              initialPageName:
                                                  'ViewCorrectionItemsPage',
                                              parameterData: {
                                                'sessionRef':
                                                    viewCorrectionItemsPageFeedbackSessionRecord
                                                        .reference,
                                                'routineRef':
                                                    rowRoutinesRecord.reference,
                                                'audioUrl': widget!.audioUrl,
                                              },
                                            );
                                          } else {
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
                                                    child: TagDancersWidget(
                                                      routineRef:
                                                          viewCorrectionItemsPageFeedbackSessionRecord
                                                              .routineRef!,
                                                    ),
                                                  ),
                                                );
                                              },
                                            );

                                            if (rowRoutinesRecord
                                                .hasMusicAudio()) {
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
                                                                0.0, 0.0)
                                                            .resolve(
                                                                Directionality.of(
                                                                    context)),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        FocusScope.of(
                                                                dialogContext)
                                                            .unfocus();
                                                        FocusManager.instance
                                                            .primaryFocus
                                                            ?.unfocus();
                                                      },
                                                      child: MusicWidgetWidget(
                                                        startMs: 0,
                                                        endMs: 0,
                                                        musicPath:
                                                            rowRoutinesRecord
                                                                .musicPath,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                            }
                                            triggerPushNotification(
                                              notificationTitle:
                                                  '🔥🔥NEW CORRECTION',
                                              notificationText:
                                                  'a new correction has been added to ${rowRoutinesRecord.routineName} - click here to check it out',
                                              notificationSound: 'default',
                                              userRefs: rowRoutinesRecord
                                                  .invitedUsers
                                                  .toList(),
                                              initialPageName:
                                                  'ViewCorrectionItemsPage',
                                              parameterData: {
                                                'sessionRef':
                                                    viewCorrectionItemsPageFeedbackSessionRecord
                                                        .reference,
                                                'routineRef':
                                                    rowRoutinesRecord.reference,
                                                'audioUrl': widget!.audioUrl,
                                              },
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            12.0, 10.0, 12.0, 0.0),
                        child: Container(
                          width: double.infinity,
                          height: 650.0,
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
                              color: FlutterFlowTheme.of(context).secondary,
                              width: 3.0,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                4.0, 0.0, 0.0, 0.0),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0.0, 5.0, 0.0, 0.0),
                                    child: StreamBuilder<
                                        List<CorrectionItemRecord>>(
                                      stream: queryCorrectionItemRecord(
                                        queryBuilder: (correctionItemRecord) =>
                                            correctionItemRecord.where(
                                          'sessionRef',
                                          isEqualTo: widget!.sessionRef,
                                        ),
                                      ),
                                      builder: (context, snapshot) {
                                        // Customize what your widget looks like when it's loading.
                                        if (!snapshot.hasData) {
                                          return Container(
                                            width: 50.0,
                                            height: 50.0,
                                            child: LoadingOverlayWidget(),
                                          );
                                        }
                                        List<CorrectionItemRecord>
                                            listViewCorrectionItemRecordList =
                                            filterAndSortList(
                                          items: snapshot.data!,
                                          query: _listSearchController.text,
                                          searchableText: (item) =>
                                              '${item.correctionText} ${item.taggedNames.join(' ')}',
                                          date: (item) => item.createdTime,
                                          sort: _listSort,
                                        );
                                        if (listViewCorrectionItemRecordList
                                            .isEmpty) {
                                          return Center(
                                            child: Container(
                                              width: 500.0,
                                              height: 500.0,
                                              child: RoutinesEmptyStateWidget(),
                                            ),
                                          );
                                        }

                                        return Column(
                                          children: [
                                            GlobalListControls(
                                              controller: _listSearchController,
                                              sort: _listSort,
                                              hintText: 'Search corrections...',
                                              onQueryChanged: (_) =>
                                                  safeSetState(() {}),
                                              onSortChanged: (value) =>
                                                  safeSetState(
                                                      () => _listSort = value),
                                            ),
                                            ListView.separated(
                                              padding: EdgeInsets.zero,
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              itemCount:
                                                  listViewCorrectionItemRecordList
                                                      .length,
                                              separatorBuilder: (_, __) =>
                                                  SizedBox(height: 5.0),
                                              itemBuilder:
                                                  (context, listViewIndex) {
                                                final listViewCorrectionItemRecord =
                                                    listViewCorrectionItemRecordList[
                                                        listViewIndex];
                                                return Column(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        if (listViewCorrectionItemRecord
                                                                    .audioUrl !=
                                                                null &&
                                                            listViewCorrectionItemRecord
                                                                    .audioUrl !=
                                                                '')
                                                          Builder(
                                                            builder: (context) =>
                                                                FlutterFlowIconButton(
                                                              borderRadius: 8.0,
                                                              buttonSize: 30.0,
                                                              fillColor:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .primary,
                                                              icon: Icon(
                                                                Icons
                                                                    .play_arrow_rounded,
                                                                color: FlutterFlowTheme.of(
                                                                        context)
                                                                    .secondaryBackground,
                                                                size: 15.0,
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
                                                                            PlayWidgetWidget(
                                                                          startMs:
                                                                              listViewCorrectionItemRecord.startMs,
                                                                          endMs:
                                                                              listViewCorrectionItemRecord.endMs,
                                                                          audioUrl:
                                                                              listViewCorrectionItemRecord.audioUrl,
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
                                                                  0.0, 0.0),
                                                          child: Theme(
                                                            data: ThemeData(
                                                              checkboxTheme:
                                                                  CheckboxThemeData(
                                                                visualDensity:
                                                                    VisualDensity
                                                                        .compact,
                                                                materialTapTargetSize:
                                                                    MaterialTapTargetSize
                                                                        .shrinkWrap,
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              4.0),
                                                                ),
                                                              ),
                                                              unselectedWidgetColor:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .success,
                                                            ),
                                                            child: Checkbox(
                                                              value: _model
                                                                          .checkboxValueMap[
                                                                      listViewCorrectionItemRecord] ??=
                                                                  listViewCorrectionItemRecord
                                                                      .isDone,
                                                              onChanged:
                                                                  (newValue) async {
                                                                safeSetState(() =>
                                                                    _model.checkboxValueMap[
                                                                            listViewCorrectionItemRecord] =
                                                                        newValue!);
                                                                if (newValue!) {
                                                                  if (valueOrDefault(
                                                                          currentUserDocument
                                                                              ?.userRole,
                                                                          '') !=
                                                                      'parent') {
                                                                    await widget!
                                                                        .sessionRef!
                                                                        .update({
                                                                      ...mapToFirestore(
                                                                        {
                                                                          'doneCount':
                                                                              FieldValue.increment(1.0),
                                                                        },
                                                                      ),
                                                                    });

                                                                    await listViewCorrectionItemRecord
                                                                        .reference
                                                                        .update(
                                                                            createCorrectionItemRecordData(
                                                                      isDone:
                                                                          true,
                                                                    ));
                                                                    triggerPushNotification(
                                                                      notificationTitle:
                                                                          'Corrections completed',
                                                                      notificationText:
                                                                          '${currentUserDisplayName} have checked a correction item',
                                                                      notificationSound:
                                                                          'default',
                                                                      userRefs: [
                                                                        listViewCorrectionItemRecord
                                                                            .createdBy!
                                                                      ],
                                                                      initialPageName:
                                                                          'ViewCorrectionItemsPage',
                                                                      parameterData: {
                                                                        'sessionRef':
                                                                            widget!.sessionRef,
                                                                        'routineRef':
                                                                            widget!.routineRef,
                                                                        'audioUrl':
                                                                            widget!.audioUrl,
                                                                      },
                                                                    );
                                                                    ScaffoldMessenger.of(
                                                                            context)
                                                                        .showSnackBar(
                                                                      SnackBar(
                                                                        content:
                                                                            Text(
                                                                          'Correction marked as completed',
                                                                          style:
                                                                              TextStyle(
                                                                            color:
                                                                                FlutterFlowTheme.of(context).primaryText,
                                                                          ),
                                                                        ),
                                                                        duration:
                                                                            Duration(milliseconds: 4000),
                                                                        backgroundColor:
                                                                            FlutterFlowTheme.of(context)
                                                                                .success,
                                                                      ),
                                                                    );
                                                                  }
                                                                } else {
                                                                  if (valueOrDefault(
                                                                          currentUserDocument
                                                                              ?.userRole,
                                                                          '') !=
                                                                      'parent') {
                                                                    await viewCorrectionItemsPageFeedbackSessionRecord
                                                                        .reference
                                                                        .update({
                                                                      ...mapToFirestore(
                                                                        {
                                                                          'doneCount':
                                                                              FieldValue.increment(-(1.0)),
                                                                        },
                                                                      ),
                                                                    });

                                                                    await listViewCorrectionItemRecord
                                                                        .reference
                                                                        .update(
                                                                            createCorrectionItemRecordData(
                                                                      isDone:
                                                                          false,
                                                                    ));
                                                                    triggerPushNotification(
                                                                      notificationTitle:
                                                                          'Correction unchecked',
                                                                      notificationText:
                                                                          '${currentUserDisplayName} have unchecked a correction item',
                                                                      notificationSound:
                                                                          'default',
                                                                      userRefs: [
                                                                        listViewCorrectionItemRecord
                                                                            .createdBy!
                                                                      ],
                                                                      initialPageName:
                                                                          'ViewCorrectionItemsPage',
                                                                      parameterData: {
                                                                        'sessionRef':
                                                                            widget!.sessionRef,
                                                                        'routineRef':
                                                                            widget!.routineRef,
                                                                        'audioUrl':
                                                                            widget!.audioUrl,
                                                                      },
                                                                    );
                                                                    ScaffoldMessenger.of(
                                                                            context)
                                                                        .showSnackBar(
                                                                      SnackBar(
                                                                        content:
                                                                            Text(
                                                                          'Correction marked as uncompleted',
                                                                          style:
                                                                              TextStyle(
                                                                            color:
                                                                                FlutterFlowTheme.of(context).primaryText,
                                                                          ),
                                                                        ),
                                                                        duration:
                                                                            Duration(milliseconds: 4000),
                                                                        backgroundColor:
                                                                            FlutterFlowTheme.of(context)
                                                                                .success,
                                                                      ),
                                                                    );
                                                                  }
                                                                }
                                                              },
                                                              side: (FlutterFlowTheme.of(
                                                                              context)
                                                                          .success !=
                                                                      null)
                                                                  ? BorderSide(
                                                                      width: 2,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .success!,
                                                                    )
                                                                  : null,
                                                              activeColor:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .success,
                                                              checkColor:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryBackground,
                                                            ),
                                                          ),
                                                        ),
                                                        Align(
                                                          alignment:
                                                              AlignmentDirectional(
                                                                  0.0, 0.0),
                                                          child: Container(
                                                            width: 180.0,
                                                            height: 50.0,
                                                            decoration:
                                                                BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12.0),
                                                              border:
                                                                  Border.all(
                                                                color: () {
                                                                  if (listViewCorrectionItemRecord
                                                                          .noteType ==
                                                                      'drill') {
                                                                    return FlutterFlowTheme.of(
                                                                            context)
                                                                        .drill;
                                                                  } else if (listViewCorrectionItemRecord
                                                                          .noteType ==
                                                                      'mindset') {
                                                                    return FlutterFlowTheme.of(
                                                                            context)
                                                                        .mindset;
                                                                  } else if (listViewCorrectionItemRecord
                                                                          .noteType ==
                                                                      'idea') {
                                                                    return FlutterFlowTheme.of(
                                                                            context)
                                                                        .idea;
                                                                  } else {
                                                                    return FlutterFlowTheme.of(
                                                                            context)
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
                                                                if (listViewCorrectionItemRecord
                                                                        .noteType ==
                                                                    'drill')
                                                                  Icon(
                                                                    Icons
                                                                        .fitness_center_rounded,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .drill,
                                                                    size: 24.0,
                                                                  ),
                                                                if (listViewCorrectionItemRecord
                                                                        .noteType ==
                                                                    'mindset')
                                                                  Icon(
                                                                    Icons
                                                                        .note_add_rounded,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .mindset,
                                                                    size: 24.0,
                                                                  ),
                                                                if (listViewCorrectionItemRecord
                                                                        .noteType ==
                                                                    'idea')
                                                                  Icon(
                                                                    Icons
                                                                        .lightbulb_rounded,
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .idea,
                                                                    size: 24.0,
                                                                  ),
                                                                Builder(
                                                                  builder:
                                                                      (context) =>
                                                                          InkWell(
                                                                    splashColor:
                                                                        Colors
                                                                            .transparent,
                                                                    focusColor:
                                                                        Colors
                                                                            .transparent,
                                                                    hoverColor:
                                                                        Colors
                                                                            .transparent,
                                                                    highlightColor:
                                                                        Colors
                                                                            .transparent,
                                                                    onLongPress:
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
                                                                                Colors.transparent,
                                                                            alignment:
                                                                                AlignmentDirectional(0.0, 0.0).resolve(Directionality.of(context)),
                                                                            child:
                                                                                GestureDetector(
                                                                              onTap: () {
                                                                                FocusScope.of(dialogContext).unfocus();
                                                                                FocusManager.instance.primaryFocus?.unfocus();
                                                                              },
                                                                              child: EditCorrectionItemWidget(
                                                                                correctionText: listViewCorrectionItemRecord.correctionText,
                                                                                sessionRef: viewCorrectionItemsPageFeedbackSessionRecord.reference,
                                                                                correctionItems: listViewCorrectionItemRecord.reference,
                                                                                noteType: listViewCorrectionItemRecord.noteType,
                                                                              ),
                                                                            ),
                                                                          );
                                                                        },
                                                                      );
                                                                    },
                                                                    child:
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
                                                                        text: listViewCorrectionItemRecord
                                                                            .correctionText,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        if (valueOrDefault(
                                                                currentUserDocument
                                                                    ?.userRole,
                                                                '') !=
                                                            'parent')
                                                          Align(
                                                            alignment:
                                                                AlignmentDirectional(
                                                                    1.0, 1.0),
                                                            child:
                                                                AuthUserStreamWidget(
                                                              builder: (context) =>
                                                                  FlutterFlowIconButton(
                                                                borderColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .error,
                                                                borderRadius:
                                                                    8.0,
                                                                buttonSize:
                                                                    30.0,
                                                                fillColor: FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
                                                                icon: Icon(
                                                                  Icons
                                                                      .delete_forever,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .error,
                                                                  size: 15.0,
                                                                ),
                                                                onPressed:
                                                                    () async {
                                                                  if (valueOrDefault(
                                                                          currentUserDocument
                                                                              ?.userRole,
                                                                          '') !=
                                                                      'parent') {
                                                                    var confirmDialogResponse =
                                                                        await showDialog<bool>(
                                                                              context: context,
                                                                              builder: (alertDialogContext) {
                                                                                return AlertDialog(
                                                                                  content: Text('Are you sure you want to delete this correction?'),
                                                                                  actions: [
                                                                                    TextButton(
                                                                                      onPressed: () => Navigator.pop(alertDialogContext, false),
                                                                                      child: Text('No'),
                                                                                    ),
                                                                                    TextButton(
                                                                                      onPressed: () => Navigator.pop(alertDialogContext, true),
                                                                                      child: Text('Yes'),
                                                                                    ),
                                                                                  ],
                                                                                );
                                                                              },
                                                                            ) ??
                                                                            false;
                                                                    if (confirmDialogResponse) {
                                                                      await listViewCorrectionItemRecord
                                                                          .reference
                                                                          .delete();
                                                                      if (viewCorrectionItemsPageFeedbackSessionRecord
                                                                              .correctionCount ==
                                                                          1.0) {
                                                                        await listViewCorrectionItemRecord
                                                                            .sessionRef!
                                                                            .delete();

                                                                        context
                                                                            .pushNamed(
                                                                          RoutineDetailsPageWidget
                                                                              .routeName,
                                                                          queryParameters:
                                                                              {
                                                                            'routineRef':
                                                                                serializeParam(
                                                                              widget!.routineRef,
                                                                              ParamType.DocumentReference,
                                                                            ),
                                                                          }.withoutNulls,
                                                                        );
                                                                      }

                                                                      await widget!
                                                                          .sessionRef!
                                                                          .update({
                                                                        ...mapToFirestore(
                                                                          {
                                                                            'correctionCount':
                                                                                FieldValue.increment(-(1.0)),
                                                                          },
                                                                        ),
                                                                      });
                                                                    }
                                                                    if (viewCorrectionItemsPageFeedbackSessionRecord
                                                                            .correctionCount ==
                                                                        1.0) {
                                                                      await listViewCorrectionItemRecord
                                                                          .sessionRef!
                                                                          .delete();

                                                                      context
                                                                          .pushNamed(
                                                                        RoutineDetailsPageWidget
                                                                            .routeName,
                                                                        queryParameters:
                                                                            {
                                                                          'routineRef':
                                                                              serializeParam(
                                                                            widget!.routineRef,
                                                                            ParamType.DocumentReference,
                                                                          ),
                                                                        }.withoutNulls,
                                                                      );
                                                                    }
                                                                  }
                                                                },
                                                              ),
                                                            ),
                                                          ),
                                                      ].addToEnd(
                                                          SizedBox(width: 5.0)),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  0.0,
                                                                  0.0,
                                                                  10.0,
                                                                  0.0),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          if (listViewCorrectionItemRecord
                                                              .taggedNames
                                                              .isNotEmpty)
                                                            Align(
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                      1.0, 0.0),
                                                              child:
                                                                  DancerNamesWidget(
                                                                key: Key(
                                                                    'Key9ym_${listViewIndex}_of_${listViewCorrectionItemRecordList.length}'),
                                                                dancerNames:
                                                                    listViewCorrectionItemRecord
                                                                        .taggedNames,
                                                              ),
                                                            ),
                                                          SizedBox(
                                                            width: 300.0,
                                                            child: Divider(
                                                              thickness: 1.0,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primaryText,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ],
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
