import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'costume_loading_state_model.dart';
export 'costume_loading_state_model.dart';

class CostumeLoadingStateWidget extends StatefulWidget {
  const CostumeLoadingStateWidget({super.key});

  @override
  State<CostumeLoadingStateWidget> createState() =>
      _CostumeLoadingStateWidgetState();
}

class _CostumeLoadingStateWidgetState extends State<CostumeLoadingStateWidget> {
  late CostumeLoadingStateModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CostumeLoadingStateModel());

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
                  'Loading. . .',
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily: 'Garet',
                        letterSpacing: 0.0,
                      ),
                ),
              ],
            ),
            Lottie.asset(
              'assets/jsons/costume_dashboard_empty_state.json',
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
