import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/old_cal/class_checklist/class_checklist_widget.dart';
import '/old_cal/comp_checklist/comp_checklist_widget.dart';
import '/old_cal/convention_checklist/convention_checklist_widget.dart';
import '/old_cal/photoshoot_checklist/photoshoot_checklist_widget.dart';
import '/flutter_flow/random_data_util.dart' as random_data;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'checklist_scroll_model.dart';
export 'checklist_scroll_model.dart';

class ChecklistScrollWidget extends StatefulWidget {
  const ChecklistScrollWidget({super.key});

  @override
  State<ChecklistScrollWidget> createState() => _ChecklistScrollWidgetState();
}

class _ChecklistScrollWidgetState extends State<ChecklistScrollWidget> {
  late ChecklistScrollModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ChecklistScrollModel());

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
      child: Container(
        width: 300.0,
        height: 300.0,
        child: CarouselSlider(
          items: [
            Align(
              alignment: AlignmentDirectional(0.0, 0.0),
              child: wrapWithModel(
                model: _model.classChecklistModel,
                updateCallback: () => safeSetState(() {}),
                child: ClassChecklistWidget(),
              ),
            ),
            Align(
              alignment: AlignmentDirectional(0.0, 0.0),
              child: wrapWithModel(
                model: _model.compChecklistModel,
                updateCallback: () => safeSetState(() {}),
                child: CompChecklistWidget(),
              ),
            ),
            Align(
              alignment: AlignmentDirectional(0.0, 0.0),
              child: wrapWithModel(
                model: _model.conventionChecklistModel,
                updateCallback: () => safeSetState(() {}),
                child: ConventionChecklistWidget(),
              ),
            ),
            Align(
              alignment: AlignmentDirectional(0.0, 0.0),
              child: wrapWithModel(
                model: _model.photoshootChecklistModel,
                updateCallback: () => safeSetState(() {}),
                child: PhotoshootChecklistWidget(),
              ),
            ),
          ],
          carouselController: _model.carouselController ??=
              CarouselSliderController(),
          options: CarouselOptions(
            initialPage: max(
                0,
                min(
                    valueOrDefault<int>(
                      random_data.randomInteger(0, 3),
                      0,
                    ),
                    3)),
            viewportFraction: 0.8,
            disableCenter: true,
            enlargeCenterPage: true,
            enlargeFactor: 0.15,
            enableInfiniteScroll: true,
            scrollDirection: Axis.horizontal,
            autoPlay: false,
            onPageChanged: (index, _) => _model.carouselCurrentIndex = index,
          ),
        ),
      ),
    );
  }
}
