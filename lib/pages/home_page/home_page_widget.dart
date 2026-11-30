import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/calendar/event_tile/event_tile_widget.dart';
import '/components/cal_empty_state/cal_empty_state_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'home_page_data.dart';
import '/pages/settings_wheel/settings_wheel_widget.dart';
import 'dart:async';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/random_data_util.dart' as random_data;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'home_page_model.dart';
export 'home_page_model.dart';

class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  static String routeName = 'HomePage';
  static String routePath = '/homePage';

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget>
    with TickerProviderStateMixin {
  late HomePageModel _model;
  bool? _compModeOverride;
  bool _isSavingCompMode = false;
  Future<PerformanceQuote>? _performanceQuoteFuture;
  Future<FilesRecord?>? _latestFileFuture;
  Future<FeedbackSessionRecord?>? _latestCorrectionFuture;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  bool get _isCompMode =>
      _compModeOverride ?? currentUserDocument?.isCompMode ?? false;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => HomePageModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      unawaited(
        () async {
          await actions.checkPendingQuickAction(
            context,
          );
        }(),
      );
      FFAppState().currentQuote = functions.getRandomDanceQuote()!;
      FFAppState().currentAppIndex = random_data.randomInteger(0, 5);
      FFAppState().directorTip = functions.getRandomDanceDirectorTip()!;
      FFAppState().teacherTip = functions.getRandomDanceTeacherTip()!;
      FFAppState().parentTip = functions.getRandomParentTip()!;
      safeSetState(() {});
      _model.userdetails =
          await UsersRecord.getDocumentOnce(currentUserReference!);
      if (!mounted) return;
      if (_model.userdetails?.isCompMode == true) {
        _performanceQuoteFuture = loadRandomCompQuote();
      }
      final userRef = currentUserReference;
      if (userRef != null) {
        final isAdmin = _model.userdetails?.isAdmin ?? false;
        final canReadTeamRoutines =
            isAdmin || _model.userdetails?.userRole == 'admin';
        _latestFileFuture = loadLatestHomeFile(
          userRef: userRef,
          isAdmin: isAdmin,
          teamRef: _model.userdetails?.teamRef,
        );
        _latestCorrectionFuture = loadLatestAccessibleCorrection(
          userRef: userRef,
          isAdmin: canReadTeamRoutines,
          teamRef: _model.userdetails?.teamRef,
        );
        safeSetState(() {});
      }
      if ((_model.userdetails?.displayName == 'New Member') ||
          currentUserDisplayName.isEmpty) {
        if (!mounted) return;
        context.pushNamed(TeamSetupPageWidget.routeName);
      }
    });

    animationsMap.addAll({
      'richTextOnPageLoadAnimation1': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOutQuint,
            delay: 0.0.ms,
            duration: 1500.0.ms,
            color: FlutterFlowTheme.of(context).primary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation2': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation3': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation4': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation5': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 1490.0.ms,
            color: FlutterFlowTheme.of(context).tertiary,
            angle: 0.524,
          ),
        ],
      ),
      'richTextOnPageLoadAnimation6': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ShimmerEffect(
            curve: Curves.easeInOutQuint,
            delay: 0.0.ms,
            duration: 1500.0.ms,
            color: FlutterFlowTheme.of(context).primary,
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

  Future<void> _updateCompMode(bool enabled) async {
    if (_isSavingCompMode) return;
    final userRef = currentUserReference;
    if (userRef == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update Comp Mode right now.')),
      );
      return;
    }

    final previousValue = _isCompMode;
    setState(() {
      _isSavingCompMode = true;
      _compModeOverride = enabled;
      if (enabled) {
        _performanceQuoteFuture = loadRandomCompQuote();
      }
    });

    try {
      await saveCompModePreference(userRef: userRef, enabled: enabled);
      if (mounted) {
        setState(() => _compModeOverride = null);
      }
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() => _compModeOverride = previousValue);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Comp Mode could not be saved: ${error.message ?? error.code}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingCompMode = false);
      }
    }
  }

  void _refreshStandardQuote() {
    if (valueOrDefault<bool>(currentUserDocument?.isIndependent, false) ||
        valueOrDefault(currentUserDocument?.userRole, '') == 'dancer') {
      FFAppState().currentQuote = chooseDifferentDanceQuote(
        previousQuote: FFAppState().currentQuote,
        generateQuote: functions.getRandomDanceQuote,
      );
      safeSetState(() {});
    } else if (valueOrDefault(currentUserDocument?.userRole, '') ==
        'teacher') {
      FFAppState().teacherTip = functions.getRandomDanceTeacherTip()!;
      safeSetState(() {});
    } else if (valueOrDefault(currentUserDocument?.userRole, '') == 'parent') {
      FFAppState().parentTip = functions.getRandomParentTip()!;
      safeSetState(() {});
    } else if (valueOrDefault<bool>(currentUserDocument?.isAdmin, false)) {
      FFAppState().directorTip = functions.getRandomDanceDirectorTip()!;
      safeSetState(() {});
    }
  }

  Widget _buildQuoteRefreshButton({required VoidCallback? onPressed}) => Align(
        alignment: AlignmentDirectional(0.94, 0.79),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(0, 100, 0, 0),
          child: Semantics(
            button: true,
            label: 'Refresh quote',
            child: FlutterFlowIconButton(
              borderColor: FlutterFlowTheme.of(context).primaryBackground,
              borderRadius: 8,
              buttonSize: 44,
              fillColor: FlutterFlowTheme.of(context).secondary,
              icon: Icon(
                Icons.refresh,
                color: FlutterFlowTheme.of(context).primaryBackground,
                size: 20,
              ),
              onPressed: onPressed,
            ),
          ),
        ),
      );

  Widget _buildSectionHeading(String title) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 2),
          child: Text(
            title,
            style: FlutterFlowTheme.of(context).titleSmall.override(
                  fontFamily: 'Garet',
                  color: FlutterFlowTheme.of(context).secondary,
                  fontSize: 14,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      );

  Widget _buildEmptyHomeTile(String message) => Container(
        height: 72,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).secondaryBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: FlutterFlowTheme.of(context).tertiary),
        ),
        child: Text(
          message,
          style: FlutterFlowTheme.of(context).bodyMedium.override(
                fontFamily: 'Garet',
                color: FlutterFlowTheme.of(context).secondaryText,
                fontSize: 13,
              ),
        ),
      );

  Widget _buildHomeActivityTile({
    required IconData icon,
    required Color accent,
    required String title,
    required String routineName,
    required String date,
    VoidCallback? onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 82),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 9),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(color: accent, width: 4),
              top: BorderSide(color: FlutterFlowTheme.of(context).tertiary),
              right: BorderSide(color: FlutterFlowTheme.of(context).tertiary),
              bottom: BorderSide(color: FlutterFlowTheme.of(context).tertiary),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: accent, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                            fontFamily: 'Garet',
                            color: FlutterFlowTheme.of(context).primaryText,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      routineName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily: 'Garet',
                            color: FlutterFlowTheme.of(context).secondaryText,
                            fontSize: 12,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: FlutterFlowTheme.of(context).labelSmall.override(
                            fontFamily: 'Garet',
                            color: FlutterFlowTheme.of(context).secondaryText,
                            fontSize: 10,
                          ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  size: 20,
                ),
            ],
          ),
        ),
      );

  Future<void> _openHomeFile(FilesRecord file) async {
    final isVideo = file.hasVideoUrl();
    await context.pushNamed(
      isVideo
          ? VideoPlayerPageWidget.routeName
          : AudioPlayerPageWidget.routeName,
      queryParameters: {
        'routineRef': serializeParam(
          file.routineRef,
          ParamType.DocumentReference,
        ),
        if (isVideo) ...{
          'videoURL': serializeParam(file.videoUrl, ParamType.String),
          'videoName': serializeParam(file.fileName, ParamType.String),
        } else ...{
          'audioURL': serializeParam(file.audioUrl, ParamType.String),
          'audioName': serializeParam(file.fileName, ParamType.String),
        },
        'fileRef': serializeParam(file.reference, ParamType.DocumentReference),
      }.withoutNulls,
    );
  }

  Widget _buildLatestFileSection() {
    final future = _latestFileFuture;
    if (future == null) return _buildEmptyHomeTile('No recent file yet.');

    return FutureBuilder<FilesRecord?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildEmptyHomeTile('Unable to load the latest file.');
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final file = snapshot.data;
        if (file == null) return _buildEmptyHomeTile('No recent file yet.');

        final date = file.createdAt == null
            ? 'Date unavailable'
            : dateTimeFormat('yMd', file.createdAt);
        final fileAccent = file.fileType == 'mark'
            ? FlutterFlowTheme.of(context).mark
            : file.fileType == 'walkthrough'
                ? FlutterFlowTheme.of(context).walkthrough
                : FlutterFlowTheme.of(context).tertiary;
        final routineRef = file.routineRef;
        if (routineRef == null) {
          return _buildHomeActivityTile(
            icon: file.hasVideoUrl()
                ? Icons.videocam_rounded
                : Icons.graphic_eq_rounded,
            accent: fileAccent,
            title: file.fileName,
            routineName: 'Routine unavailable',
            date: date,
            onTap: () => _openHomeFile(file),
          );
        }

        return StreamBuilder<RoutinesRecord>(
          stream: RoutinesRecord.getDocument(routineRef),
          builder: (context, routineSnapshot) {
            if (routineSnapshot.hasError) {
              return _buildHomeActivityTile(
                icon: file.hasVideoUrl()
                    ? Icons.videocam_rounded
                    : Icons.graphic_eq_rounded,
                accent: fileAccent,
                title: file.fileName,
                routineName: 'Routine details unavailable',
                date: date,
                onTap: () => _openHomeFile(file),
              );
            }
            if (!routineSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return _buildHomeActivityTile(
              icon: file.hasVideoUrl()
                  ? Icons.videocam_rounded
                  : Icons.graphic_eq_rounded,
              accent: fileAccent,
              title: file.fileName,
              routineName: routineSnapshot.data!.routineName,
              date: date,
              onTap: () => _openHomeFile(file),
            );
          },
        );
      },
    );
  }

  Widget _buildLatestCorrectionSection() {
    final future = _latestCorrectionFuture;
    if (future == null) {
      return _buildEmptyHomeTile('No recent corrections yet.');
    }

    return FutureBuilder<FeedbackSessionRecord?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildEmptyHomeTile('Unable to load recent corrections.');
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final session = snapshot.data;
        if (session == null || session.routineRef == null) {
          return _buildEmptyHomeTile('No recent corrections yet.');
        }

        return StreamBuilder<RoutinesRecord>(
          stream: RoutinesRecord.getDocument(session.routineRef!),
          builder: (context, routineSnapshot) {
            if (routineSnapshot.hasError) {
              return _buildEmptyHomeTile(
                'Unable to load the routine for these corrections.',
              );
            }
            if (!routineSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final routine = routineSnapshot.data!;
            return _buildHomeActivityTile(
              icon: Icons.fact_check_rounded,
              accent: routine.color ?? FlutterFlowTheme.of(context).primary,
              title: 'Corrections',
              routineName: routine.routineName,
              date: session.sessionDate == null
                  ? 'Date unavailable'
                  : dateTimeFormat('yMd', session.sessionDate),
              onTap: () {
                context.pushNamed(
                  ViewCorrectionItemsPageWidget.routeName,
                  queryParameters: {
                    'sessionRef': serializeParam(
                      session.reference,
                      ParamType.DocumentReference,
                    ),
                    'routineRef': serializeParam(
                      session.routineRef,
                      ParamType.DocumentReference,
                    ),
                    'audioUrl': serializeParam(
                      routine.musicAudio,
                      ParamType.String,
                    ),
                  }.withoutNulls,
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          top: true,
          child: Stack(
            children: [
              Align(
                alignment: AlignmentDirectional(0.0, -1.0),
                child: AuthUserStreamWidget(
                  builder: (context) => Container(
                    width: MediaQuery.sizeOf(context).width,
                    height: MediaQuery.sizeOf(context).height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          valueOrDefault<Color>(
                            () {
                              if (valueOrDefault(
                                      currentUserDocument?.userRole, '') ==
                                  'teacher') {
                                return Color(0xFFD4E5FE);
                              } else if (valueOrDefault(
                                      currentUserDocument?.userRole, '') ==
                                  'parent') {
                                return Color(0xFFD1F4E0);
                              } else if (valueOrDefault<bool>(
                                  currentUserDocument?.isAdmin, false)) {
                                return Color(0xFFCDEDF3);
                              } else {
                                return FlutterFlowTheme.of(context)
                                    .gradientPurple;
                              }
                            }(),
                            FlutterFlowTheme.of(context).gradientPurple,
                          ),
                          FlutterFlowTheme.of(context).gradientBase
                        ],
                        stops: [0.03, 0.97],
                        begin: AlignmentDirectional(-0.34, 1.0),
                        end: AlignmentDirectional(0.34, -1.0),
                      ),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                          16.0, 16.0, 16.0, 12.0),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  0.0, 0.0, 0.0, 10.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0.0, 0.0, 0.0, 12.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Semantics(
                                          label: 'Competition Mode',
                                          toggled: _isCompMode,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'COMP MODE',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .labelSmall
                                                    .override(
                                                      fontFamily: 'Garet',
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      fontSize: 10.0,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              Switch.adaptive(
                                                value: _isCompMode,
                                                activeTrackColor:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                                onChanged: _isSavingCompMode
                                                    ? null
                                                    : (value) async {
                                                        await _updateCompMode(
                                                          value,
                                                        );
                                                      },
                                              ),
                                            ],
                                          ),
                                        ),
                                        Builder(
                                          builder: (context) => InkWell(
                                            splashColor: Colors.transparent,
                                            focusColor: Colors.transparent,
                                            hoverColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            onTap: () async {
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
                                                      child:
                                                          SettingsWheelWidget(),
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                              child: Image.network(
                                                valueOrDefault<String>(
                                                  currentUserPhoto,
                                                  'https://images.unsplash.com/photo-1547153760-18fc86324498?ixid=M3w4MjcwNjd8MHwxfHNlYXJjaHwxfHxkYW5jZXJ8ZW58MHx8fHwxNzcyNDE2NTIyfDA&ixlib=rb-4.1.0&fit=max&q=80',
                                                ),
                                                width: 40.0,
                                                height: 40.0,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                        stackTrace) =>
                                                    Image.asset(
                                                  'assets/images/error_image.png',
                                                  width: 40.0,
                                                  height: 40.0,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ].divide(SizedBox(width: 8.0)),
                                    ),
                                  ),
                                  RichText(
                                    textScaler:
                                        MediaQuery.of(context).textScaler,
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: valueOrDefault<String>(
                                            _isCompMode
                                                ? "it's comp szn,"
                                                : (valueOrDefault(
                                                            currentUserDocument
                                                                ?.userRole,
                                                            '') ==
                                                        'dancer') ||
                                                    valueOrDefault<bool>(
                                                        currentUserDocument
                                                            ?.isIndependent,
                                                        false)
                                                ? functions
                                                    .getRandomWelcomeMessage()
                                                : 'Happy ${dateTimeFormat("EEEE", getCurrentTimestamp)}',
                                            'Happy Day',
                                          ),
                                          style: TextStyle(),
                                        ),
                                        TextSpan(
                                          text: ' ',
                                          style: TextStyle(),
                                        ),
                                        TextSpan(
                                          text: currentUserDisplayName,
                                          style: TextStyle(),
                                        ),
                                        if (_isCompMode)
                                          TextSpan(
                                            text: '!',
                                            style: TextStyle(),
                                          ),
                                      ],
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            fontSize: 24.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    textAlign: TextAlign.center,
                                  ).animateOnPageLoad(animationsMap[
                                      'richTextOnPageLoadAnimation1']!),
                                  Stack(
                                    children: [
                                      Align(
                                        alignment:
                                            AlignmentDirectional(0.0, 0.0),
                                        child: Container(
                                          width: double.infinity,
                                          height: 140.0,
                                          child: custom_widgets.DanceVibesWave(
                                            width: MediaQuery.sizeOf(context)
                                                .width -
                                                32.0,
                                            height: 140.0,
                                          ),
                                        ),
                                      ),
                                      if (_isCompMode)
                                        Align(
                                          alignment: AlignmentDirectional(
                                              -0.94, -1.0),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child:
                                                FutureBuilder<PerformanceQuote>(
                                              future:
                                                  _performanceQuoteFuture ??=
                                                      loadRandomCompQuote(),
                                              builder: (context, snapshot) {
                                                final error = snapshot.error;
                                                var fallbackQuote =
                                                    'Finding your next inspiration…';
                                                if (snapshot.hasError) {
                                                  fallbackQuote =
                                                      error is FormatException &&
                                                          error.message ==
                                                              'The comp quotes list is empty.'
                                                      ? 'No Comp quotes available'
                                                      : 'Comp quote unavailable';
                                                }
                                                final quote =
                                                    snapshot.data?.quote ??
                                                    fallbackQuote;
                                                return Stack(
                                                  children: [
                                                    RichText(
                                                      textScaler:
                                                          MediaQuery.of(context)
                                                              .textScaler,
                                                      text: TextSpan(
                                                        children: [
                                                          TextSpan(
                                                            text: quote,
                                                            style:
                                                                TextStyle(),
                                                          ),
                                                          if (snapshot.data
                                                                  ?.author !=
                                                              null)
                                                            TextSpan(
                                                              text:
                                                                  '\n— ${snapshot.data!.author}',
                                                              style:
                                                                  TextStyle(
                                                                fontSize: 12.0,
                                                              ),
                                                            ),
                                                        ],
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'Garet',
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .secondaryBackground,
                                                                  fontSize:
                                                                      14.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontStyle:
                                                                      FontStyle
                                                                          .italic,
                                                                ),
                                                      ),
                                                      textAlign:
                                                          TextAlign.start,
                                                    ),
                                                    _buildQuoteRefreshButton(
                                                      onPressed:
                                                          snapshot.connectionState ==
                                                                  ConnectionState
                                                                      .waiting
                                                              ? null
                                                              : () {
                                                                  setState(() {
                                                                    _performanceQuoteFuture =
                                                                        loadRandomCompQuote(
                                                                      previousQuote:
                                                                          snapshot
                                                                              .data
                                                                              ?.quote,
                                                                    );
                                                                  });
                                                                },
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      if (!_isCompMode &&
                                          valueOrDefault(
                                              currentUserDocument?.userRole,
                                              '') ==
                                          'teacher')
                                        Align(
                                          alignment: AlignmentDirectional(
                                              -0.96, -0.87),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        FFAppState().teacherTip,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation2']!),
                                          ),
                                        ),
                                      if (!_isCompMode)
                                        _buildQuoteRefreshButton(
                                          onPressed: _refreshStandardQuote,
                                        ),
                                      if (!_isCompMode &&
                                          (valueOrDefault<bool>(
                                              currentUserDocument
                                                  ?.isIndependent,
                                              false) ||
                                          (valueOrDefault(
                                                  currentUserDocument?.userRole,
                                                  '') ==
                                              'dancer')))
                                        Align(
                                          alignment:
                                              AlignmentDirectional(-0.94, -1.0),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: FFAppState()
                                                        .currentQuote,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation3']!),
                                          ),
                                        ),
                                      if (!_isCompMode &&
                                          valueOrDefault<bool>(
                                          currentUserDocument?.isAdmin, false))
                                        Align(
                                          alignment: AlignmentDirectional(
                                              -0.97, -0.95),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: FFAppState()
                                                        .directorTip,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation4']!),
                                          ),
                                        ),
                                      if (!_isCompMode &&
                                          valueOrDefault(
                                              currentUserDocument?.userRole,
                                              '') ==
                                          'parent')
                                        Align(
                                          alignment: AlignmentDirectional(
                                              -0.97, -0.95),
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    10.0, 10.0, 10.0, 10.0),
                                            child: RichText(
                                              textScaler: MediaQuery.of(context)
                                                  .textScaler,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        FFAppState().parentTip,
                                                    style: TextStyle(),
                                                  )
                                                ],
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .titleMedium
                                                        .override(
                                                          fontFamily: 'Garet',
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                              ),
                                              textAlign: TextAlign.start,
                                            ).animateOnPageLoad(animationsMap[
                                                'richTextOnPageLoadAnimation5']!),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            _buildSectionHeading('Upcoming events'),
                            StreamBuilder<List<TimelineEventsRecord>>(
                              stream: queryTimelineEventsRecord(
                                parent: currentUserReference,
                                queryBuilder: (timelineEventsRecord) {
                                  var eventsQuery = timelineEventsRecord.where(
                                    'start',
                                    isGreaterThanOrEqualTo: getCurrentTimestamp,
                                  );
                                  if (_isCompMode) {
                                    eventsQuery = eventsQuery.where(
                                      'eventType',
                                      whereIn: const [
                                        'Competition',
                                        'Performance',
                                        'Convention',
                                      ],
                                    );
                                  }
                                  return eventsQuery.orderBy('start');
                                },
                                limit: 3,
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.hasError) {
                                  return _buildEmptyHomeTile(
                                    'Unable to load upcoming events.',
                                  );
                                }
                                if (!snapshot.hasData) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                List<TimelineEventsRecord>
                                    listViewTimelineEventsRecordList =
                                    snapshot.data!;
                                if (listViewTimelineEventsRecordList.isEmpty) {
                                  return CalEmptyStateWidget();
                                }

                                return ListView.separated(
                                  padding: EdgeInsets.zero,
                                  primary: false,
                                  physics: NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  scrollDirection: Axis.vertical,
                                  itemCount:
                                      listViewTimelineEventsRecordList.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 5.0),
                                  itemBuilder: (context, listViewIndex) {
                                    final listViewTimelineEventsRecord =
                                        listViewTimelineEventsRecordList[
                                            listViewIndex];
                                    return Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          20.0, 0.0, 20.0, 0.0),
                                      child: EventTileWidget(
                                        key: Key(
                                            'Keydia_${listViewIndex}_of_${listViewTimelineEventsRecordList.length}'),
                                        title:
                                            listViewTimelineEventsRecord.title,
                                        start:
                                            listViewTimelineEventsRecord.start!,
                                        priority: listViewTimelineEventsRecord
                                            .priority,
                                        eventR: listViewTimelineEventsRecord,
                                        end: listViewTimelineEventsRecord.end,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                            _buildSectionHeading('Latest file'),
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  20.0, 0.0, 20.0, 0.0),
                              child: _buildLatestFileSection(),
                            ),
                            _buildSectionHeading('Latest corrections'),
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  20.0, 0.0, 20.0, 0.0),
                              child: _buildLatestCorrectionSection(),
                            ),
                          ].divide(SizedBox(height: 5.0)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (currentUserDocument?.onboarding == false &&
                  currentUserDocument?.teamRef != null)
                Align(
                  alignment: AlignmentDirectional(0.0, 0.0),
                  child: AuthUserStreamWidget(
                    builder: (context) => StreamBuilder<TeamsRecord>(
                      stream: TeamsRecord.getDocument(
                          currentUserDocument!.teamRef!),
                      builder: (context, snapshot) {
                        // Customize what your widget looks like when it's loading.
                        if (!snapshot.hasData) {
                          return Center(
                            child: LinearProgressIndicator(
                              color: FlutterFlowTheme.of(context).primary,
                            ),
                          );
                        }

                        final danzingOnboardingWidgetTeamsRecord =
                            snapshot.data!;

                        return Container(
                          width: 500.0,
                          height: 600.0,
                          child: custom_widgets.DanzingOnboardingWidget(
                            width: 500.0,
                            height: 600.0,
                            displayName: currentUserDisplayName,
                            userRole: valueOrDefault(
                                currentUserDocument?.userRole, ''),
                            isAdmin: valueOrDefault<bool>(
                                currentUserDocument?.isAdmin, false),
                            isIndependent: valueOrDefault<bool>(
                                currentUserDocument?.isIndependent, false),
                            userId: currentUserUid,
                            initialStep: valueOrDefault(
                                currentUserDocument?.onboardingStep, 0),
                            joinCode:
                                danzingOnboardingWidgetTeamsRecord.joinCode,
                            onComplete: () async {
                              await currentUserReference!
                                  .update(createUsersRecordData(
                                onboarding: true,
                              ));
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
