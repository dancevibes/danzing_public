import '/acct_setup/user_role/user_role_widget.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/components/deletion_feedback/deletion_feedback_widget.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import '/pages/profile_info/profile_info_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'admin_settings_model.dart';
export 'admin_settings_model.dart';

class AdminSettingsWidget extends StatefulWidget {
  const AdminSettingsWidget({super.key});

  static String routeName = 'AdminSettings';
  static String routePath = '/adminSettings';

  @override
  State<AdminSettingsWidget> createState() => _AdminSettingsWidgetState();
}

class _AdminSettingsWidgetState extends State<AdminSettingsWidget>
    with TickerProviderStateMixin {
  late AdminSettingsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AdminSettingsModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.userDetails2 = await UsersRecord.getDocumentOnce(
        currentUserReference!,
      );
      _model.profilePhotoUrl = _model.userDetails2!.photoUrl;
      _model.bugOpen = false;
      _model.featureOpen = false;
      _model.profileOpen = false;
      _model.passwordOpen = false;
      safeSetState(() {});
    });

    _model.currentPasswordTextController ??= TextEditingController();
    _model.currentPasswordFocusNode ??= FocusNode();

    _model.newPasswordTextController ??= TextEditingController();
    _model.newPasswordFocusNode ??= FocusNode();

    _model.emailAddressTextController1 ??= TextEditingController(
      text: currentUserEmail,
    );
    _model.emailAddressFocusNode1 ??= FocusNode();

    _model.displayNameTextController ??= TextEditingController(
      text: currentUserDisplayName,
    );
    _model.displayNameFocusNode ??= FocusNode();

    _model.emailAddressFocusNode2 ??= FocusNode();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        automaticallyImplyLeading: false,
        leading: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 0.0, 0.0),
              child: FlutterFlowIconButton(
                borderColor: Colors.transparent,
                borderRadius: 12.0,
                borderWidth: 1.0,
                buttonSize: 40.0,
                fillColor: Color(0x1E1800AD),
                icon: Icon(
                  Icons.arrow_back_ios_new,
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
                FlutterFlowTheme.of(context).adminChip,
                FlutterFlowTheme.of(context).gradientBase,
              ],
              stops: [0.03, 0.97],
              begin: AlignmentDirectional(-0.34, 1.0),
              end: AlignmentDirectional(0.34, -1.0),
            ),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(30.0, 10.0, 30.0, 20.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: AlignmentDirectional(0.0, 0.0),
                    child: Container(
                      width: 500.0,
                      height: 100.0,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          AuthUserStreamWidget(
                            builder: (context) => ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: Image.network(
                                currentUserPhoto,
                                width: 70.0,
                                height: 70.0,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          AuthUserStreamWidget(
                            builder: (context) =>
                                GradientText(
                                  currentUserDisplayName,
                                  style: FlutterFlowTheme.of(context)
                                      .displaySmall
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(
                                          context,
                                        ).primaryText,
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                      ),
                                  colors: [
                                    FlutterFlowTheme.of(context).primary,
                                    FlutterFlowTheme.of(context).secondary,
                                  ],
                                  gradientDirection: GradientDirection.ltr,
                                  gradientType: GradientType.linear,
                                ).animateOnPageLoad(
                                  animationsMap['textOnPageLoadAnimation']!,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional(0.0, 0.0),
                    child: Container(
                      width: 330.0,
                      height: 50.0,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            FlutterFlowTheme.of(context).gradientPurple,
                            FlutterFlowTheme.of(context).gradientBase,
                          ],
                          stops: [0.03, 0.97],
                          begin: AlignmentDirectional(-0.34, 1.0),
                          end: AlignmentDirectional(0.34, -1.0),
                        ),
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(
                          color: FlutterFlowTheme.of(context).secondary,
                          width: 2.0,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  setDarkModeSetting(context, ThemeMode.light);
                                },
                                child: Container(
                                  width: 115.0,
                                  height: 100.0,
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.light
                                        ? FlutterFlowTheme.of(
                                            context,
                                          ).secondaryBackground
                                        : FlutterFlowTheme.of(
                                            context,
                                          ).primaryBackground,
                                    borderRadius: BorderRadius.circular(12.0),
                                    border: Border.all(
                                      color:
                                          Theme.of(context).brightness ==
                                              Brightness.light
                                          ? FlutterFlowTheme.of(
                                              context,
                                            ).secondaryText
                                          : FlutterFlowTheme.of(
                                              context,
                                            ).primaryBackground,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.wb_sunny_rounded,
                                        color:
                                            Theme.of(context).brightness ==
                                                Brightness.light
                                            ? FlutterFlowTheme.of(
                                                context,
                                              ).primaryText
                                            : FlutterFlowTheme.of(
                                                context,
                                              ).secondaryText,
                                        size: 16.0,
                                      ),
                                      Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                          4.0,
                                          0.0,
                                          0.0,
                                          0.0,
                                        ),
                                        child: Text(
                                          'Light ',
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color:
                                                    Theme.of(
                                                          context,
                                                        ).brightness ==
                                                        Brightness.light
                                                    ? FlutterFlowTheme.of(
                                                        context,
                                                      ).primaryText
                                                    : FlutterFlowTheme.of(
                                                        context,
                                                      ).secondaryText,
                                                letterSpacing: 0.0,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  setDarkModeSetting(context, ThemeMode.dark);
                                },
                                child: Container(
                                  width: 115.0,
                                  height: 100.0,
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? FlutterFlowTheme.of(
                                            context,
                                          ).secondaryBackground
                                        : FlutterFlowTheme.of(
                                            context,
                                          ).primaryBackground,
                                    borderRadius: BorderRadius.circular(12.0),
                                    border: Border.all(
                                      color:
                                          Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? FlutterFlowTheme.of(
                                              context,
                                            ).lineColor
                                          : FlutterFlowTheme.of(
                                              context,
                                            ).primaryBackground,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.nightlight_round,
                                        color:
                                            Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? FlutterFlowTheme.of(
                                                context,
                                              ).primaryText
                                            : FlutterFlowTheme.of(
                                                context,
                                              ).secondaryText,
                                        size: 16.0,
                                      ),
                                      Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                          4.0,
                                          0.0,
                                          0.0,
                                          0.0,
                                        ),
                                        child: Text(
                                          'Dark',
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color:
                                                    Theme.of(
                                                          context,
                                                        ).brightness ==
                                                        Brightness.dark
                                                    ? FlutterFlowTheme.of(
                                                        context,
                                                      ).primaryText
                                                    : FlutterFlowTheme.of(
                                                        context,
                                                      ).secondaryText,
                                                letterSpacing: 0.0,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if ((isAndroid == false) &&
                      ((valueOrDefault(currentUserDocument?.userRole, '') ==
                              'dancer') ||
                          valueOrDefault<bool>(
                            currentUserDocument?.isIndependent,
                            false,
                          )))
                    Align(
                      alignment: AlignmentDirectional(0.0, 0.0),
                      child: AuthUserStreamWidget(
                        builder: (context) => Container(
                          width: 330.0,
                          height: 60.0,
                          decoration: BoxDecoration(
                            color: FlutterFlowTheme.of(
                              context,
                            ).secondaryBackground,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 2.0,
                                color: Color(0xFF3B1245),
                                offset: Offset(0.0, 1.0),
                                spreadRadius: 0.0,
                              ),
                            ],
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: FlutterFlowTheme.of(context).tertiary,
                              width: 4.0,
                            ),
                          ),
                          alignment: AlignmentDirectional(0.0, 0.0),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              5.0,
                              0.0,
                              5.0,
                              0.0,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onDoubleTap: () async {
                                    await Future.wait([
                                      Future(() async {
                                        await Clipboard.setData(
                                          ClipboardData(
                                            text:
                                                'thought you might like this! it\'s called danZING and it\'s made specifically for comp teams. i use it to keep track of comp teams. https://apps.apple.com/us/app/danzing/id6756503285',
                                          ),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'danZING link copied to clipboard!',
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

                                        await currentUserReference!.update({
                                          ...mapToFirestore({
                                            'sharedWith': FieldValue.increment(
                                              1,
                                            ),
                                          }),
                                        });
                                      }),
                                      Future(() async {
                                        HapticFeedback.mediumImpact();
                                      }),
                                    ]);
                                  },
                                  child: FlutterFlowIconButton(
                                    borderRadius: 8.0,
                                    buttonSize: 35.0,
                                    fillColor: FlutterFlowTheme.of(
                                      context,
                                    ).tertiary,
                                    icon: Icon(
                                      Icons.apple_rounded,
                                      color: FlutterFlowTheme.of(
                                        context,
                                      ).secondaryBackground,
                                      size: 17.0,
                                    ),
                                    onPressed: () {
                                      print('IconButton pressed ...');
                                    },
                                  ),
                                ),
                                Text(
                                  'Double-tap to share danZING!',
                                  style: FlutterFlowTheme.of(context).bodyLarge
                                      .override(
                                        fontFamily: 'Garet',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Align(
                    alignment: AlignmentDirectional(0.0, 0.0),
                    child: Container(
                      width: 330.0,
                      height: 135.0,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 2.0,
                            color: Color(0xFF1A1A1A),
                            offset: Offset(0.0, 1.0),
                            spreadRadius: 0.0,
                          ),
                        ],
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(
                          color: FlutterFlowTheme.of(context).primaryText,
                          width: 3.0,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          12.0,
                          12.0,
                          12.0,
                          0.0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 30.0,
                                  fillColor: Color(0xFF26215C),
                                  icon: Icon(
                                    Icons.archive_rounded,
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).secondaryBackground,
                                    size: 15.0,
                                  ),
                                  onPressed: () async {
                                    context.pushNamed(
                                      ArchiveHomeWidget.routeName,
                                    );
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    'danZING Archive',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 30.0,
                                  fillColor: FlutterFlowTheme.of(context).cTAs,
                                  icon: Icon(
                                    Icons.privacy_tip_rounded,
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).secondaryBackground,
                                    size: 15.0,
                                  ),
                                  onPressed: () async {
                                    await launchURL(
                                      'https://www.growithdancevibes.com/privacy-policy',
                                    );
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    'danZING Privacy Policy',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 30.0,
                                  fillColor: FlutterFlowTheme.of(context).error,
                                  icon: Icon(
                                    Icons.support_agent_rounded,
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).secondaryBackground,
                                    size: 15.0,
                                  ),
                                  onPressed: () async {
                                    await launchURL(
                                      'https://www.growithdancevibes.com/privacy-policy',
                                    );
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    'Contact danZING Support',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                          ].divide(SizedBox(height: 10.0)),
                        ),
                      ),
                    ),
                  ),
                  if (valueOrDefault<bool>(currentUserDocument?.isAdmin, false))
                    AuthUserStreamWidget(
                      builder: (context) => Column(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: MediaQuery.sizeOf(context).width * 3.3,
                            height: 300.0,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(
                                context,
                              ).secondaryBackground,
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 2.0,
                                  color: Color(0xFF1A1A1A),
                                  offset: Offset(0.0, 1.0),
                                  spreadRadius: 0.0,
                                ),
                              ],
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: FlutterFlowTheme.of(context).primaryText,
                                width: 3.0,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                        0.0,
                                        0.0,
                                        13.0,
                                        0.0,
                                      ),
                                      child: Icon(
                                        Icons.people_alt,
                                        color: FlutterFlowTheme.of(
                                          context,
                                        ).secondary,
                                        size: 24.0,
                                      ),
                                    ),
                                    Text(
                                      'View Team',
                                      style: FlutterFlowTheme.of(context)
                                          .bodyLarge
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
                                    Expanded(
                                      child: Align(
                                        alignment: AlignmentDirectional(
                                          1.0,
                                          0.0,
                                        ),
                                        child: InkWell(
                                          splashColor: Colors.transparent,
                                          focusColor: Colors.transparent,
                                          hoverColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          onTap: () async {
                                            _model.teamOpen =
                                                !(_model.teamOpen ?? true);
                                            safeSetState(() {});
                                          },
                                          child: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: FlutterFlowTheme.of(
                                              context,
                                            ).primaryText,
                                            size: 40.0,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Align(
                                  alignment: AlignmentDirectional(0.0, 0.0),
                                  child: Container(
                                    width: 500.0,
                                    height: 220.0,
                                    decoration: BoxDecoration(),
                                    child: StreamBuilder<List<UsersRecord>>(
                                      stream: queryUsersRecord(
                                        queryBuilder: (usersRecord) =>
                                            usersRecord
                                                .where(
                                                  'teamRef',
                                                  isEqualTo: currentUserDocument
                                                      ?.teamRef,
                                                )
                                                .orderBy('userRole'),
                                      ),
                                      builder: (context, snapshot) {
                                        // Customize what your widget looks like when it's loading.
                                        if (!snapshot.hasData) {
                                          return LoadingOverlayWidget(
                                            loader: '',
                                          );
                                        }
                                        List<UsersRecord>
                                        listViewUsersRecordList =
                                            snapshot.data!;

                                        return ListView.separated(
                                          padding: EdgeInsets.zero,
                                          shrinkWrap: true,
                                          scrollDirection: Axis.vertical,
                                          itemCount:
                                              listViewUsersRecordList.length,
                                          separatorBuilder: (_, __) =>
                                              SizedBox(height: 16.0),
                                          itemBuilder: (context, listViewIndex) {
                                            final listViewUsersRecord =
                                                listViewUsersRecordList[listViewIndex];
                                            return Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                Builder(
                                                  builder: (context) => InkWell(
                                                    splashColor:
                                                        Colors.transparent,
                                                    focusColor:
                                                        Colors.transparent,
                                                    hoverColor:
                                                        Colors.transparent,
                                                    highlightColor:
                                                        Colors.transparent,
                                                    onTap: () async {
                                                      if (valueOrDefault<bool>(
                                                            currentUserDocument
                                                                ?.isAdmin,
                                                            false,
                                                          ) &&
                                                          (listViewUsersRecord
                                                                  .userRole !=
                                                              'parent')) {
                                                        await showDialog(
                                                          context: context,
                                                          builder: (dialogContext) {
                                                            return Dialog(
                                                              elevation: 0,
                                                              insetPadding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                    0.0,
                                                                    0.0,
                                                                  ).resolve(
                                                                    Directionality.of(
                                                                      context,
                                                                    ),
                                                                  ),
                                                              child: ProfileInfoWidget(
                                                                userRole:
                                                                    listViewUsersRecord
                                                                        .userRole,
                                                                userRef:
                                                                    listViewUsersRecord
                                                                        .reference,
                                                              ),
                                                            );
                                                          },
                                                        );
                                                      }
                                                    },
                                                    child: Container(
                                                      width: 130.0,
                                                      height: 25.0,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12.0,
                                                            ),
                                                        border: Border.all(
                                                          color: valueOrDefault<Color>(
                                                            () {
                                                              if (listViewUsersRecord
                                                                      .userRole ==
                                                                  'parent') {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).parentChip;
                                                              } else if (listViewUsersRecord
                                                                      .userRole ==
                                                                  'teacher') {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).teacherChip;
                                                              } else if (listViewUsersRecord
                                                                  .isAdmin) {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).adminChip;
                                                              } else {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).dancerIndepChip;
                                                              }
                                                            }(),
                                                            FlutterFlowTheme.of(
                                                              context,
                                                            ).dancerIndepChip,
                                                          ),
                                                        ),
                                                      ),
                                                      child: Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                              0.0,
                                                              0.0,
                                                            ),
                                                        child: Text(
                                                          listViewUsersRecord
                                                              .displayName,
                                                          style:
                                                              FlutterFlowTheme.of(
                                                                    context,
                                                                  ).bodyMedium
                                                                  .override(
                                                                    fontFamily:
                                                                        'Garet',
                                                                    letterSpacing:
                                                                        0.0,
                                                                  ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Builder(
                                                  builder: (context) => InkWell(
                                                    splashColor:
                                                        Colors.transparent,
                                                    focusColor:
                                                        Colors.transparent,
                                                    hoverColor:
                                                        Colors.transparent,
                                                    highlightColor:
                                                        Colors.transparent,
                                                    onLongPress: () async {
                                                      var confirmDialogResponse =
                                                          await showDialog<
                                                            bool
                                                          >(
                                                            context: context,
                                                            builder: (alertDialogContext) {
                                                              return AlertDialog(
                                                                content: Text(
                                                                  'Do you want to change ${listViewUsersRecord.displayName}\'s team role?',
                                                                ),
                                                                actions: [
                                                                  TextButton(
                                                                    onPressed: () =>
                                                                        Navigator.pop(
                                                                          alertDialogContext,
                                                                          false,
                                                                        ),
                                                                    child: Text(
                                                                      'No',
                                                                    ),
                                                                  ),
                                                                  TextButton(
                                                                    onPressed: () =>
                                                                        Navigator.pop(
                                                                          alertDialogContext,
                                                                          true,
                                                                        ),
                                                                    child: Text(
                                                                      'Yes',
                                                                    ),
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
                                                              insetPadding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                    0.0,
                                                                    0.0,
                                                                  ).resolve(
                                                                    Directionality.of(
                                                                      context,
                                                                    ),
                                                                  ),
                                                              child: UserRoleWidget(
                                                                userRole:
                                                                    listViewUsersRecord
                                                                        .userRole,
                                                                userRef:
                                                                    listViewUsersRecord
                                                                        .reference,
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
                                                              'This action has been canceled.',
                                                              style: TextStyle(
                                                                color: FlutterFlowTheme.of(
                                                                  context,
                                                                ).secondaryBackground,
                                                              ),
                                                            ),
                                                            duration: Duration(
                                                              milliseconds:
                                                                  4000,
                                                            ),
                                                            backgroundColor:
                                                                FlutterFlowTheme.of(
                                                                  context,
                                                                ).success,
                                                          ),
                                                        );
                                                      }
                                                    },
                                                    child: Container(
                                                      width: 80.0,
                                                      height: 25.0,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12.0,
                                                            ),
                                                        border: Border.all(
                                                          color: valueOrDefault<Color>(
                                                            () {
                                                              if (listViewUsersRecord
                                                                      .userRole ==
                                                                  'parent') {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).parentChip;
                                                              } else if (listViewUsersRecord
                                                                      .userRole ==
                                                                  'teacher') {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).teacherChip;
                                                              } else if (listViewUsersRecord
                                                                  .isAdmin) {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).adminChip;
                                                              } else {
                                                                return FlutterFlowTheme.of(
                                                                  context,
                                                                ).dancerIndepChip;
                                                              }
                                                            }(),
                                                            FlutterFlowTheme.of(
                                                              context,
                                                            ).dancerIndepChip,
                                                          ),
                                                        ),
                                                      ),
                                                      child: Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                              0.0,
                                                              0.0,
                                                            ),
                                                        child: Text(
                                                          listViewUsersRecord
                                                                          .userRole !=
                                                                      null &&
                                                                  listViewUsersRecord
                                                                          .userRole !=
                                                                      ''
                                                              ? listViewUsersRecord
                                                                    .userRole
                                                              : 'admin',
                                                          style:
                                                              FlutterFlowTheme.of(
                                                                context,
                                                              ).bodyMedium.override(
                                                                fontFamily:
                                                                    'Garet',
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.0,
                                                      ),
                                                  child: Image.network(
                                                    listViewUsersRecord
                                                        .photoUrl,
                                                    width: 40.0,
                                                    height: 40.0,
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) => Image.asset(
                                                          'assets/images/error_image.png',
                                                          width: 40.0,
                                                          height: 40.0,
                                                          fit: BoxFit.cover,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                    12.0,
                                    0.0,
                                    12.0,
                                    0.0,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      FlutterFlowIconButton(
                                        borderColor: FlutterFlowTheme.of(
                                          context,
                                        ).tertiary,
                                        borderRadius: 8.0,
                                        buttonSize: 30.0,
                                        icon: Icon(
                                          Icons.add_rounded,
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).tertiary,
                                          size: 15.0,
                                        ),
                                        onPressed: () async {
                                          context.pushNamed(
                                            AddTeamMembersPage2Widget.routeName,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ].divide(SizedBox(height: 16.0)),
                      ),
                    ),
                  Align(
                    alignment: AlignmentDirectional(0.0, 0.0),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        0.0,
                        0.0,
                        0.0,
                        1.0,
                      ),
                      child: Container(
                        width: 330.0,
                        constraints: BoxConstraints(minHeight: 70.0),
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(
                            context,
                          ).secondaryBackground,
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 2.0,
                              color: Color(0xFF1A1A1A),
                              offset: Offset(0.0, 1.0),
                              spreadRadius: 0.0,
                            ),
                          ],
                          borderRadius: BorderRadius.circular(12.0),
                          shape: BoxShape.rectangle,
                          border: Border.all(
                            color: FlutterFlowTheme.of(context).primaryText,
                            width: 3.0,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                16.0,
                                16.0,
                                16.0,
                                0.0,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0,
                                          0.0,
                                          13.0,
                                          0.0,
                                        ),
                                        child: Icon(
                                          Icons.password_rounded,
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).secondary,
                                          size: 24.0,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Change Password',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: FlutterFlowTheme.of(context)
                                              .bodyLarge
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
                                      Expanded(
                                        child: Align(
                                          alignment: AlignmentDirectional(
                                            1.0,
                                            0.0,
                                          ),
                                          child: InkWell(
                                            splashColor: Colors.transparent,
                                            focusColor: Colors.transparent,
                                            hoverColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            onTap: () async {
                                              _model.passwordOpen =
                                                  !_model.passwordOpen;
                                              safeSetState(() {});
                                            },
                                            child: Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: FlutterFlowTheme.of(
                                                context,
                                              ).primaryText,
                                              size: 40.0,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (_model.passwordOpen == true)
                              Form(
                                key: _model.formKey3,
                                autovalidateMode: AutovalidateMode.disabled,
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
                                      Container(
                                        width: 370.0,
                                        child: TextFormField(
                                          controller: _model
                                              .currentPasswordTextController,
                                          focusNode:
                                              _model.currentPasswordFocusNode,
                                          autofocus: true,
                                          autofillHints: [
                                            AutofillHints.password,
                                          ],
                                          obscureText:
                                              !_model.currentPasswordVisibility,
                                          decoration: InputDecoration(
                                            labelText: 'Current password',
                                            labelStyle:
                                                FlutterFlowTheme.of(
                                                  context,
                                                ).labelMedium.override(
                                                  font:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                  context,
                                                                )
                                                                .labelMedium
                                                                .fontStyle,
                                                      ),
                                                  color: Color(0xFF57636C),
                                                  fontSize: 14.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w500,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                        context,
                                                      ).labelMedium.fontStyle,
                                                ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFF1F4F8),
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: FlutterFlowTheme.of(
                                                  context,
                                                ).primary,
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFFF5963),
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            focusedErrorBorder:
                                                OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: Color(0xFFFF5963),
                                                    width: 2.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.0,
                                                      ),
                                                ),
                                            filled: true,
                                            fillColor: FlutterFlowTheme.of(
                                              context,
                                            ).secondaryBackground,
                                            suffixIcon: InkWell(
                                              onTap: () async {
                                                safeSetState(
                                                  () => _model.currentPasswordVisibility =
                                                      !_model
                                                          .currentPasswordVisibility,
                                                );
                                              },
                                              focusNode: FocusNode(
                                                skipTraversal: true,
                                              ),
                                              child: Icon(
                                                _model.currentPasswordVisibility
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                          .visibility_off_outlined,
                                                color: Color(0xFF57636C),
                                                size: 24.0,
                                              ),
                                            ),
                                          ),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color: Color(0xFF101213),
                                                fontSize: 14.0,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.normal,
                                              ),
                                          validator: _model
                                              .currentPasswordTextControllerValidator
                                              .asValidator(context),
                                        ),
                                      ),
                                      Container(
                                        width: 370.0,
                                        child: TextFormField(
                                          controller:
                                              _model.newPasswordTextController,
                                          focusNode:
                                              _model.newPasswordFocusNode,
                                          autofocus: true,
                                          autofillHints: [
                                            AutofillHints.password,
                                          ],
                                          obscureText:
                                              !_model.newPasswordVisibility,
                                          decoration: InputDecoration(
                                            labelText: 'New Password',
                                            labelStyle:
                                                FlutterFlowTheme.of(
                                                  context,
                                                ).labelMedium.override(
                                                  font:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                  context,
                                                                )
                                                                .labelMedium
                                                                .fontStyle,
                                                      ),
                                                  color: Color(0xFF57636C),
                                                  fontSize: 14.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w500,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                        context,
                                                      ).labelMedium.fontStyle,
                                                ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFF1F4F8),
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: FlutterFlowTheme.of(
                                                  context,
                                                ).primary,
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFFF5963),
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            focusedErrorBorder:
                                                OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: Color(0xFFFF5963),
                                                    width: 2.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.0,
                                                      ),
                                                ),
                                            filled: true,
                                            fillColor: FlutterFlowTheme.of(
                                              context,
                                            ).secondaryBackground,
                                            suffixIcon: InkWell(
                                              onTap: () async {
                                                safeSetState(
                                                  () => _model.newPasswordVisibility =
                                                      !_model
                                                          .newPasswordVisibility,
                                                );
                                              },
                                              focusNode: FocusNode(
                                                skipTraversal: true,
                                              ),
                                              child: Icon(
                                                _model.newPasswordVisibility
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                          .visibility_off_outlined,
                                                color: Color(0xFF57636C),
                                                size: 24.0,
                                              ),
                                            ),
                                          ),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color: Color(0xFF101213),
                                                fontSize: 14.0,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.normal,
                                              ),
                                          minLines: 1,
                                          validator: _model
                                              .newPasswordTextControllerValidator
                                              .asValidator(context),
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Align(
                                            alignment: AlignmentDirectional(
                                              0.0,
                                              0.0,
                                            ),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                boxShadow: [
                                                  BoxShadow(
                                                    blurRadius: 8.0,
                                                    color: Color(0xFF3B1245),
                                                    offset: Offset(0.0, 4.0),
                                                    spreadRadius: 0.0,
                                                  ),
                                                ],
                                              ),
                                              child: FFButtonWidget(
                                                onPressed: () async {
                                                  context.pushNamed(
                                                    PasswordResetWidget
                                                        .routeName,
                                                  );
                                                },
                                                text: 'Forgot?',
                                                options: FFButtonOptions(
                                                  width: 130.0,
                                                  height: 30.0,
                                                  padding:
                                                      EdgeInsetsDirectional.fromSTEB(
                                                        32.0,
                                                        0.0,
                                                        32.0,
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
                                                  ).tertiary,
                                                  textStyle:
                                                      FlutterFlowTheme.of(
                                                        context,
                                                      ).bodyMedium.override(
                                                        fontFamily: 'Garet',
                                                        color:
                                                            FlutterFlowTheme.of(
                                                              context,
                                                            ).primaryBackground,
                                                        fontSize: 14.0,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                  elevation: 0.0,
                                                  borderSide: BorderSide(
                                                    width: 2.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.0,
                                                      ),
                                                  hoverColor:
                                                      FlutterFlowTheme.of(
                                                        context,
                                                      ).secondaryText,
                                                ),
                                              ),
                                            ),
                                          ),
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
                                                _model.form1 = true;
                                                if (_model
                                                            .formKey3
                                                            .currentState ==
                                                        null ||
                                                    !_model
                                                        .formKey3
                                                        .currentState!
                                                        .validate()) {
                                                  safeSetState(
                                                    () => _model.form1 = false,
                                                  );
                                                  return;
                                                }
                                                await authManager.updatePassword(
                                                  newPassword: _model
                                                      .newPasswordTextController
                                                      .text,
                                                  context: context,
                                                );
                                                safeSetState(() {});

                                                _model.passwordOpen = false;
                                                safeSetState(() {});
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Password updated successfully!',
                                                      style: GoogleFonts.roboto(
                                                        color:
                                                            FlutterFlowTheme.of(
                                                              context,
                                                            ).primaryText,
                                                      ),
                                                    ),
                                                    duration: Duration(
                                                      milliseconds: 4000,
                                                    ),
                                                    backgroundColor:
                                                        FlutterFlowTheme.of(
                                                          context,
                                                        ).secondary,
                                                  ),
                                                );

                                                safeSetState(() {});
                                              },
                                              text: 'Update',
                                              options: FFButtonOptions(
                                                width: 90.0,
                                                height: 30.0,
                                                padding:
                                                    EdgeInsetsDirectional.fromSTEB(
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
                                                color: Color(0xFF1800AD),
                                                textStyle:
                                                    FlutterFlowTheme.of(
                                                      context,
                                                    ).titleSmall.override(
                                                      fontFamily: 'Garet',
                                                      color: Colors.white,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                elevation: 0.0,
                                                borderRadius:
                                                    BorderRadius.circular(12.0),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ].divide(SizedBox(height: 16.0)),
                                  ),
                                ),
                              ),
                          ].divide(SizedBox(height: 24.0)),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional(0.0, 0.0),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        0.0,
                        0.0,
                        0.0,
                        1.0,
                      ),
                      child: Container(
                        width: 330.0,
                        constraints: BoxConstraints(minHeight: 70.0),
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(
                            context,
                          ).secondaryBackground,
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 2.0,
                              color: Color(0xFF1A1A1A),
                              offset: Offset(0.0, 1.0),
                              spreadRadius: 0.0,
                            ),
                          ],
                          borderRadius: BorderRadius.circular(12.0),
                          shape: BoxShape.rectangle,
                          border: Border.all(
                            color: FlutterFlowTheme.of(context).primaryText,
                            width: 3.0,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                16.0,
                                16.0,
                                16.0,
                                0.0,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0,
                                          0.0,
                                          13.0,
                                          0.0,
                                        ),
                                        child: Icon(
                                          Icons.person,
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).secondary,
                                          size: 24.0,
                                        ),
                                      ),
                                      Text(
                                        'Edit Profile',
                                        style: FlutterFlowTheme.of(context)
                                            .bodyLarge
                                            .override(
                                              fontFamily: 'Garet',
                                              color: FlutterFlowTheme.of(
                                                context,
                                              ).secondary,
                                              letterSpacing: 0.0,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      Expanded(
                                        child: Align(
                                          alignment: AlignmentDirectional(
                                            1.0,
                                            0.0,
                                          ),
                                          child: InkWell(
                                            splashColor: Colors.transparent,
                                            focusColor: Colors.transparent,
                                            hoverColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            onTap: () async {
                                              _model.profileOpen =
                                                  !_model.profileOpen;
                                              safeSetState(() {});
                                            },
                                            child: Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: FlutterFlowTheme.of(
                                                context,
                                              ).primaryText,
                                              size: 40.0,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (_model.profileOpen == true)
                              Form(
                                key: _model.formKey2,
                                autovalidateMode: AutovalidateMode.disabled,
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
                                      Container(
                                        width: 370.0,
                                        child: TextFormField(
                                          controller: _model
                                              .emailAddressTextController1,
                                          focusNode:
                                              _model.emailAddressFocusNode1,
                                          onFieldSubmitted: (_) async {
                                            _model.form2 = true;
                                            if (_model.formKey2.currentState ==
                                                    null ||
                                                !_model.formKey2.currentState!
                                                    .validate()) {
                                              safeSetState(
                                                () => _model.form2 = false,
                                              );
                                              return;
                                            }
                                            if (_model
                                                .emailAddressTextController1
                                                .text
                                                .isEmpty) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Email required!',
                                                  ),
                                                ),
                                              );
                                              return;
                                            }

                                            await authManager.updateEmail(
                                              email: _model
                                                  .emailAddressTextController1
                                                  .text,
                                              context: context,
                                            );
                                            safeSetState(() {});

                                            await currentUserReference!.update(
                                              createUsersRecordData(
                                                email: _model
                                                    .emailAddressTextController1
                                                    .text,
                                                displayName: _model
                                                    .displayNameTextController
                                                    .text,
                                                photoUrl:
                                                    _model.profilePhotoUrl,
                                              ),
                                            );
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Profile updated successfully!',
                                                  style: GoogleFonts.roboto(
                                                    color: FlutterFlowTheme.of(
                                                      context,
                                                    ).primaryText,
                                                  ),
                                                ),
                                                duration: Duration(
                                                  milliseconds: 4000,
                                                ),
                                                backgroundColor:
                                                    FlutterFlowTheme.of(
                                                      context,
                                                    ).secondary,
                                              ),
                                            );

                                            safeSetState(() {});
                                          },
                                          autofocus: true,
                                          autofillHints: [AutofillHints.email],
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            labelStyle:
                                                FlutterFlowTheme.of(
                                                  context,
                                                ).labelMedium.override(
                                                  font:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                  context,
                                                                )
                                                                .labelMedium
                                                                .fontStyle,
                                                      ),
                                                  color: Color(0xFF57636C),
                                                  fontSize: 14.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w500,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                        context,
                                                      ).labelMedium.fontStyle,
                                                ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFF1F4F8),
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFF4B39EF),
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFFF5963),
                                                width: 2.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                            focusedErrorBorder:
                                                OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: Color(0xFFFF5963),
                                                    width: 2.0,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.0,
                                                      ),
                                                ),
                                            filled: true,
                                            fillColor: FlutterFlowTheme.of(
                                              context,
                                            ).secondaryBackground,
                                          ),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily: 'Garet',
                                                color: Color(0xFF101213),
                                                fontSize: 14.0,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.normal,
                                              ),
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: _model
                                              .emailAddressTextController1Validator
                                              .asValidator(context),
                                        ),
                                      ),
                                      AuthUserStreamWidget(
                                        builder: (context) => Container(
                                          width: 370.0,
                                          child: TextFormField(
                                            controller: _model
                                                .displayNameTextController,
                                            focusNode:
                                                _model.displayNameFocusNode,
                                            onFieldSubmitted: (_) async {
                                              _model.form3 = true;
                                              if (_model
                                                          .formKey1
                                                          .currentState ==
                                                      null ||
                                                  !_model.formKey1.currentState!
                                                      .validate()) {
                                                safeSetState(
                                                  () => _model.form3 = false,
                                                );
                                                return;
                                              }

                                              await currentUserReference!.update(
                                                createUsersRecordData(
                                                  email: _model
                                                      .emailAddressTextController1
                                                      .text,
                                                  displayName: _model
                                                      .displayNameTextController
                                                      .text,
                                                  photoUrl:
                                                      _model.profilePhotoUrl,
                                                ),
                                              );
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Profile updated successfully!',
                                                    style: GoogleFonts.roboto(
                                                      color:
                                                          FlutterFlowTheme.of(
                                                            context,
                                                          ).primaryText,
                                                    ),
                                                  ),
                                                  duration: Duration(
                                                    milliseconds: 4000,
                                                  ),
                                                  backgroundColor:
                                                      FlutterFlowTheme.of(
                                                        context,
                                                      ).secondary,
                                                ),
                                              );

                                              safeSetState(() {});
                                            },
                                            autofocus: true,
                                            autofillHints: [
                                              AutofillHints.email,
                                            ],
                                            obscureText: false,
                                            decoration: InputDecoration(
                                              labelStyle:
                                                  FlutterFlowTheme.of(
                                                    context,
                                                  ).labelMedium.override(
                                                    font: GoogleFonts.plusJakartaSans(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                context,
                                                              )
                                                              .labelMedium
                                                              .fontStyle,
                                                    ),
                                                    color: Color(0xFF57636C),
                                                    fontSize: 14.0,
                                                    letterSpacing: 0.0,
                                                    fontWeight: FontWeight.w500,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                          context,
                                                        ).labelMedium.fontStyle,
                                                  ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFFF1F4F8),
                                                  width: 2.0,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12.0),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFF4B39EF),
                                                  width: 2.0,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12.0),
                                              ),
                                              errorBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFFFF5963),
                                                  width: 2.0,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12.0),
                                              ),
                                              focusedErrorBorder:
                                                  OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                      color: Color(0xFFFF5963),
                                                      width: 2.0,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12.0,
                                                        ),
                                                  ),
                                              filled: true,
                                              fillColor: FlutterFlowTheme.of(
                                                context,
                                              ).secondaryBackground,
                                            ),
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  fontFamily: 'Garet',
                                                  color: Color(0xFF101213),
                                                  fontSize: 14.0,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            validator: _model
                                                .displayNameTextControllerValidator
                                                .asValidator(context),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          AuthUserStreamWidget(
                                            builder: (context) => InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                final selectedMedia =
                                                    await selectMediaWithSourceBottomSheet(
                                                      context: context,
                                                      allowPhoto: true,
                                                    );
                                                if (selectedMedia != null &&
                                                    selectedMedia.every(
                                                      (m) => validateFileFormat(
                                                        m.storagePath,
                                                        context,
                                                      ),
                                                    )) {
                                                  safeSetState(
                                                    () =>
                                                        _model.isDataUploading_uploadData1ai66 =
                                                            true,
                                                  );
                                                  var selectedUploadedFiles =
                                                      <FFUploadedFile>[];

                                                  var downloadUrls = <String>[];
                                                  try {
                                                    showUploadMessage(
                                                      context,
                                                      'Uploading file...',
                                                      showLoading: true,
                                                    );
                                                    selectedUploadedFiles =
                                                        selectedMedia
                                                            .map(
                                                              (
                                                                m,
                                                              ) => FFUploadedFile(
                                                                name: m
                                                                    .storagePath
                                                                    .split('/')
                                                                    .last,
                                                                bytes: m.bytes,
                                                                height: m
                                                                    .dimensions
                                                                    ?.height,
                                                                width: m
                                                                    .dimensions
                                                                    ?.width,
                                                                blurHash:
                                                                    m.blurHash,
                                                                originalFilename:
                                                                    m.originalFilename,
                                                              ),
                                                            )
                                                            .toList();

                                                    downloadUrls =
                                                        (await Future.wait(
                                                              selectedMedia.map(
                                                                (m) async =>
                                                                    await uploadData(
                                                                      m.storagePath,
                                                                      m.bytes,
                                                                    ),
                                                              ),
                                                            ))
                                                            .where(
                                                              (u) => u != null,
                                                            )
                                                            .map((u) => u!)
                                                            .toList();
                                                  } finally {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).hideCurrentSnackBar();
                                                    _model.isDataUploading_uploadData1ai66 =
                                                        false;
                                                  }
                                                  if (selectedUploadedFiles
                                                              .length ==
                                                          selectedMedia
                                                              .length &&
                                                      downloadUrls.length ==
                                                          selectedMedia
                                                              .length) {
                                                    safeSetState(() {
                                                      _model.uploadedLocalFile_uploadData1ai66 =
                                                          selectedUploadedFiles
                                                              .first;
                                                      _model.uploadedFileUrl_uploadData1ai66 =
                                                          downloadUrls.first;
                                                    });
                                                    showUploadMessage(
                                                      context,
                                                      'Success!',
                                                    );
                                                  } else {
                                                    safeSetState(() {});
                                                    showUploadMessage(
                                                      context,
                                                      'Failed to upload data',
                                                    );
                                                    return;
                                                  }
                                                }

                                                _model.profilePhotoUrl = _model
                                                    .uploadedFileUrl_uploadData1ai66;
                                                safeSetState(() {});

                                                await currentUserReference!.update(
                                                  createUsersRecordData(
                                                    photoUrl: _model
                                                        .uploadedFileUrl_uploadData1ai66,
                                                  ),
                                                );
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Profile photo updated!',
                                                      style: TextStyle(
                                                        color:
                                                            FlutterFlowTheme.of(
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
                                              },
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12.0),
                                                child: Image.network(
                                                  valueOrDefault<String>(
                                                    _model.profilePhotoUrl,
                                                    'https://images.unsplash.com/photo-1547153760-18fc86324498?ixid=M3w4MjcwNjd8MHwxfHNlYXJjaHwxfHxkYW5jZXJ8ZW58MHx8fHwxNzcyNDE2NTIyfDA&ixlib=rb-4.1.0&fit=max&q=80',
                                                  ),
                                                  width: 60.0,
                                                  height: 60.0,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => Image.asset(
                                                        'assets/images/error_image.png',
                                                        width: 60.0,
                                                        height: 60.0,
                                                        fit: BoxFit.cover,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ].divide(SizedBox(height: 0.0)),
                                      ),
                                    ].divide(SizedBox(height: 16.0)),
                                  ),
                                ),
                              ),
                          ].divide(SizedBox(height: 24.0)),
                        ),
                      ),
                    ),
                  ),
                  if (valueOrDefault<bool>(currentUserDocument?.isAdmin, false))
                    Align(
                      alignment: AlignmentDirectional(0.0, 0.0),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          0.0,
                          0.0,
                          0.0,
                          1.0,
                        ),
                        child: AuthUserStreamWidget(
                          builder: (context) => StreamBuilder<TeamsRecord>(
                            stream:
                                TeamsRecord.getDocument(
                                  currentUserDocument!.teamRef!,
                                )..listen((containerTeamsRecord) async {
                                  if (_model.containerPreviousSnapshot !=
                                          null &&
                                      !TeamsRecordDocumentEquality().equals(
                                        containerTeamsRecord,
                                        _model.containerPreviousSnapshot,
                                      )) {
                                    _model.logoUrl2 =
                                        containerTeamsRecord.studioLogo;
                                    safeSetState(() {});

                                    safeSetState(() {});
                                  }
                                  _model.containerPreviousSnapshot =
                                      containerTeamsRecord;
                                }),
                            builder: (context, snapshot) {
                              // Customize what your widget looks like when it's loading.
                              if (!snapshot.hasData) {
                                return Center(
                                  child: LinearProgressIndicator(
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                );
                              }

                              final containerTeamsRecord = snapshot.data!;

                              return Container(
                                width: 330.0,
                                constraints: BoxConstraints(minHeight: 70.0),
                                decoration: BoxDecoration(
                                  color: FlutterFlowTheme.of(
                                    context,
                                  ).secondaryBackground,
                                  boxShadow: [
                                    BoxShadow(
                                      blurRadius: 2.0,
                                      color: Color(0xFF1A1A1A),
                                      offset: Offset(0.0, 1.0),
                                      spreadRadius: 0.0,
                                    ),
                                  ],
                                  borderRadius: BorderRadius.circular(12.0),
                                  shape: BoxShape.rectangle,
                                  border: Border.all(
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).primaryText,
                                    width: 3.0,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                        16.0,
                                        16.0,
                                        16.0,
                                        0.0,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Padding(
                                                padding:
                                                    EdgeInsetsDirectional.fromSTEB(
                                                      0.0,
                                                      0.0,
                                                      13.0,
                                                      0.0,
                                                    ),
                                                child: Icon(
                                                  Icons.personal_video,
                                                  color: FlutterFlowTheme.of(
                                                    context,
                                                  ).secondary,
                                                  size: 24.0,
                                                ),
                                              ),
                                              Text(
                                                'Edit Studio profile',
                                                style:
                                                    FlutterFlowTheme.of(
                                                      context,
                                                    ).bodyLarge.override(
                                                      fontFamily: 'Garet',
                                                      color:
                                                          FlutterFlowTheme.of(
                                                            context,
                                                          ).secondary,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              Expanded(
                                                child: Align(
                                                  alignment:
                                                      AlignmentDirectional(
                                                        1.0,
                                                        0.0,
                                                      ),
                                                  child: InkWell(
                                                    splashColor:
                                                        Colors.transparent,
                                                    focusColor:
                                                        Colors.transparent,
                                                    hoverColor:
                                                        Colors.transparent,
                                                    highlightColor:
                                                        Colors.transparent,
                                                    onTap: () async {
                                                      _model.featureOpen =
                                                          !_model.featureOpen;
                                                      safeSetState(() {});
                                                    },
                                                    child: Icon(
                                                      Icons
                                                          .keyboard_arrow_down_rounded,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                            context,
                                                          ).primaryText,
                                                      size: 40.0,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (_model.featureOpen == true)
                                      Form(
                                        key: _model.formKey1,
                                        autovalidateMode:
                                            AutovalidateMode.disabled,
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                30.0,
                                                10.0,
                                                30.0,
                                                10.0,
                                              ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Container(
                                                width: 250.0,
                                                child: TextFormField(
                                                  controller:
                                                      _model.emailAddressTextController2 ??=
                                                          TextEditingController(
                                                            text:
                                                                containerTeamsRecord
                                                                    .teamName,
                                                          ),
                                                  focusNode: _model
                                                      .emailAddressFocusNode2,
                                                  autofocus: true,
                                                  autofillHints: [
                                                    AutofillHints.email,
                                                  ],
                                                  obscureText: false,
                                                  decoration: InputDecoration(
                                                    labelText: 'Username',
                                                    labelStyle:
                                                        FlutterFlowTheme.of(
                                                          context,
                                                        ).labelMedium.override(
                                                          font: GoogleFonts.plusJakartaSans(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                      context,
                                                                    )
                                                                    .labelMedium
                                                                    .fontStyle,
                                                          ),
                                                          color: Color(
                                                            0xFF57636C,
                                                          ),
                                                          fontSize: 14.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                    context,
                                                                  )
                                                                  .labelMedium
                                                                  .fontStyle,
                                                        ),
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFFF1F4F8,
                                                                ),
                                                                width: 2.0,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                12.0,
                                                              ),
                                                        ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF4B39EF,
                                                                ),
                                                                width: 2.0,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                12.0,
                                                              ),
                                                        ),
                                                    errorBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFFFF5963,
                                                        ),
                                                        width: 2.0,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12.0,
                                                          ),
                                                    ),
                                                    focusedErrorBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFFFF5963,
                                                                ),
                                                                width: 2.0,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                12.0,
                                                              ),
                                                        ),
                                                    filled: true,
                                                    fillColor: Color(
                                                      0xFFF1F4F8,
                                                    ),
                                                  ),
                                                  style:
                                                      FlutterFlowTheme.of(
                                                        context,
                                                      ).bodyMedium.override(
                                                        fontFamily: 'Garet',
                                                        color: Color(
                                                          0xFF101213,
                                                        ),
                                                        fontSize: 14.0,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.normal,
                                                      ),
                                                  keyboardType: TextInputType
                                                      .emailAddress,
                                                  validator: _model
                                                      .emailAddressTextController2Validator
                                                      .asValidator(context),
                                                ),
                                              ),
                                              InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  final selectedMedia =
                                                      await selectMediaWithSourceBottomSheet(
                                                        context: context,
                                                        allowPhoto: true,
                                                      );
                                                  if (selectedMedia != null &&
                                                      selectedMedia.every(
                                                        (m) =>
                                                            validateFileFormat(
                                                              m.storagePath,
                                                              context,
                                                            ),
                                                      )) {
                                                    safeSetState(
                                                      () =>
                                                          _model.isDataUploading_uploadData1ai68 =
                                                              true,
                                                    );
                                                    var selectedUploadedFiles =
                                                        <FFUploadedFile>[];

                                                    var downloadUrls =
                                                        <String>[];
                                                    try {
                                                      showUploadMessage(
                                                        context,
                                                        'Uploading file...',
                                                        showLoading: true,
                                                      );
                                                      selectedUploadedFiles = selectedMedia
                                                          .map(
                                                            (
                                                              m,
                                                            ) => FFUploadedFile(
                                                              name: m
                                                                  .storagePath
                                                                  .split('/')
                                                                  .last,
                                                              bytes: m.bytes,
                                                              height: m
                                                                  .dimensions
                                                                  ?.height,
                                                              width: m
                                                                  .dimensions
                                                                  ?.width,
                                                              blurHash:
                                                                  m.blurHash,
                                                              originalFilename:
                                                                  m.originalFilename,
                                                            ),
                                                          )
                                                          .toList();

                                                      downloadUrls =
                                                          (await Future.wait(
                                                                selectedMedia.map(
                                                                  (m) async =>
                                                                      await uploadData(
                                                                        m.storagePath,
                                                                        m.bytes,
                                                                      ),
                                                                ),
                                                              ))
                                                              .where(
                                                                (u) =>
                                                                    u != null,
                                                              )
                                                              .map((u) => u!)
                                                              .toList();
                                                    } finally {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).hideCurrentSnackBar();
                                                      _model.isDataUploading_uploadData1ai68 =
                                                          false;
                                                    }
                                                    if (selectedUploadedFiles
                                                                .length ==
                                                            selectedMedia
                                                                .length &&
                                                        downloadUrls.length ==
                                                            selectedMedia
                                                                .length) {
                                                      safeSetState(() {
                                                        _model.uploadedLocalFile_uploadData1ai68 =
                                                            selectedUploadedFiles
                                                                .first;
                                                        _model.uploadedFileUrl_uploadData1ai68 =
                                                            downloadUrls.first;
                                                      });
                                                      showUploadMessage(
                                                        context,
                                                        'Success!',
                                                      );
                                                    } else {
                                                      safeSetState(() {});
                                                      showUploadMessage(
                                                        context,
                                                        'Failed to upload data',
                                                      );
                                                      return;
                                                    }
                                                  }

                                                  _model.logoUrl2 = _model
                                                      .uploadedFileUrl_uploadData1ai68;
                                                  safeSetState(() {});

                                                  await containerTeamsRecord
                                                      .reference
                                                      .update(
                                                        createTeamsRecordData(
                                                          studioLogo: _model
                                                              .uploadedFileUrl_uploadData1ai68,
                                                        ),
                                                      );
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Profile photo updated!',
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
                                                },
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.0,
                                                      ),
                                                  child: Image.network(
                                                    containerTeamsRecord
                                                        .studioLogo,
                                                    width: 60.0,
                                                    height: 60.0,
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) => Image.asset(
                                                          'assets/images/error_image.png',
                                                          width: 60.0,
                                                          height: 60.0,
                                                          fit: BoxFit.cover,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  FFButtonWidget(
                                                    onPressed: () {
                                                      print(
                                                        'Button pressed ...',
                                                      );
                                                    },
                                                    text:
                                                        'Upload studio  photo',
                                                    options: FFButtonOptions(
                                                      width: 250.0,
                                                      height: 40.0,
                                                      padding:
                                                          EdgeInsetsDirectional.fromSTEB(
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
                                                      color: Color(0x004B39EF),
                                                      textStyle:
                                                          FlutterFlowTheme.of(
                                                            context,
                                                          ).titleSmall.override(
                                                            fontFamily: 'Garet',
                                                            color:
                                                                FlutterFlowTheme.of(
                                                                  context,
                                                                ).primary,
                                                            fontSize: 14.0,
                                                            letterSpacing: 0.0,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                      elevation: 0.0,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            24.0,
                                                          ),
                                                    ),
                                                  ),
                                                ].divide(SizedBox(height: 0.0)),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Align(
                                                    alignment:
                                                        AlignmentDirectional(
                                                          0.0,
                                                          0.0,
                                                        ),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        boxShadow: [
                                                          BoxShadow(
                                                            blurRadius: 8.0,
                                                            color: Color(
                                                              0xFF0B005A,
                                                            ),
                                                            offset: Offset(
                                                              0.0,
                                                              4.0,
                                                            ),
                                                            spreadRadius: 0.0,
                                                          ),
                                                        ],
                                                      ),
                                                      child: FFButtonWidget(
                                                        onPressed: () async {
                                                          _model.form = true;
                                                          if (_model
                                                                      .formKey1
                                                                      .currentState ==
                                                                  null ||
                                                              !_model
                                                                  .formKey1
                                                                  .currentState!
                                                                  .validate()) {
                                                            safeSetState(
                                                              () =>
                                                                  _model.form =
                                                                      false,
                                                            );
                                                            return;
                                                          }

                                                          await currentUserDocument!
                                                              .teamRef!
                                                              .update(
                                                                createTeamsRecordData(
                                                                  teamName: _model
                                                                      .emailAddressTextController2
                                                                      .text,
                                                                  studioLogo: _model
                                                                      .logoUrl2,
                                                                ),
                                                              );
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Studio Profile updated successfully!',
                                                                style: GoogleFonts.roboto(
                                                                  color: FlutterFlowTheme.of(
                                                                    context,
                                                                  ).primaryText,
                                                                ),
                                                              ),
                                                              duration: Duration(
                                                                milliseconds:
                                                                    4000,
                                                              ),
                                                              backgroundColor:
                                                                  FlutterFlowTheme.of(
                                                                    context,
                                                                  ).secondary,
                                                            ),
                                                          );

                                                          safeSetState(() {});
                                                        },
                                                        text: 'Update',
                                                        options: FFButtonOptions(
                                                          width: 90.0,
                                                          height: 30.0,
                                                          padding:
                                                              EdgeInsetsDirectional.fromSTEB(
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
                                                          color: Color(
                                                            0xFF1800AD,
                                                          ),
                                                          textStyle:
                                                              FlutterFlowTheme.of(
                                                                context,
                                                              ).titleSmall.override(
                                                                fontFamily:
                                                                    'Garet',
                                                                color: Colors
                                                                    .white,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                          elevation: 0.0,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                12.0,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ].divide(SizedBox(height: 16.0)),
                                          ),
                                        ),
                                      ),
                                  ].divide(SizedBox(height: 24.0)),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 8.0,
                              color: Color(0xFF660012),
                              offset: Offset(0.0, 4.0),
                              spreadRadius: 0.0,
                            ),
                          ],
                        ),
                        child: Builder(
                          builder: (context) => FFButtonWidget(
                            onPressed: () async {
                              if (valueOrDefault<bool>(
                                currentUserDocument?.isIndependent,
                                false,
                              )) {
                                var confirmDialogResponse =
                                    await showDialog<bool>(
                                      context: context,
                                      builder: (alertDialogContext) {
                                        return AlertDialog(
                                          title: Text('Delete Account'),
                                          content: Text(
                                            'This action will delete your account permanently, are you sure you want to delete your account? ',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                alertDialogContext,
                                                false,
                                              ),
                                              child: Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                alertDialogContext,
                                                true,
                                              ),
                                              child: Text('Confirm'),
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
                                        alignment: AlignmentDirectional(
                                          0.0,
                                          0.0,
                                        ).resolve(Directionality.of(context)),
                                        child: DeletionFeedbackWidget(),
                                      );
                                    },
                                  );

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Your account has been deleted!',
                                        style: TextStyle(
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).secondaryBackground,
                                        ),
                                      ),
                                      duration: Duration(milliseconds: 4000),
                                      backgroundColor: FlutterFlowTheme.of(
                                        context,
                                      ).success,
                                    ),
                                  );
                                  await authManager.deleteUser(context);

                                  context.pushNamed(
                                    OnboardingChoiceWidget.routeName,
                                  );

                                  return;
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'This action has been canceled!',
                                        style: TextStyle(
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).primaryText,
                                        ),
                                      ),
                                      duration: Duration(milliseconds: 4000),
                                      backgroundColor: FlutterFlowTheme.of(
                                        context,
                                      ).success,
                                    ),
                                  );
                                  return;
                                }
                              } else {
                                var confirmDialogResponse =
                                    await showDialog<bool>(
                                      context: context,
                                      builder: (alertDialogContext) {
                                        return AlertDialog(
                                          title: Text('Delete Account'),
                                          content: Text(
                                            'This action will delete your team account permanently, are you sure you want to delete your account? ',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                alertDialogContext,
                                                false,
                                              ),
                                              child: Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                alertDialogContext,
                                                true,
                                              ),
                                              child: Text('Confirm'),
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
                                        alignment: AlignmentDirectional(
                                          0.0,
                                          0.0,
                                        ).resolve(Directionality.of(context)),
                                        child: DeletionFeedbackWidget(),
                                      );
                                    },
                                  );

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Your account has been deleted!',
                                        style: TextStyle(
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).secondaryBackground,
                                        ),
                                      ),
                                      duration: Duration(milliseconds: 4000),
                                      backgroundColor: FlutterFlowTheme.of(
                                        context,
                                      ).success,
                                    ),
                                  );
                                  await authManager.deleteUser(context);

                                  context.pushNamed(
                                    OnboardingChoiceWidget.routeName,
                                  );

                                  return;
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'This action has been canceled!',
                                        style: TextStyle(
                                          color: FlutterFlowTheme.of(
                                            context,
                                          ).primaryText,
                                        ),
                                      ),
                                      duration: Duration(milliseconds: 4000),
                                      backgroundColor: FlutterFlowTheme.of(
                                        context,
                                      ).success,
                                    ),
                                  );
                                  return;
                                }
                              }
                            },
                            text: 'Delete Account',
                            options: FFButtonOptions(
                              height: 30.0,
                              padding: EdgeInsetsDirectional.fromSTEB(
                                16.0,
                                0.0,
                                16.0,
                                0.0,
                              ),
                              iconPadding: EdgeInsetsDirectional.fromSTEB(
                                0.0,
                                0.0,
                                0.0,
                                0.0,
                              ),
                              color: FlutterFlowTheme.of(context).error,
                              textStyle: FlutterFlowTheme.of(context).titleSmall
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).primaryBackground,
                                    letterSpacing: 0.0,
                                  ),
                              elevation: 0.0,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      0.0,
                      36.0,
                      0.0,
                      0.0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 8.0,
                                color: Color(0xFF1A1A1A),
                                offset: Offset(0.0, 4.0),
                                spreadRadius: 0.0,
                              ),
                            ],
                          ),
                          child: FFButtonWidget(
                            onPressed: () async {
                              GoRouter.of(context).prepareAuthEvent();
                              await authManager.signOut();
                              GoRouter.of(context).clearRedirectLocation();

                              context.goNamedAuth(
                                OnboardingChoiceWidget.routeName,
                                context.mounted,
                              );
                            },
                            text: 'Log Out',
                            options: FFButtonOptions(
                              width: 130.0,
                              height: 40.0,
                              padding: EdgeInsetsDirectional.fromSTEB(
                                0.0,
                                0.0,
                                0.0,
                                0.0,
                              ),
                              iconPadding: EdgeInsetsDirectional.fromSTEB(
                                0.0,
                                0.0,
                                0.0,
                                0.0,
                              ),
                              color: FlutterFlowTheme.of(context).primaryText,
                              textStyle: FlutterFlowTheme.of(context).titleSmall
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).secondaryBackground,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                              elevation: 0.0,
                              borderSide: BorderSide(width: 2.0),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ].divide(SizedBox(height: 10.0)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
