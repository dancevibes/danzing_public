import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'convention_checklist_model.dart';
export 'convention_checklist_model.dart';

class ConventionChecklistWidget extends StatefulWidget {
  const ConventionChecklistWidget({super.key});

  @override
  State<ConventionChecklistWidget> createState() =>
      _ConventionChecklistWidgetState();
}

class _ConventionChecklistWidgetState extends State<ConventionChecklistWidget> {
  late ConventionChecklistModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ConventionChecklistModel());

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
      width: 300.0,
      height: 300.0,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        boxShadow: [
          BoxShadow(
            blurRadius: 12.0,
            color: Color(0xFFA64708),
            offset: Offset(0.0, 3.0),
            spreadRadius: 0.0,
          ),
        ],
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: FlutterFlowTheme.of(context).conventions,
          width: 3.0,
        ),
      ),
      child: Align(
        alignment: AlignmentDirectional(0.0, 0.0),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(20.0, 10.0, 20.0, 10.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Align(
                  alignment: AlignmentDirectional(0.0, 0.0),
                  child: Text(
                    'Conventions',
                    textAlign: TextAlign.center,
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: 'Garet',
                      color: FlutterFlowTheme.of(context).conventions,
                      fontSize: 20.0,
                      letterSpacing: 0.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Builder(
                  builder: (context) {
                    final dance =
                        functions.getChecklist('Convention')?.toList() ?? [];

                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      primary: false,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      scrollDirection: Axis.vertical,
                      itemCount: dance.length,
                      itemBuilder: (context, danceIndex) {
                        final danceItem = dance[danceIndex];
                        return Row(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onDoubleTap: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: danceItem),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Checklist item copied!',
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
                                },
                                child: Text(
                                  valueOrDefault<String>(
                                    functions
                                        .getChecklist('Convention')
                                        ?.elementAtOrNull(danceIndex),
                                    'dance',
                                  ),
                                  style: FlutterFlowTheme.of(context).bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ].divide(SizedBox(height: 1.0)),
            ),
          ),
        ),
      ),
    );
  }
}
