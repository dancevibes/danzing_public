import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'tdc_model.dart';
export 'tdc_model.dart';

class TdcWidget extends StatefulWidget {
  const TdcWidget({super.key});

  @override
  State<TdcWidget> createState() => _TdcWidgetState();
}

class _TdcWidgetState extends State<TdcWidget> {
  late TdcModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => TdcModel());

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
      height: 200.0,
      child: custom_widgets.DanceCircleWave(
        width: 500.0,
        height: 200.0,
      ),
    );
  }
}
