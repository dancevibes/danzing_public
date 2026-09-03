import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/components/costume_loading_state/costume_loading_state_widget.dart';
import '/costumes/outfit1/outfit1_widget.dart';
import '/costumes/outfit2/outfit2_widget.dart';
import '/costumes/outfit3/outfit3_widget.dart';
import '/costumes/outfit4/outfit4_widget.dart';
import '/costumes/outfit5/outfit5_widget.dart';
import '/costumes/outfit6/outfit6_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'create_costume_model.dart';
export 'create_costume_model.dart';

class CreateCostumeWidget extends StatefulWidget {
  const CreateCostumeWidget({
    super.key,
    required this.routineR,
    required this.routineRef,
  });

  final RoutinesRecord? routineR;
  final DocumentReference? routineRef;

  static String routeName = 'createCostume';
  static String routePath = '/createCostume';

  @override
  State<CreateCostumeWidget> createState() => _CreateCostumeWidgetState();
}

class _CreateCostumeWidgetState extends State<CreateCostumeWidget>
    with TickerProviderStateMixin {
  late CreateCostumeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreateCostumeModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.hasLoaded = false;
      safeSetState(() {});

      await widget!.routineRef!.update(createRoutinesRecordData(
        hasCostume: true,
      ));

      var costumesRecordReference = CostumesRecord.collection.doc();
      await costumesRecordReference.set(createCostumesRecordData(
        createdBy: currentUserDisplayName,
        createdRef: currentUserReference,
        routineRef: widget!.routineRef,
        createdTime: getCurrentTimestamp,
      ));
      _model.newCostume = CostumesRecord.getDocumentFromData(
          createCostumesRecordData(
            createdBy: currentUserDisplayName,
            createdRef: currentUserReference,
            routineRef: widget!.routineRef,
            createdTime: getCurrentTimestamp,
          ),
          costumesRecordReference);
      _model.hasLoaded = true;
      safeSetState(() {});
    });

    animationsMap.addAll({
      'richTextOnPageLoadAnimation1': AnimationInfo(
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
      'richTextOnPageLoadAnimation2': AnimationInfo(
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
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          actions: [],
          centerTitle: false,
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                RichText(
                  textScaler: MediaQuery.of(context).textScaler,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: widget!.routineR!.routineName,
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily: 'Garet',
                              color: FlutterFlowTheme.of(context).primary,
                              fontSize: 24.0,
                              letterSpacing: 0.0,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      TextSpan(
                        text: ' Costume',
                        style: TextStyle(),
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
                  textAlign: TextAlign.center,
                ).animateOnPageLoad(
                    animationsMap['richTextOnPageLoadAnimation1']!),
                RichText(
                  textScaler: MediaQuery.of(context).textScaler,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text:
                            'Scroll horizontally to add to the costume dashboard',
                        style: TextStyle(),
                      )
                    ],
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily: 'Garet',
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontSize: 16.0,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  textAlign: TextAlign.center,
                ).animateOnPageLoad(
                    animationsMap['richTextOnPageLoadAnimation2']!),
                if (_model.hasLoaded == true)
                  Container(
                    height: 600.0,
                    child: CarouselSlider(
                      items: [
                        wrapWithModel(
                          model: _model.outfit1Model,
                          updateCallback: () => safeSetState(() {}),
                          child: Outfit1Widget(
                            routineR: widget!.routineR!,
                            costumeR: _model.newCostume!,
                          ),
                        ),
                        wrapWithModel(
                          model: _model.outfit2Model,
                          updateCallback: () => safeSetState(() {}),
                          child: Outfit2Widget(
                            costumeR: _model.newCostume!,
                          ),
                        ),
                        wrapWithModel(
                          model: _model.outfit3Model,
                          updateCallback: () => safeSetState(() {}),
                          child: Outfit3Widget(
                            costumeR: _model.newCostume!,
                          ),
                        ),
                        wrapWithModel(
                          model: _model.outfit4Model,
                          updateCallback: () => safeSetState(() {}),
                          child: Outfit4Widget(
                            costumeR: _model.newCostume!,
                          ),
                        ),
                        wrapWithModel(
                          model: _model.outfit5Model,
                          updateCallback: () => safeSetState(() {}),
                          child: Outfit5Widget(
                            costumeR: _model.newCostume!,
                          ),
                        ),
                        wrapWithModel(
                          model: _model.outfit6Model,
                          updateCallback: () => safeSetState(() {}),
                          child: Outfit6Widget(
                            costumeR: _model.newCostume!,
                          ),
                        ),
                      ],
                      carouselController: _model.carouselController ??=
                          CarouselSliderController(),
                      options: CarouselOptions(
                        initialPage: 0,
                        viewportFraction: 1.0,
                        disableCenter: true,
                        enlargeCenterPage: false,
                        enlargeFactor: 0.0,
                        enableInfiniteScroll: false,
                        scrollDirection: Axis.horizontal,
                        autoPlay: false,
                        onPageChanged: (index, _) =>
                            _model.carouselCurrentIndex = index,
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(0.0, 20.0, 0.0, 0.0),
                  child: Container(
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
                      onPressed: () async {
                        await Future.wait([
                          Future(() async {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Costume created!',
                                  style: TextStyle(
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                  ),
                                ),
                                duration: Duration(milliseconds: 4000),
                                backgroundColor:
                                    FlutterFlowTheme.of(context).secondary,
                              ),
                            );
                          }),
                          Future(() async {
                            HapticFeedback.mediumImpact();
                          }),
                        ]);
                        if (!valueOrDefault<bool>(
                            currentUserDocument?.isIndependent, false)) {
                          triggerPushNotification(
                            notificationTitle: '👗 NEW COSTUME',
                            notificationText:
                                '${widget!.routineR?.routineName} now has a costume dashboard- click to check it out!',
                            userRefs: widget!.routineR!.invitedUsers.toList(),
                            initialPageName: 'costumeDashboard',
                            parameterData: {
                              'routineR': widget!.routineR,
                            },
                          );
                        }

                        context.pushNamed(
                          CostumeDashboardWidget.routeName,
                          queryParameters: {
                            'routineR': serializeParam(
                              widget!.routineR,
                              ParamType.Document,
                            ),
                          }.withoutNulls,
                          extra: <String, dynamic>{
                            'routineR': widget!.routineR,
                          },
                        );
                      },
                      text: 'View costume',
                      options: FFButtonOptions(
                        width: 150.0,
                        height: 30.0,
                        padding: EdgeInsetsDirectional.fromSTEB(
                            16.0, 0.0, 16.0, 0.0),
                        iconPadding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                        color: FlutterFlowTheme.of(context).primary,
                        textStyle:
                            FlutterFlowTheme.of(context).titleSmall.override(
                                  fontFamily: 'Garet',
                                  color: Colors.white,
                                  fontSize: 14.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w600,
                                ),
                        elevation: 0.0,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                  ),
                ),
                if (_model.hasLoaded == false)
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(10.0, 0.0, 10.0, 0.0),
                    child: Container(
                      width: 500.0,
                      height: 500.0,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: wrapWithModel(
                        model: _model.costumeLoadingStateModel,
                        updateCallback: () => safeSetState(() {}),
                        child: CostumeLoadingStateWidget(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
