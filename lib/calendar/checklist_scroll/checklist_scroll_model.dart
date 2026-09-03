import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/old_cal/class_checklist/class_checklist_widget.dart';
import '/old_cal/comp_checklist/comp_checklist_widget.dart';
import '/old_cal/convention_checklist/convention_checklist_widget.dart';
import '/old_cal/photoshoot_checklist/photoshoot_checklist_widget.dart';
import '/flutter_flow/random_data_util.dart' as random_data;
import 'checklist_scroll_widget.dart' show ChecklistScrollWidget;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ChecklistScrollModel extends FlutterFlowModel<ChecklistScrollWidget> {
  ///  State fields for stateful widgets in this component.

  // State field(s) for Carousel widget.
  CarouselSliderController? carouselController;
  int carouselCurrentIndex = 0;

  // Model for classChecklist component.
  late ClassChecklistModel classChecklistModel;
  // Model for compChecklist component.
  late CompChecklistModel compChecklistModel;
  // Model for conventionChecklist component.
  late ConventionChecklistModel conventionChecklistModel;
  // Model for photoshootChecklist component.
  late PhotoshootChecklistModel photoshootChecklistModel;

  @override
  void initState(BuildContext context) {
    classChecklistModel = createModel(context, () => ClassChecklistModel());
    compChecklistModel = createModel(context, () => CompChecklistModel());
    conventionChecklistModel =
        createModel(context, () => ConventionChecklistModel());
    photoshootChecklistModel =
        createModel(context, () => PhotoshootChecklistModel());
  }

  @override
  void dispose() {
    classChecklistModel.dispose();
    compChecklistModel.dispose();
    conventionChecklistModel.dispose();
    photoshootChecklistModel.dispose();
  }
}
