import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_choice_chips.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'edit_vid_name_model.dart';
export 'edit_vid_name_model.dart';

class EditVidNameWidget extends StatefulWidget {
  const EditVidNameWidget({
    super.key,
    required this.fileName,
    required this.filePath,
    required this.videoUrl,
    required this.filesRef,
    this.isClass,
  });

  /// vid name
  final String? fileName;

  final String? filePath;
  final String? videoUrl;
  final DocumentReference? filesRef;
  final bool? isClass;

  @override
  State<EditVidNameWidget> createState() => _EditVidNameWidgetState();
}

class _EditVidNameWidgetState extends State<EditVidNameWidget> {
  late EditVidNameModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EditVidNameModel());

    // On component load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.file = await FilesRecord.getDocumentOnce(widget!.filesRef!);
      _model.selectedSubFolder = _model.file?.subFolder;
      safeSetState(() {});
    });

    _model.textController ??= TextEditingController(text: widget!.fileName);
    _model.textFieldFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_model.file == null) {
      return const SizedBox(
        width: 350.0,
        height: 295.6,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      width: 350.0,
      height: 295.6,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: FlutterFlowTheme.of(context).secondary,
          width: 2.0,
        ),
      ),
      child: Align(
        alignment: AlignmentDirectional(0.0, 0.0),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(20.0, 20.0, 20.0, 0.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Align(
                alignment: AlignmentDirectional(0.0, 0.0),
                child: Container(
                  width: 200.0,
                  child: TextFormField(
                    controller: _model.textController,
                    focusNode: _model.textFieldFocusNode,
                    autofocus: false,
                    enabled: true,
                    obscureText: false,
                    decoration: InputDecoration(
                      isDense: true,
                      labelStyle: FlutterFlowTheme.of(context).labelMedium
                          .override(fontFamily: 'Garet', letterSpacing: 0.0),
                      hintText: 'TextField',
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
                    validator: _model.textControllerValidator.asValidator(
                      context,
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget!.isClass != true)
                          FlutterFlowChoiceChips(
                            options: [
                              ChipData('choreography'),
                              ChipData('rehearsal'),
                              ChipData('performance'),
                            ],
                            onChanged: (val) async {
                              safeSetState(
                                () =>
                                    _model.choiceChipsValue1 = val?.firstOrNull,
                              );
                              _model.selectedSubFolder =
                                  _model.choiceChipsValue1;
                              safeSetState(() {});

                              await widget!.filesRef!.update(
                                createFilesRecordData(
                                  subFolder: _model.selectedSubFolder,
                                ),
                              );
                            },
                            selectedChipStyle: ChipStyle(
                              backgroundColor: FlutterFlowTheme.of(
                                context,
                              ).cTAs,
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
                              ).primaryBackground,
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
                              iconColor: FlutterFlowTheme.of(
                                context,
                              ).secondaryText,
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
                            initialized: _model.choiceChipsValue1 != null,
                            alignment: WrapAlignment.start,
                            controller: _model.choiceChipsValueController1 ??=
                                FormFieldController<List<String>>([
                                  _model.file!.subFolder,
                                ]),
                            wrapped: false,
                          ),
                      ].divide(SizedBox(width: 10.0)),
                    ),
                  ),
                ].divide(SizedBox(height: 10.0)),
              ),
              if (widget!.isClass != true)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget!.isClass != true)
                        Align(
                          alignment: AlignmentDirectional(0.0, 0.0),
                          child: FlutterFlowChoiceChips(
                            options: [
                              ChipData('mark', Icons.draw_rounded),
                              ChipData('walkthrough', Icons.spoke_outlined),
                              ChipData('full out', Icons.bolt_rounded),
                            ],
                            onChanged: (val) async {
                              safeSetState(
                                () =>
                                    _model.choiceChipsValue2 = val?.firstOrNull,
                              );
                              await widget!.filesRef!.update(
                                createFilesRecordData(
                                  vidClassify: _model.choiceChipsValue2,
                                ),
                              );
                            },
                            selectedChipStyle: ChipStyle(
                              backgroundColor: FlutterFlowTheme.of(
                                context,
                              ).tertiary,
                              textStyle: FlutterFlowTheme.of(context).bodyMedium
                                  .override(
                                    fontFamily: 'Garet',
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).primaryBackground,
                                    letterSpacing: 0.0,
                                  ),
                              iconColor: FlutterFlowTheme.of(context).secondary,
                              iconSize: 16.0,
                              labelPadding: EdgeInsetsDirectional.fromSTEB(
                                12.0,
                                4.0,
                                12.0,
                                4.0,
                              ),
                              elevation: 0.0,
                              borderColor: FlutterFlowTheme.of(
                                context,
                              ).primaryBackground,
                              borderRadius: BorderRadius.circular(12.0),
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
                              borderColor: FlutterFlowTheme.of(
                                context,
                              ).secondaryBackground,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            chipSpacing: 8.0,
                            rowSpacing: 8.0,
                            multiselect: false,
                            alignment: WrapAlignment.start,
                            controller: _model.choiceChipsValueController2 ??=
                                FormFieldController<List<String>>([]),
                            wrapped: false,
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0.0, 10.0, 0.0, 0.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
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
                                letterSpacing: 0.0,
                              ),
                          elevation: 0.0,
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
                          if (widget!.fileName == null ||
                              widget!.fileName == '') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Please enter the new file name.',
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
                            await widget!.filesRef!.update(
                              createFilesRecordData(
                                fileName: _model.textController.text,
                              ),
                            );
                            context.safePop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'File updated!',
                                  style: TextStyle(
                                    color: FlutterFlowTheme.of(
                                      context,
                                    ).primaryText,
                                  ),
                                ),
                                duration: Duration(milliseconds: 4000),
                                backgroundColor: FlutterFlowTheme.of(
                                  context,
                                ).success,
                              ),
                            );
                          }

                          Navigator.pop(context);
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
                                letterSpacing: 0.0,
                              ),
                          elevation: 0.0,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ].divide(SizedBox(width: 20.0)),
                ),
              ),
            ].divide(SizedBox(height: 10.0)),
          ),
        ),
      ),
    );
  }
}
