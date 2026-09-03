import '/components/review_slide/review_slide_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'onboarding_choice_widget.dart' show OnboardingChoiceWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class OnboardingChoiceModel extends FlutterFlowModel<OnboardingChoiceWidget> {
  ///  State fields for stateful widgets in this page.

  // Model for reviewSlide component.
  late ReviewSlideModel reviewSlideModel;

  @override
  void initState(BuildContext context) {
    reviewSlideModel = createModel(context, () => ReviewSlideModel());
  }

  @override
  void dispose() {
    reviewSlideModel.dispose();
  }
}
