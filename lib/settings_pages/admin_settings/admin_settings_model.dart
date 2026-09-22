import '/acct_setup/user_role/user_role_widget.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/components/deletion_feedback/deletion_feedback_widget.dart';
import '/components/loading_overlay/loading_overlay_widget.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import '/pages/profile_info/profile_info_widget.dart';
import 'dart:math';
import 'dart:ui';
import '/index.dart';
import 'admin_settings_widget.dart' show AdminSettingsWidget;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class AdminSettingsModel extends FlutterFlowModel<AdminSettingsWidget> {
  ///  Local state fields for this page.

  bool bugOpen = true;

  bool featureOpen = true;

  bool profileOpen = true;

  bool passwordOpen = true;

  String profilePhotoUrl =
      'https://firebasestorage.googleapis.com/v0/b/danzing-4ee46.firebasestorage.app/o/users%2FDEy94huLSpfM0Ee3TedCuQT1Fqf2%2Fuploads%2F558-600x600.jpg?alt=media&token=6a557810-4a97-4be9-89ac-ec182f883eeb';

  String logoUrl2 =
      'https://firebasestorage.googleapis.com/v0/b/danzing-4ee46.firebasestorage.app/o/users%2FDEy94huLSpfM0Ee3TedCuQT1Fqf2%2Fuploads%2F558-600x600.jpg?alt=media&token=6a557810-4a97-4be9-89ac-ec182f883eeb';

  bool? teamOpen = false;

  ///  State fields for stateful widgets in this page.

  final formKey3 = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  final formKey1 = GlobalKey<FormState>();
  // Stores action output result for [Backend Call - Read Document] action in AdminSettings widget.
  UsersRecord? userDetails2;
  // State field(s) for currentPassword widget.
  FocusNode? currentPasswordFocusNode;
  TextEditingController? currentPasswordTextController;
  late bool currentPasswordVisibility;
  String? Function(BuildContext, String?)?
      currentPasswordTextControllerValidator;
  // State field(s) for newPassword widget.
  FocusNode? newPasswordFocusNode;
  TextEditingController? newPasswordTextController;
  late bool newPasswordVisibility;
  String? Function(BuildContext, String?)? newPasswordTextControllerValidator;
  String? _newPasswordTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'New Password is required';
    }

    return null;
  }

  // Stores action output result for [Validate Form] action in Button widget.
  bool? form1;
  // State field(s) for emailAddress widget.
  FocusNode? emailAddressFocusNode1;
  TextEditingController? emailAddressTextController1;
  String? Function(BuildContext, String?)? emailAddressTextController1Validator;
  // Stores action output result for [Validate Form] action in emailAddress widget.
  bool? form2;
  // State field(s) for displayName widget.
  FocusNode? displayNameFocusNode;
  TextEditingController? displayNameTextController;
  String? Function(BuildContext, String?)? displayNameTextControllerValidator;
  // Stores action output result for [Validate Form] action in displayName widget.
  bool? form3;
  bool isDataUploading_uploadData1ai66 = false;
  FFUploadedFile uploadedLocalFile_uploadData1ai66 =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadData1ai66 = '';

  TeamsRecord? containerPreviousSnapshot;
  // State field(s) for emailAddress widget.
  FocusNode? emailAddressFocusNode2;
  TextEditingController? emailAddressTextController2;
  String? Function(BuildContext, String?)? emailAddressTextController2Validator;
  bool isDataUploading_uploadData1ai68 = false;
  FFUploadedFile uploadedLocalFile_uploadData1ai68 =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadData1ai68 = '';

  // Stores action output result for [Validate Form] action in Button widget.
  bool? form;

  @override
  void initState(BuildContext context) {
    currentPasswordVisibility = false;
    newPasswordVisibility = false;
    newPasswordTextControllerValidator = _newPasswordTextControllerValidator;
  }

  @override
  void dispose() {
    currentPasswordFocusNode?.dispose();
    currentPasswordTextController?.dispose();

    newPasswordFocusNode?.dispose();
    newPasswordTextController?.dispose();

    emailAddressFocusNode1?.dispose();
    emailAddressTextController1?.dispose();

    displayNameFocusNode?.dispose();
    displayNameTextController?.dispose();

    emailAddressFocusNode2?.dispose();
    emailAddressTextController2?.dispose();
  }
}
