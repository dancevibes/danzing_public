import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/notifications/notification_service.dart';
import '/flutter_flow/flutter_flow_choice_chips.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'add_correction_item_model.dart';
export 'add_correction_item_model.dart';

class AddCorrectionItemWidget extends StatefulWidget {
  const AddCorrectionItemWidget({
    super.key,
    required this.sessionRef,
    required this.routineR,
  });

  final DocumentReference? sessionRef;
  final RoutinesRecord? routineR;

  @override
  State<AddCorrectionItemWidget> createState() =>
      _AddCorrectionItemWidgetState();
}

class _AddCorrectionItemWidgetState extends State<AddCorrectionItemWidget> {
  late AddCorrectionItemModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AddCorrectionItemModel());

    _model.itemTextController ??= TextEditingController();
    _model.itemFocusNode ??= FocusNode();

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
      width: 303.91,
      height: 295.6,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        boxShadow: [
          BoxShadow(
            blurRadius: 24.0,
            color: Color(0xFF450061),
            offset: Offset(0.0, 8.0),
            spreadRadius: 0.0,
          ),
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
          padding: EdgeInsetsDirectional.fromSTEB(30.0, 50.0, 30.0, 10.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Align(
                alignment: AlignmentDirectional(0.0, 0.0),
                child: Container(
                  width: 200.0,
                  child: TextFormField(
                    controller: _model.itemTextController,
                    focusNode: _model.itemFocusNode,
                    autofocus: false,
                    enabled: true,
                    obscureText: false,
                    decoration: InputDecoration(
                      isDense: true,
                      labelStyle: FlutterFlowTheme.of(context).labelMedium
                          .override(fontFamily: 'Garet', letterSpacing: 0.0),
                      hintText: 'Ex: higher leg hold',
                      hintStyle: FlutterFlowTheme.of(context).labelMedium
                          .override(fontFamily: 'Garet', letterSpacing: 0.0),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: FlutterFlowTheme.of(context).secondary,
                          width: 3.0,
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0x00000000),
                          width: 3.0,
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: FlutterFlowTheme.of(context).error,
                          width: 3.0,
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: FlutterFlowTheme.of(context).error,
                          width: 3.0,
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      filled: true,
                      fillColor: FlutterFlowTheme.of(
                        context,
                      ).secondaryBackground,
                    ),
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: 'Garet',
                      letterSpacing: 0.0,
                    ),
                    cursorColor: FlutterFlowTheme.of(context).primaryText,
                    enableInteractiveSelection: true,
                    validator: _model.itemTextControllerValidator.asValidator(
                      context,
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    if (widget!.routineR?.isClass ?? true)
                      FlutterFlowChoiceChips(
                        options: [
                          ChipData('drill', Icons.fitness_center_rounded),
                          ChipData('mindset', Icons.note_add_rounded),
                          ChipData('idea', Icons.lightbulb_rounded),
                        ],
                        onChanged: (val) => safeSetState(
                          () => _model.choiceChipsValue = val?.firstOrNull,
                        ),
                        selectedChipStyle: ChipStyle(
                          backgroundColor: FlutterFlowTheme.of(
                            context,
                          ).tertiary,
                          textStyle: FlutterFlowTheme.of(context).bodyMedium
                              .override(
                                fontFamily: 'Garet',
                                color: FlutterFlowTheme.of(
                                  context,
                                ).secondaryBackground,
                                letterSpacing: 0.0,
                              ),
                          iconColor: FlutterFlowTheme.of(
                            context,
                          ).secondaryBackground,
                          iconSize: 16.0,
                          labelPadding: EdgeInsetsDirectional.fromSTEB(
                            12.0,
                            4.0,
                            12.0,
                            4.0,
                          ),
                          elevation: 0.0,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        unselectedChipStyle: ChipStyle(
                          backgroundColor: FlutterFlowTheme.of(
                            context,
                          ).secondaryBackground,
                          textStyle: FlutterFlowTheme.of(context).bodyMedium
                              .override(
                                fontFamily: 'Garet',
                                color: FlutterFlowTheme.of(
                                  context,
                                ).secondaryText,
                                letterSpacing: 0.0,
                              ),
                          iconColor: FlutterFlowTheme.of(context).primaryText,
                          iconSize: 16.0,
                          labelPadding: EdgeInsetsDirectional.fromSTEB(
                            12.0,
                            4.0,
                            12.0,
                            4.0,
                          ),
                          elevation: 0.0,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        chipSpacing: 8.0,
                        rowSpacing: 8.0,
                        multiselect: false,
                        alignment: WrapAlignment.start,
                        controller: _model.choiceChipsValueController ??=
                            FormFieldController<List<String>>([]),
                        wrapped: false,
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(10.0, 10.0, 10.0, 10.0),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 20.0,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 8.0,
                            color: Color(0xFF660012),
                            offset: Offset(0.0, 4.0),
                            spreadRadius: 0.0,
                          ),
                        ],
                      ),
                      child: FFButtonWidget(
                        onPressed: () async {
                          context.safePop();
                        },
                        text: 'Cancel',
                        options: FFButtonOptions(
                          height: 40.0,
                          padding: EdgeInsetsDirectional.fromSTEB(
                            16.0,
                            0.0,
                            16.0,
                            0.0,
                          ),
                          iconPadding: EdgeInsetsDirectional.fromSTEB(
                            0.0,
                            0.0,
                            0.0,
                            0.0,
                          ),
                          color: FlutterFlowTheme.of(context).error,
                          textStyle: FlutterFlowTheme.of(context).titleSmall
                              .override(
                                fontFamily: 'Garet',
                                color: Colors.white,
                                fontSize: 14.0,
                                letterSpacing: 0.0,
                              ),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 8.0,
                            color: Color(0xFF0B005A),
                            offset: Offset(0.0, 4.0),
                            spreadRadius: 0.0,
                          ),
                        ],
                      ),
                      child: FFButtonWidget(
                        onPressed: () async {
                          if (_model.itemTextController.text == null ||
                              _model.itemTextController.text == '') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Please enter your correction.',
                                  style: TextStyle(
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).secondaryBackground,
                                  ),
                                ),
                                duration: Duration(milliseconds: 4000),
                                backgroundColor: FlutterFlowTheme.of(
                                  context,
                                ).error,
                              ),
                            );
                          } else {
                            final itemRef = CorrectionItemRecord.collection
                                .doc();
                            await itemRef.set(
                              createCorrectionItemRecordData(
                                sessionRef: widget!.sessionRef,
                                correctionText: _model.itemTextController.text,
                                isDone: false,
                                createdBy: currentUserReference,
                                noteType: _model.choiceChipsValue,
                              ),
                            );

                            await widget!.sessionRef!.update({
                              ...mapToFirestore({
                                'correctionCount': FieldValue.increment(1.0),
                              }),
                            });
                            await notifyCorrectionCreated(
                              sessionRef: widget!.sessionRef!,
                              itemRefs: [itemRef],
                            );
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Correction added!',
                                  style: TextStyle(
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).secondaryBackground,
                                  ),
                                ),
                                duration: Duration(milliseconds: 4000),
                                backgroundColor: FlutterFlowTheme.of(
                                  context,
                                ).success,
                              ),
                            );
                          }
                        },
                        text: 'Save',
                        options: FFButtonOptions(
                          height: 40.0,
                          padding: EdgeInsetsDirectional.fromSTEB(
                            16.0,
                            0.0,
                            16.0,
                            0.0,
                          ),
                          iconPadding: EdgeInsetsDirectional.fromSTEB(
                            0.0,
                            0.0,
                            0.0,
                            0.0,
                          ),
                          color: FlutterFlowTheme.of(context).primary,
                          textStyle: FlutterFlowTheme.of(context).titleSmall
                              .override(
                                fontFamily: 'Garet',
                                color: Colors.white,
                                fontSize: 14.0,
                                letterSpacing: 0.0,
                              ),
                          elevation: 0.0,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ].divide(SizedBox(height: 10.0)),
          ),
        ),
      ),
    );
  }
}
