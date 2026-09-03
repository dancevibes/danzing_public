import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/components/routines_empty_state/routines_empty_state_widget.dart';
import '/corrections_feature/add_correction_item/add_correction_item_widget.dart';
import '/corrections_feature/dancer_names/dancer_names_widget.dart';
import '/corrections_feature/edit_correction_item/edit_correction_item_widget.dart';
import '/corrections_feature/tag_dancers/tag_dancers_widget.dart';
import '/files_feature/music_widget/music_widget_widget.dart';
import '/files_feature/play_widget/play_widget_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'view_correction_items_page_widget.dart'
    show ViewCorrectionItemsPageWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ViewCorrectionItemsPageModel
    extends FlutterFlowModel<ViewCorrectionItemsPageWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for Checkbox widget.
  Map<CorrectionItemRecord, bool> checkboxValueMap = {};
  List<CorrectionItemRecord> get checkboxCheckedItems =>
      checkboxValueMap.entries.where((e) => e.value).map((e) => e.key).toList();

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
