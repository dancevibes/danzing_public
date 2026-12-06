import 'dart:async';
import 'dart:convert';

import 'serialization_util.dart';

import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '../../flutter_flow/flutter_flow_util.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../index.dart';
import '../../main.dart';

final _handledMessageIds = <String?>{};

class PushNotificationsHandler extends StatefulWidget {
  const PushNotificationsHandler({Key? key, required this.child})
      : super(key: key);

  final Widget child;

  @override
  _PushNotificationsHandlerState createState() =>
      _PushNotificationsHandlerState();
}

class _PushNotificationsHandlerState extends State<PushNotificationsHandler> {
  bool _loading = false;

  Future handleOpenedPushNotification() async {
    if (isWeb) {
      return;
    }

    final notification = await FirebaseMessaging.instance.getInitialMessage();
    if (notification != null) {
      await _handlePushNotification(notification);
    }
    FirebaseMessaging.onMessageOpenedApp.listen(_handlePushNotification);
  }

  Future _handlePushNotification(RemoteMessage message) async {
    if (_handledMessageIds.contains(message.messageId)) {
      return;
    }
    _handledMessageIds.add(message.messageId);

    await _handlePushNotificationData(message.data);
  }

  Future _handlePushNotificationData(Map<String, dynamic> messageData) async {
    safeSetState(() => _loading = true);
    final initialPageName = messageData['initialPageName'] as String;
    try {
      final initialParameterData = getInitialParameterData(messageData);
      final parametersBuilder = parametersBuilderMap[initialPageName];
      if (parametersBuilder != null) {
        final parameterData = await parametersBuilder(initialParameterData);
        if (mounted) {
          context.pushNamed(
            initialPageName,
            pathParameters: parameterData.pathParameters,
            extra: parameterData.extra,
          );
        } else {
          appNavigatorKey.currentContext?.pushNamed(
            initialPageName,
            pathParameters: parameterData.pathParameters,
            extra: parameterData.extra,
          );
        }
      }
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied' || error.code == 'not-found') {
        final fallback = switch (initialPageName) {
          'EventDetails' => CalendarWidget.routeName,
          'ViewCorrectionItemsPage' => DanceRoutinesCorrectionsPageWidget.routeName,
          'RoutineFilesPage' => FileStoragePageWidget.routeName,
          _ => HomePageWidget.routeName,
        };
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('This notification content is no longer available.'),
            ),
          );
          context.pushNamed(fallback);
        }
      } else {
        print('Error opening notification: $error');
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      safeSetState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      handleOpenedPushNotification();
    });
  }

  @override
  Widget build(BuildContext context) => _loading
      ? Container(
          color: Colors.transparent,
          child: Image.asset(
            'assets/images/DZ_misc_app_screens.gif',
            fit: BoxFit.cover,
          ),
        )
      : widget.child;
}

class ParameterData {
  const ParameterData(
      {this.requiredParams = const {}, this.allParams = const {}});
  final Map<String, String?> requiredParams;
  final Map<String, dynamic> allParams;

  Map<String, String> get pathParameters => Map.fromEntries(
        requiredParams.entries
            .where((e) => e.value != null)
            .map((e) => MapEntry(e.key, e.value!)),
      );
  Map<String, dynamic> get extra => Map.fromEntries(
        allParams.entries.where((e) => e.value != null),
      );

  static Future<ParameterData> Function(Map<String, dynamic>) none() =>
      (data) async => ParameterData();
}

final parametersBuilderMap =
    <String, Future<ParameterData> Function(Map<String, dynamic>)>{
  'HomePage': ParameterData.none(),
  'LogInPage': ParameterData.none(),
  'OnboardingChoice': ParameterData.none(),
  'StudioSetupPage': ParameterData.none(),
  'StudioAdminSignUp': ParameterData.none(),
  'AddTeamAdminPage': ParameterData.none(),
  'TeamSetupPage': ParameterData.none(),
  'IndependentSignUp': ParameterData.none(),
  'IndependentSetupPage': ParameterData.none(),
  'CreateRoutinePage': (data) async => ParameterData(
        allParams: {
          'isClass': getParameter<bool>(data, 'isClass'),
        },
      ),
  'DanceRoutinesCorrectionsPage': ParameterData.none(),
  'RoutineDetailsPage': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'audioUrl': getParameter<String>(data, 'audioUrl'),
        },
      ),
  'CreateCorrectionSessionPage': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'audioUrl': getParameter<String>(data, 'audioUrl'),
        },
      ),
  'ViewCorrectionItemsPage': (data) async => ParameterData(
        allParams: {
          'sessionRef': getParameter<DocumentReference>(data, 'sessionRef'),
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'audioUrl': getParameter<String>(data, 'audioUrl'),
        },
      ),
  'uploadAudio': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'uploadSource': getParameter<String>(data, 'uploadSource'),
        },
      ),
  'FileStoragePage': ParameterData.none(),
  'RoutineFilesPage': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'filesRef': getParameter<DocumentReference>(data, 'filesRef'),
          'musicAudio': getParameter<String>(data, 'musicAudio'),
          'musicName': getParameter<String>(data, 'musicName'),
          'files': await getDocumentParameter<FilesRecord>(
              data, 'files', FilesRecord.fromSnapshot),
        },
      ),
  'VideoPlayerPage': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'videoURL': getParameter<String>(data, 'videoURL'),
          'videoName': getParameter<String>(data, 'videoName'),
          'fileRef': getParameter<DocumentReference>(data, 'fileRef'),
          'isClass': getParameter<bool>(data, 'isClass'),
        },
      ),
  'AudioPlayerPage': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'audioURL': getParameter<String>(data, 'audioURL'),
          'audioName': getParameter<String>(data, 'audioName'),
          'fileRef': getParameter<DocumentReference>(data, 'fileRef'),
        },
      ),
  'Error404Page': ParameterData.none(),
  'DancerSettings': ParameterData.none(),
  'AddTeamMembersPage': ParameterData.none(),
  'TeamMemberSignUp': ParameterData.none(),
  'AddTeamMembersPage2': ParameterData.none(),
  'PasswordReset': ParameterData.none(),
  'editRoutinePage': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'routineName': getParameter<String>(data, 'routineName'),
          'color': getParameter<Color>(data, 'color'),
        },
      ),
  'onboardingSelection': ParameterData.none(),
  'parentSelection': (data) async => ParameterData(
        allParams: {
          'teamRef': getParameter<DocumentReference>(data, 'teamRef'),
        },
      ),
  'ArchiveHome': (data) async => ParameterData(
        allParams: {
          'filesRef': getParameter<DocumentReference>(data, 'filesRef'),
        },
      ),
  'ArchiveRoutine': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'filesRef': getParameter<DocumentReference>(data, 'filesRef'),
          'musicAudio': getParameter<String>(data, 'musicAudio'),
          'musicName': getParameter<String>(data, 'musicName'),
          'musicPath': getParameter<String>(data, 'musicPath'),
          'routineName': getParameter<String>(data, 'routineName'),
        },
      ),
  'ParentSettings': ParameterData.none(),
  'TeacherSettings': ParameterData.none(),
  'AdminSettings': ParameterData.none(),
  'ClassFilesPage': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'filesRef': getParameter<DocumentReference>(data, 'filesRef'),
          'files': await getDocumentParameter<FilesRecord>(
              data, 'files', FilesRecord.fromSnapshot),
        },
      ),
  'uploadVideo': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'isClass': getParameter<bool>(data, 'isClass'),
          'uploadSource': getParameter<String>(data, 'uploadSource'),
        },
      ),
  'uploadRecording': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'uploadSource': getParameter<String>(data, 'uploadSource'),
        },
      ),
  'DiariesHome': ParameterData.none(),
  'ViewNotes': (data) async => ParameterData(
        allParams: {
          'noteRef': await getDocumentParameter<NotesRecord>(
              data, 'noteRef', NotesRecord.fromSnapshot),
        },
      ),
  'RecordNotes': ParameterData.none(),
  'RecordingPlayer': (data) async => ParameterData(
        allParams: {
          'noteRef': await getDocumentParameter<NotesRecord>(
              data, 'noteRef', NotesRecord.fromSnapshot),
          'notesRef': getParameter<DocumentReference>(data, 'notesRef'),
        },
      ),
  'dancerCorrections': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'audioUrl': getParameter<String>(data, 'audioUrl'),
        },
      ),
  'RoutineBrief': (data) async => ParameterData(
        allParams: {
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
          'routineName': getParameter<String>(data, 'routineName'),
          'color': getParameter<Color>(data, 'color'),
        },
      ),
  'Calendar': ParameterData.none(),
  'AddEvent': ParameterData.none(),
  'EventDetails': (data) async => ParameterData(
        allParams: {
          'eventR': await getDocumentParameter<TimelineEventsRecord>(
              data, 'eventR', TimelineEventsRecord.fromSnapshot),
          'openEventBoard': getParameter<bool>(data, 'openEventBoard'),
        },
      ),
  'createCostume': (data) async => ParameterData(
        allParams: {
          'routineR': await getDocumentParameter<RoutinesRecord>(
              data, 'routineR', RoutinesRecord.fromSnapshot),
          'routineRef': getParameter<DocumentReference>(data, 'routineRef'),
        },
      ),
  'costumeDashboard': (data) async => ParameterData(
        allParams: {
          'routineR': await getDocumentParameter<RoutinesRecord>(
              data, 'routineR', RoutinesRecord.fromSnapshot),
        },
      ),
  'EditEvent': (data) async => ParameterData(
        allParams: {
          'eventR': await getDocumentParameter<TimelineEventsRecord>(
              data, 'eventR', TimelineEventsRecord.fromSnapshot),
        },
      ),
};

Map<String, dynamic> getInitialParameterData(Map<String, dynamic> data) {
  try {
    final parameterDataStr = data['parameterData'];
    if (parameterDataStr == null ||
        parameterDataStr is! String ||
        parameterDataStr.isEmpty) {
      return {};
    }
    return jsonDecode(parameterDataStr) as Map<String, dynamic>;
  } catch (e) {
    print('Error parsing parameter data: $e');
    return {};
  }
}
