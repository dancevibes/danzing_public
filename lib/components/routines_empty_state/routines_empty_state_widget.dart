import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'routines_empty_state_model.dart';
export 'routines_empty_state_model.dart';

class RoutinesEmptyStateWidget extends StatefulWidget {
  const RoutinesEmptyStateWidget({super.key});

  @override
  State<RoutinesEmptyStateWidget> createState() =>
      _RoutinesEmptyStateWidgetState();
}

class _RoutinesEmptyStateWidgetState extends State<RoutinesEmptyStateWidget> {
  late RoutinesEmptyStateModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RoutinesEmptyStateModel());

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
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  'click ',
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily: 'Garet',
                        letterSpacing: 0.0,
                      ),
                ),
                FlutterFlowIconButton(
                  borderRadius: 8.0,
                  buttonSize: 25.0,
                  fillColor: FlutterFlowTheme.of(context).primary,
                  icon: Icon(
                    Icons.add_card,
                    color: FlutterFlowTheme.of(context).primaryBackground,
                    size: 12.0,
                  ),
                  onPressed: () {
                    print('IconButton pressed ...');
                  },
                ),
                Text(
                  'to get started',
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily: 'Garet',
                        letterSpacing: 0.0,
                      ),
                ),
              ],
            ),
            Lottie.asset(
              'assets/jsons/DanceVibes_EmptyState.json',
              width: 80.0,
              height: 80.0,
              fit: BoxFit.contain,
              animate: true,
            ),
          ],
        ),
      ),
    );
  }
}
