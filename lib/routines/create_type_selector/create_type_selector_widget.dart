import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'create_type_selector_model.dart';
export 'create_type_selector_model.dart';

class CreateTypeSelectorWidget extends StatefulWidget {
  const CreateTypeSelectorWidget({super.key});

  @override
  State<CreateTypeSelectorWidget> createState() =>
      _CreateTypeSelectorWidgetState();
}

class _CreateTypeSelectorWidgetState extends State<CreateTypeSelectorWidget> {
  late CreateTypeSelectorModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreateTypeSelectorModel());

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
      width: 200.0,
      height: 100.0,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Align(
        alignment: AlignmentDirectional(0.0, 0.0),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(12.0, 12.0, 12.0, 0.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FlutterFlowIconButton(
                    borderRadius: 8.0,
                    buttonSize: 30.0,
                    fillColor: FlutterFlowTheme.of(context).routine,
                    icon: Icon(
                      Icons.edit_rounded,
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                      size: 15.0,
                    ),
                    onPressed: () async {
                      context.pushNamed(CreateRoutinePageWidget.routeName);
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Add Routine',
                      style: FlutterFlowTheme.of(context).bodyMedium.override(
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
                    fillColor: FlutterFlowTheme.of(context).clas,
                    icon: Icon(
                      Icons.archive_rounded,
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                      size: 15.0,
                    ),
                    onPressed: () async {
                      context.pushNamed(
                        CreateRoutinePageWidget.routeName,
                        queryParameters: {
                          'isClass': serializeParam(true, ParamType.bool),
                        }.withoutNulls,
                      );
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Add Class',
                      style: FlutterFlowTheme.of(context).bodyMedium.override(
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
    );
  }
}
