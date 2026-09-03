import '/backend/backend.dart';
import '/components/costume_empty_state/costume_empty_state_widget.dart';
import '/costumes/view_outfit1/view_outfit1_widget.dart';
import '/costumes/view_outfit2/view_outfit2_widget.dart';
import '/costumes/view_outfit3/view_outfit3_widget.dart';
import '/costumes/view_outfit4/view_outfit4_widget.dart';
import '/costumes/view_outfit5/view_outfit5_widget.dart';
import '/costumes/view_outfit6/view_outfit6_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import 'costume_dashboard_widget.dart' show CostumeDashboardWidget;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CostumeDashboardModel extends FlutterFlowModel<CostumeDashboardWidget> {
  ///  Local state fields for this page.

  DateTime? rangeStart;

  DateTime? rangeEnd;

  ///  State fields for stateful widgets in this page.

  // State field(s) for DropDown widget.
  String? dropDownValue;
  FormFieldController<String>? dropDownValueController;
  // Model for viewOutfit1 component.
  late ViewOutfit1Model viewOutfit1Model;
  // Model for viewOutfit2 component.
  late ViewOutfit2Model viewOutfit2Model;
  // Model for viewOutfit3 component.
  late ViewOutfit3Model viewOutfit3Model;
  // Model for viewOutfit4 component.
  late ViewOutfit4Model viewOutfit4Model;
  // Model for viewOutfit5 component.
  late ViewOutfit5Model viewOutfit5Model;
  // Model for viewOutfit6 component.
  late ViewOutfit6Model viewOutfit6Model;
  // Model for costume_empty_state component.
  late CostumeEmptyStateModel costumeEmptyStateModel;

  @override
  void initState(BuildContext context) {
    viewOutfit1Model = createModel(context, () => ViewOutfit1Model());
    viewOutfit2Model = createModel(context, () => ViewOutfit2Model());
    viewOutfit3Model = createModel(context, () => ViewOutfit3Model());
    viewOutfit4Model = createModel(context, () => ViewOutfit4Model());
    viewOutfit5Model = createModel(context, () => ViewOutfit5Model());
    viewOutfit6Model = createModel(context, () => ViewOutfit6Model());
    costumeEmptyStateModel =
        createModel(context, () => CostumeEmptyStateModel());
  }

  @override
  void dispose() {
    viewOutfit1Model.dispose();
    viewOutfit2Model.dispose();
    viewOutfit3Model.dispose();
    viewOutfit4Model.dispose();
    viewOutfit5Model.dispose();
    viewOutfit6Model.dispose();
    costumeEmptyStateModel.dispose();
  }
}
