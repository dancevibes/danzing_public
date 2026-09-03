import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'routine_color_picker_model.dart';
export 'routine_color_picker_model.dart';

class RoutineColorPickerWidget extends StatefulWidget {
  const RoutineColorPickerWidget({
    super.key,
    this.onColorConfirmed,
  });

  final Future Function(Color color)? onColorConfirmed;

  @override
  State<RoutineColorPickerWidget> createState() =>
      _RoutineColorPickerWidgetState();
}

class _RoutineColorPickerWidgetState extends State<RoutineColorPickerWidget> {
  late RoutineColorPickerModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RoutineColorPickerModel());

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
      width: 510.0,
      height: 500.0,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        boxShadow: [
          BoxShadow(
            blurRadius: 24.0,
            color: Color(0xFF450061),
            offset: Offset(
              0.0,
              8.0,
            ),
            spreadRadius: 0.0,
          )
        ],
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: FlutterFlowTheme.of(context).secondary,
          width: 2.0,
        ),
      ),
      child: Align(
        alignment: AlignmentDirectional(0.0, 0.0),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(10.0, 30.0, 10.0, 10.0),
          child: GridView(
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 4.0,
              mainAxisSpacing: 10.0,
              childAspectRatio: 1.0,
            ),
            scrollDirection: Axis.vertical,
            children: [
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFF6B1FAD);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFF6B1FAD),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFF6B1FAD),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFF7E6597);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFF7E6597),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFF7E6597),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFEC51CD);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFEC51CD),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFEC51CD),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFFF99D8);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFFF99D8),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFFF99D8),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFF007A3F);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFF007A3F),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFF007A3F),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFF00BF63);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFF00BF63),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFF00BF63),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFBC9C22);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFBC9C22),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFBC9C22),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFFFD51E);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFFFD51E),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFFFD51E),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFC74375);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFC74375),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFC74375),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFE8541D);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFE8541D),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFE8541D),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFFF6260);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFFF6260),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFFF6260),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () async {
                  _model.selectedColor = Color(0xFFD97F76);
                  safeSetState(() {});
                  await widget.onColorConfirmed?.call(
                    Color(0xFFD97F76),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  width: 100.0,
                  height: 100.0,
                  decoration: BoxDecoration(
                    color: Color(0xFFD97F76),
                    borderRadius: BorderRadius.circular(12.0),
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
