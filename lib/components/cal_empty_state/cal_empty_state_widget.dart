import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'cal_empty_state_model.dart';
export 'cal_empty_state_model.dart';

class CalEmptyStateWidget extends StatefulWidget {
  const CalEmptyStateWidget({super.key});

  @override
  State<CalEmptyStateWidget> createState() => _CalEmptyStateWidgetState();
}

class _CalEmptyStateWidgetState extends State<CalEmptyStateWidget> {
  late CalEmptyStateModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CalEmptyStateModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional(0.0, 0.0),
      child: Padding(
        padding: EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/jsons/Form_icon.json',
              width: 80.0,
              height: 80.0,
              fit: BoxFit.contain,
              animate: true,
            ),
            if (valueOrDefault<bool>(
                    currentUserDocument?.isIndependent, false) ||
                (valueOrDefault(currentUserDocument?.userRole, '') == 'dancer'))
              Align(
                alignment: AlignmentDirectional(0.0, 0.0),
                child: AuthUserStreamWidget(
                  builder: (context) => Text(
                    'Nothing on your calendar yet. Let’s add something.',
                    textAlign: TextAlign.start,
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily: 'Garet',
                          letterSpacing: 0.0,
                        ),
                  ),
                ),
              ),
            if (valueOrDefault(currentUserDocument?.userRole, '') == 'teacher')
              Align(
                alignment: AlignmentDirectional(0.0, 0.0),
                child: AuthUserStreamWidget(
                  builder: (context) => Text(
                    'Nothing on your calendar yet. Add a class, rehearsal, or choreography session.',
                    textAlign: TextAlign.center,
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily: 'Garet',
                          letterSpacing: 0.0,
                        ),
                  ),
                ),
              ),
            if (valueOrDefault<bool>(currentUserDocument?.isAdmin, false))
              Align(
                alignment: AlignmentDirectional(0.0, 0.0),
                child: AuthUserStreamWidget(
                  builder: (context) => Text(
                    'Nothing on your calendar yet. Add a class, rehearsal, meeting, or admin block.',
                    textAlign: TextAlign.center,
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily: 'Garet',
                          letterSpacing: 0.0,
                        ),
                  ),
                ),
              ),
          ].divide(SizedBox(height: 10.0)),
        ),
      ),
    );
  }
}
