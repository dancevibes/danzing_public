import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'music_widget_model.dart';
export 'music_widget_model.dart';

class MusicWidgetWidget extends StatefulWidget {
  const MusicWidgetWidget({
    super.key,
    required this.startMs,
    required this.endMs,
    this.musicPath,
  });

  final int? startMs;
  final int? endMs;
  final String? musicPath;

  @override
  State<MusicWidgetWidget> createState() => _MusicWidgetWidgetState();
}

class _MusicWidgetWidgetState extends State<MusicWidgetWidget> {
  late MusicWidgetModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MusicWidgetModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500.0,
      height: 560.0,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(15.0, 15.0, 15.0, 5.0),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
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
                      Icons.arrow_forward_ios_rounded,
                      color: FlutterFlowTheme.of(context).primary,
                      size: 20.0,
                    ),
                    onPressed: () async {
                      _model.localStartMs = 0;
                      _model.localEndMs = 0;
                      safeSetState(() {});
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 500.0,
            height: 500.0,
            decoration: BoxDecoration(
              color: FlutterFlowTheme.of(context).secondaryBackground,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Container(
              width: 500.0,
              height: 200.0,
              child: custom_widgets.AudioSyncWidget(
                width: 500.0,
                height: 200.0,
                audioUrl: widget!.musicPath!,
                startMs: widget!.startMs!,
                endMs: widget!.endMs!,
                onSegmentSelected: (startMs, endMs) async {
                  _model.localStartMs = startMs;
                  _model.localEndMs = endMs;
                  safeSetState(() {});
                  FFAppState().pendingStartMs = startMs;
                  FFAppState().pendingEndMs = endMs;
                  safeSetState(() {});
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
