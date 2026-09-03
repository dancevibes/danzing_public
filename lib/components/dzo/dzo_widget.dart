import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dzo_model.dart';
export 'dzo_model.dart';

class DzoWidget extends StatefulWidget {
  const DzoWidget({super.key});

  @override
  State<DzoWidget> createState() => _DzoWidgetState();
}

class _DzoWidgetState extends State<DzoWidget> {
  late DzoModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DzoModel());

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
      child: custom_widgets.DanZingOGWave(
        width: 500.0,
        height: 200.0,
      ),
    );
  }
}
