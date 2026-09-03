import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'archive_empty_state_model.dart';
export 'archive_empty_state_model.dart';

class ArchiveEmptyStateWidget extends StatefulWidget {
  const ArchiveEmptyStateWidget({super.key});

  @override
  State<ArchiveEmptyStateWidget> createState() =>
      _ArchiveEmptyStateWidgetState();
}

class _ArchiveEmptyStateWidgetState extends State<ArchiveEmptyStateWidget> {
  late ArchiveEmptyStateModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ArchiveEmptyStateModel());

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
            InkWell(
              splashColor: Colors.transparent,
              focusColor: Colors.transparent,
              hoverColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onTap: () async {
                await launchURL(
                    'https://www.instagram.com/dancevibes.official/');
              },
              child: Lottie.asset(
                'assets/jsons/DanceVibes_EmptyState.json',
                width: 80.0,
                height: 80.0,
                fit: BoxFit.contain,
                animate: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
