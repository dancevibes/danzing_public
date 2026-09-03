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
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'costume_dashboard_model.dart';
export 'costume_dashboard_model.dart';

/// Top bar with dropdown title and plus icon; blank body below for tab
/// content
class CostumeDashboardWidget extends StatefulWidget {
  const CostumeDashboardWidget({
    super.key,
    required this.routineR,
  });

  final RoutinesRecord? routineR;

  static String routeName = 'costumeDashboard';
  static String routePath = '/costumeDashboard';

  @override
  State<CostumeDashboardWidget> createState() => _CostumeDashboardWidgetState();
}

class _CostumeDashboardWidgetState extends State<CostumeDashboardWidget> {
  late CostumeDashboardModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CostumeDashboardModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(12.0, 12.0, 0.0, 0.0),
            child: FlutterFlowIconButton(
              borderRadius: 12.0,
              buttonSize: 40.0,
              fillColor: Color(0x1E1800AD),
              icon: Icon(
                Icons.chevron_left_rounded,
                color: FlutterFlowTheme.of(context).primary,
                size: 20.0,
              ),
              onPressed: () async {
                context.safePop();
              },
            ),
          ),
          actions: [],
          centerTitle: false,
        ),
        body: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(10.0, 0.0, 10.0, 0.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  borderRadius: BorderRadius.circular(12.0),
                  shape: BoxShape.rectangle,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional(-1.0, 0.0),
                      child: Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(20.0, 0.0, 0.0, 0.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: AlignmentDirectional(0.0, -1.0),
                              child: RichText(
                                textScaler: MediaQuery.of(context).textScaler,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '👗 ',
                                      style: TextStyle(),
                                    ),
                                    TextSpan(
                                      text: widget!.routineR!.routineName,
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily: 'Garet',
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            fontSize: 24.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    TextSpan(
                                      text: ' Costume',
                                      style: TextStyle(),
                                    )
                                  ],
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: 'Garet',
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                        fontSize: 24.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                          24.0, 16.0, 24.0, 16.0),
                      child: Container(
                        decoration: BoxDecoration(),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FlutterFlowDropDown<String>(
                              controller: _model.dropDownValueController ??=
                                  FormFieldController<String>(null),
                              options: List<String>.from([
                                'outfit',
                                'accessories',
                                'hairstyle',
                                'makeup',
                                'shoes',
                                'notes'
                              ]),
                              optionLabels: [
                                '👗 Outfits',
                                '📿 Accessories',
                                '🪮 Hairstyle',
                                '💄 Makeup',
                                '👠 Shoes',
                                '📝 Notes'
                              ],
                              onChanged: (val) => safeSetState(
                                  () => _model.dropDownValue = val),
                              width: 230.0,
                              height: 40.0,
                              textStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                    letterSpacing: 0.0,
                                  ),
                              hintText: 'Select a section to view',
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: FlutterFlowTheme.of(context)
                                    .secondaryBackground,
                                size: 24.0,
                              ),
                              fillColor: FlutterFlowTheme.of(context).tertiary,
                              elevation: 5.0,
                              borderColor: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              borderWidth: 2.0,
                              borderRadius: 12.0,
                              margin: EdgeInsetsDirectional.fromSTEB(
                                  12.0, 0.0, 12.0, 0.0),
                              hidesUnderline: true,
                              isOverButton: false,
                              isSearchable: false,
                              isMultiSelect: false,
                            ),
                          ].divide(SizedBox(width: 16.0)),
                        ),
                      ),
                    ),
                    Container(
                      height: 1.0,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).alternate,
                        shape: BoxShape.rectangle,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      FlutterFlowTheme.of(context).primary,
                      FlutterFlowTheme.of(context).secondary
                    ],
                    stops: [0.0, 1.0],
                    begin: AlignmentDirectional(0.0, -1.0),
                    end: AlignmentDirectional(0, 1.0),
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                  shape: BoxShape.rectangle,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(24.0, 0.0, 24.0, 0.0),
                  child: Container(
                    child: Container(
                      width: 0.0,
                      height: 0.0,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: StreamBuilder<List<CostumesRecord>>(
                  stream: queryCostumesRecord(
                    queryBuilder: (costumesRecord) => costumesRecord.where(
                      'routineRef',
                      isEqualTo: widget!.routineR?.reference,
                    ),
                    singleRecord: true,
                  ),
                  builder: (context, snapshot) {
                    // Customize what your widget looks like when it's loading.
                    if (!snapshot.hasData) {
                      return Center(
                        child: LinearProgressIndicator(
                          color: FlutterFlowTheme.of(context).primary,
                        ),
                      );
                    }
                    List<CostumesRecord> columnCostumesRecordList =
                        snapshot.data!;
                    // Return an empty Container when the item does not exist.
                    if (snapshot.data!.isEmpty) {
                      return Container();
                    }
                    final columnCostumesRecord =
                        columnCostumesRecordList.isNotEmpty
                            ? columnCostumesRecordList.first
                            : null;

                    return SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (_model.dropDownValue == 'outfit')
                            wrapWithModel(
                              model: _model.viewOutfit1Model,
                              updateCallback: () => safeSetState(() {}),
                              child: ViewOutfit1Widget(
                                costumeR: columnCostumesRecord!,
                                routineR: widget!.routineR!,
                              ),
                            ),
                          if (_model.dropDownValue == 'accessories')
                            wrapWithModel(
                              model: _model.viewOutfit2Model,
                              updateCallback: () => safeSetState(() {}),
                              child: ViewOutfit2Widget(
                                costumeR: columnCostumesRecord!,
                                routineR: widget!.routineR!,
                              ),
                            ),
                          if (_model.dropDownValue == 'hairstyle')
                            wrapWithModel(
                              model: _model.viewOutfit3Model,
                              updateCallback: () => safeSetState(() {}),
                              child: ViewOutfit3Widget(
                                costumeR: columnCostumesRecord!,
                                routineR: widget!.routineR!,
                              ),
                            ),
                          if (_model.dropDownValue == 'makeup')
                            wrapWithModel(
                              model: _model.viewOutfit4Model,
                              updateCallback: () => safeSetState(() {}),
                              child: ViewOutfit4Widget(
                                costumeR: columnCostumesRecord!,
                                routineR: widget!.routineR!,
                              ),
                            ),
                          if (_model.dropDownValue == 'shoes')
                            wrapWithModel(
                              model: _model.viewOutfit5Model,
                              updateCallback: () => safeSetState(() {}),
                              child: ViewOutfit5Widget(
                                costumeR: columnCostumesRecord!,
                                routineR: widget!.routineR!,
                              ),
                            ),
                          if (_model.dropDownValue == 'notes')
                            wrapWithModel(
                              model: _model.viewOutfit6Model,
                              updateCallback: () => safeSetState(() {}),
                              child: ViewOutfit6Widget(
                                routineR: widget!.routineR!,
                                costumeR: columnCostumesRecord!,
                              ),
                            ),
                          if (_model.dropDownValue == null ||
                              _model.dropDownValue == '')
                            Expanded(
                              child: wrapWithModel(
                                model: _model.costumeEmptyStateModel,
                                updateCallback: () => safeSetState(() {}),
                                child: CostumeEmptyStateWidget(),
                              ),
                            ),
                        ].divide(SizedBox(height: 24.0)),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
