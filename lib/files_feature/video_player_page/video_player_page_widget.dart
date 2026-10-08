import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/components/danzing_video_player.dart';
import '/backend/linked_video_deletion_service.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'video_player_page_model.dart';
export 'video_player_page_model.dart';

enum _VideoDeleteAction { videoOnly, videoAndCorrection }

class VideoPlayerPageWidget extends StatefulWidget {
  const VideoPlayerPageWidget({
    super.key,
    required this.routineRef,
    required this.videoURL,
    required this.videoName,
    required this.fileRef,
    this.isClass,
  });

  final DocumentReference? routineRef;
  final String? videoURL;
  final String? videoName;
  final DocumentReference? fileRef;
  final bool? isClass;

  static String routeName = 'VideoPlayerPage';
  static String routePath = '/videoPlayerPage';

  @override
  State<VideoPlayerPageWidget> createState() => _VideoPlayerPageWidgetState();
}

class _VideoPlayerPageWidgetState extends State<VideoPlayerPageWidget>
    with TickerProviderStateMixin {
  late VideoPlayerPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => VideoPlayerPageModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (widget.fileRef != null) {
        _model.file = await FilesRecord.getDocumentOnce(widget.fileRef!);
        _model.selectedSubFolder = _model.file?.subFolder ?? '';
      }
      safeSetState(() {});
    });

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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        if (_model.file?.vidClassify == 'full out')
                          Icon(
                            Icons.bolt_rounded,
                            color: FlutterFlowTheme.of(context).fullOut,
                            size: 40.0,
                          ),
                        if (_model.file?.vidClassify == 'walkthrough')
                          Icon(
                            Icons.spoke_outlined,
                            color: FlutterFlowTheme.of(context).walkthrough,
                            size: 40.0,
                          ),
                        if (_model.file?.vidClassify == 'mark')
                          Icon(
                            Icons.draw_rounded,
                            color: FlutterFlowTheme.of(context).mark,
                            size: 40.0,
                          ),
                        RichText(
                          textScaler: MediaQuery.of(context).textScaler,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Play ',
                                style: TextStyle(
                                  color: FlutterFlowTheme.of(context).video,
                                ),
                              ),
                              TextSpan(
                                text: valueOrDefault<String>(
                                  widget!.videoName,
                                  'Video Title',
                                ),
                                style: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .override(
                                      fontFamily: 'Garet',
                                      color: FlutterFlowTheme.of(context).video,
                                      fontSize: 24.0,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FontStyle.italic,
                                    ),
                              )
                            ],
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: 'Garet',
                                  color: FlutterFlowTheme.of(context).video,
                                  fontSize: 24.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                        ).animateOnPageLoad(
                            animationsMap['richTextOnPageLoadAnimation']!),
                      ],
                    ),
                  ),
                  Expanded(
                    child: DanzingVideoPlayer(
                      videoUrl: widget.videoURL ?? _model.file?.videoUrl ?? '',
                      fileRef: widget.fileRef,
                      routineRef: widget.routineRef,
                      title: widget.videoName ?? 'Video',
                      audioUrl: _model.file?.audioUrl,
                      tags: [
                        if ((_model.file?.vidClassify ?? '').isNotEmpty)
                          _model.file!.vidClassify,
                        if ((_model.file?.subFolder ?? '').isNotEmpty)
                          _model.file!.subFolder,
                        if (widget.isClass == true) 'Class',
                      ],
                    ),
                  ),
                  if ((valueOrDefault<bool>(
                              currentUserDocument?.isAdmin, false) ==
                          true) ||
                      (valueOrDefault(currentUserDocument?.userRole, '') ==
                          'teacher') ||
                      valueOrDefault<bool>(
                          currentUserDocument?.isIndependent, false) ||
                      (valueOrDefault(currentUserDocument?.userRole, '') ==
                          'dancer'))
                    Padding(
                      padding:
                          EdgeInsetsDirectional.fromSTEB(0.0, 15.0, 0.0, 0.0),
                      child: AuthUserStreamWidget(
                        builder: (context) => Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 8.0,
                                    color: Color(0xFF660012),
                                    offset: Offset(
                                      0.0,
                                      4.0,
                                    ),
                                    spreadRadius: 0.0,
                                  )
                                ],
                              ),
                              child: FFButtonWidget(
                                onPressed: () async {
                                  final fileRef = widget.fileRef;
                                  if (fileRef == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'This video cannot be deleted because its file record is missing.',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  try {
                                    final linkedSessions =
                                        await FeedbackSessionRecord.collection
                                            .where('videoRef',
                                                isEqualTo: fileRef)
                                            .get();
                                    if (!mounted) return;

                                    final _VideoDeleteAction? action;
                                    if (linkedSessions.docs.isEmpty) {
                                      final confirmed = await showDialog<bool>(
                                            context: context,
                                            builder: (dialogContext) =>
                                                AlertDialog(
                                              title: const Text('Delete Video'),
                                              content: const Text(
                                                  'Are you sure you want to delete this video?'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          dialogContext, false),
                                                  child: const Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          dialogContext, true),
                                                  child: const Text('Confirm'),
                                                ),
                                              ],
                                            ),
                                          ) ??
                                          false;
                                      action = confirmed
                                          ? _VideoDeleteAction.videoOnly
                                          : null;
                                    } else {
                                      action =
                                          await showDialog<_VideoDeleteAction>(
                                        context: context,
                                        builder: (dialogContext) => AlertDialog(
                                          title: const Text('Linked video'),
                                          content: const Text(
                                            'This video is linked to a correction session. Choose whether to keep or delete the correction session.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                _VideoDeleteAction.videoOnly,
                                              ),
                                              child: const Text(
                                                  'Delete Video Only'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                _VideoDeleteAction
                                                    .videoAndCorrection,
                                              ),
                                              child: const Text(
                                                  'Delete Video and Correction'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(dialogContext),
                                              child: const Text('Cancel'),
                                            ),
                                          ],
                                        ),
                                      );
                                    }

                                    if (action == null || !mounted) return;
                                    if (action ==
                                        _VideoDeleteAction.videoOnly) {
                                      await LinkedVideoDeletionService
                                          .deleteVideoOnly(fileRef);
                                    } else {
                                      await LinkedVideoDeletionService
                                          .deleteVideoAndSessions(fileRef);
                                    }
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text('Video deleted successfully.'),
                                      ),
                                    );
                                    context.safePop();
                                  } catch (error) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Unable to delete video: $error'),
                                      ),
                                    );
                                  }
                                },
                                text: 'Delete',
                                options: FFButtonOptions(
                                  width: 130.0,
                                  height: 30.0,
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      16.0, 0.0, 16.0, 0.0),
                                  iconPadding: EdgeInsetsDirectional.fromSTEB(
                                      0.0, 0.0, 0.0, 0.0),
                                  color: FlutterFlowTheme.of(context).error,
                                  textStyle: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                        fontSize: 14.0,
                                        letterSpacing: 0.0,
                                      ),
                                  elevation: 0.0,
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                              ),
                            ),
                          ].divide(SizedBox(width: 10.0)),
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
  }
}
