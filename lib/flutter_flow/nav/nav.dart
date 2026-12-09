import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';

import '/auth/base_auth_user_provider.dart';

import '/backend/push_notifications/push_notifications_handler.dart'
    show PushNotificationsHandler;
import '/main.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/audio_features.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'serialization_util.dart';

import '/index.dart';

export 'package:go_router/go_router.dart';
export 'serialization_util.dart';

const kTransitionInfoKey = '__transition_info__';

GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class AppStateNotifier extends ChangeNotifier {
  AppStateNotifier._();

  static AppStateNotifier? _instance;
  static AppStateNotifier get instance => _instance ??= AppStateNotifier._();

  BaseAuthUser? initialUser;
  BaseAuthUser? user;
  bool showSplashImage = true;
  String? _redirectLocation;

  /// Determines whether the app will refresh and build again when a sign
  /// in or sign out happens. This is useful when the app is launched or
  /// on an unexpected logout. However, this must be turned off when we
  /// intend to sign in/out and then navigate or perform any actions after.
  /// Otherwise, this will trigger a refresh and interrupt the action(s).
  bool notifyOnAuthChange = true;

  bool get loading => user == null || showSplashImage;
  bool get loggedIn => user?.loggedIn ?? false;
  bool get initiallyLoggedIn => initialUser?.loggedIn ?? false;
  bool get shouldRedirect => loggedIn && _redirectLocation != null;

  String getRedirectLocation() => _redirectLocation!;
  bool hasRedirect() => _redirectLocation != null;
  void setRedirectLocationIfUnset(String loc) => _redirectLocation ??= loc;
  void clearRedirectLocation() => _redirectLocation = null;

  /// Mark as not needing to notify on a sign in / out when we intend
  /// to perform subsequent actions (such as navigation) afterwards.
  void updateNotifyOnAuthChange(bool notify) => notifyOnAuthChange = notify;

  void update(BaseAuthUser newUser) {
    final shouldUpdate =
        user?.uid == null || newUser.uid == null || user?.uid != newUser.uid;
    initialUser ??= newUser;
    user = newUser;
    // Refresh the app on auth change unless explicitly marked otherwise.
    // No need to update unless the user has changed.
    if (notifyOnAuthChange && shouldUpdate) {
      notifyListeners();
    }
    // Once again mark the notifier as needing to update on auth change
    // (in order to catch sign in / out events).
    updateNotifyOnAuthChange(true);
  }

  void stopShowingSplashImage() {
    showSplashImage = false;
    notifyListeners();
  }
}

GoRouter createRouter(AppStateNotifier appStateNotifier) => GoRouter(
      initialLocation: '/',
      debugLogDiagnostics: true,
      refreshListenable: appStateNotifier,
      navigatorKey: appNavigatorKey,
      errorBuilder: (context, state) =>
          appStateNotifier.loggedIn ? NavBarPage() : OnboardingChoiceWidget(),
      routes: [
        FFRoute(
          name: '_initialize',
          path: '/',
          builder: (context, _) => appStateNotifier.loggedIn
              ? NavBarPage()
              : OnboardingChoiceWidget(),
        ),
        FFRoute(
          name: HomePageWidget.routeName,
          path: HomePageWidget.routePath,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'HomePage')
              : HomePageWidget(),
        ),
        FFRoute(
          name: LogInPageWidget.routeName,
          path: LogInPageWidget.routePath,
          builder: (context, params) => LogInPageWidget(),
        ),
        FFRoute(
          name: OnboardingChoiceWidget.routeName,
          path: OnboardingChoiceWidget.routePath,
          builder: (context, params) => OnboardingChoiceWidget(),
        ),
        FFRoute(
          name: StudioSetupPageWidget.routeName,
          path: StudioSetupPageWidget.routePath,
          builder: (context, params) => StudioSetupPageWidget(),
        ),
        FFRoute(
          name: StudioAdminSignUpWidget.routeName,
          path: StudioAdminSignUpWidget.routePath,
          builder: (context, params) => StudioAdminSignUpWidget(),
        ),
        FFRoute(
          name: AddTeamAdminPageWidget.routeName,
          path: AddTeamAdminPageWidget.routePath,
          builder: (context, params) => AddTeamAdminPageWidget(),
        ),
        FFRoute(
          name: TeamSetupPageWidget.routeName,
          path: TeamSetupPageWidget.routePath,
          builder: (context, params) => TeamSetupPageWidget(),
        ),
        FFRoute(
          name: IndependentSignUpWidget.routeName,
          path: IndependentSignUpWidget.routePath,
          builder: (context, params) => IndependentSignUpWidget(),
        ),
        FFRoute(
          name: IndependentSetupPageWidget.routeName,
          path: IndependentSetupPageWidget.routePath,
          builder: (context, params) => IndependentSetupPageWidget(),
        ),
        FFRoute(
          name: CreateRoutinePageWidget.routeName,
          path: CreateRoutinePageWidget.routePath,
          builder: (context, params) => CreateRoutinePageWidget(
            isClass: params.getParam(
              'isClass',
              ParamType.bool,
            ),
          ),
        ),
        FFRoute(
          name: DanceRoutinesCorrectionsPageWidget.routeName,
          path: DanceRoutinesCorrectionsPageWidget.routePath,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'DanceRoutinesCorrectionsPage')
              : DanceRoutinesCorrectionsPageWidget(),
        ),
        FFRoute(
          name: RoutineDetailsPageWidget.routeName,
          path: RoutineDetailsPageWidget.routePath,
          builder: (context, params) => RoutineDetailsPageWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            audioUrl: params.getParam(
              'audioUrl',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: CreateCorrectionSessionPageWidget.routeName,
          path: CreateCorrectionSessionPageWidget.routePath,
          builder: (context, params) => CreateCorrectionSessionPageWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            audioUrl: params.getParam(
              'audioUrl',
              ParamType.String,
            ),
            fileRef: params.getParam(
              'fileRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['files'],
            ),
            videoStartMs: params.getParam(
              'videoStartMs',
              ParamType.int,
            ),
          ),
        ),
        FFRoute(
          name: ViewCorrectionItemsPageWidget.routeName,
          path: ViewCorrectionItemsPageWidget.routePath,
          builder: (context, params) => ViewCorrectionItemsPageWidget(
            sessionRef: params.getParam(
              'sessionRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['FeedbackSession'],
            ),
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            audioUrl: params.getParam(
              'audioUrl',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: UploadAudioWidget.routeName,
          path: UploadAudioWidget.routePath,
          builder: (context, params) => audioPageOrUnavailable(
            UploadAudioWidget(
              routineRef: params.getParam(
                'routineRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['routines'],
              ),
              uploadSource: params.getParam(
                'uploadSource',
                ParamType.String,
              ),
            ),
          ),
        ),
        FFRoute(
          name: FileStoragePageWidget.routeName,
          path: FileStoragePageWidget.routePath,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'FileStoragePage')
              : FileStoragePageWidget(),
        ),
        FFRoute(
          name: RoutineFilesPageWidget.routeName,
          path: RoutineFilesPageWidget.routePath,
          asyncParams: {
            'files': getDoc(['files'], FilesRecord.fromSnapshot),
          },
          builder: (context, params) => RoutineFilesPageWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            filesRef: params.getParam(
              'filesRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['files'],
            ),
            musicAudio: params.getParam(
              'musicAudio',
              ParamType.String,
            ),
            musicName: params.getParam(
              'musicName',
              ParamType.String,
            ),
            files: params.getParam(
              'files',
              ParamType.Document,
            ),
          ),
        ),
        FFRoute(
          name: VideoPlayerPageWidget.routeName,
          path: VideoPlayerPageWidget.routePath,
          builder: (context, params) => VideoPlayerPageWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            videoURL: params.getParam(
              'videoURL',
              ParamType.String,
            ),
            videoName: params.getParam(
              'videoName',
              ParamType.String,
            ),
            fileRef: params.getParam(
              'fileRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['files'],
            ),
            isClass: params.getParam(
              'isClass',
              ParamType.bool,
            ),
          ),
        ),
        FFRoute(
          name: AudioPlayerPageWidget.routeName,
          path: AudioPlayerPageWidget.routePath,
          builder: (context, params) => audioPageOrUnavailable(
            AudioPlayerPageWidget(
              routineRef: params.getParam(
                'routineRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['routines'],
              ),
              audioURL: params.getParam(
                'audioURL',
                ParamType.String,
              ),
              audioName: params.getParam(
                'audioName',
                ParamType.String,
              ),
              fileRef: params.getParam(
                'fileRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['files'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: Error404PageWidget.routeName,
          path: Error404PageWidget.routePath,
          builder: (context, params) => Error404PageWidget(),
        ),
        FFRoute(
          name: DancerSettingsWidget.routeName,
          path: DancerSettingsWidget.routePath,
          builder: (context, params) => DancerSettingsWidget(),
        ),
        FFRoute(
          name: AddTeamMembersPageWidget.routeName,
          path: AddTeamMembersPageWidget.routePath,
          builder: (context, params) => AddTeamMembersPageWidget(),
        ),
        FFRoute(
          name: TeamMemberSignUpWidget.routeName,
          path: TeamMemberSignUpWidget.routePath,
          builder: (context, params) => TeamMemberSignUpWidget(),
        ),
        FFRoute(
          name: AddTeamMembersPage2Widget.routeName,
          path: AddTeamMembersPage2Widget.routePath,
          builder: (context, params) => AddTeamMembersPage2Widget(),
        ),
        FFRoute(
          name: PasswordResetWidget.routeName,
          path: PasswordResetWidget.routePath,
          builder: (context, params) => PasswordResetWidget(),
        ),
        FFRoute(
          name: EditRoutinePageWidget.routeName,
          path: EditRoutinePageWidget.routePath,
          builder: (context, params) => EditRoutinePageWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            invitedUsers: params.getParam<DocumentReference>(
              'invitedUsers',
              ParamType.DocumentReference,
              isList: true,
              collectionNamePath: ['users'],
            ),
            routineName: params.getParam(
              'routineName',
              ParamType.String,
            ),
            color: params.getParam(
              'color',
              ParamType.Color,
            ),
          ),
        ),
        FFRoute(
          name: OnboardingSelectionWidget.routeName,
          path: OnboardingSelectionWidget.routePath,
          builder: (context, params) => OnboardingSelectionWidget(),
        ),
        FFRoute(
          name: ParentSelectionWidget.routeName,
          path: ParentSelectionWidget.routePath,
          builder: (context, params) => ParentSelectionWidget(
            teamRef: params.getParam(
              'teamRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['teams'],
            ),
          ),
        ),
        FFRoute(
          name: ArchiveHomeWidget.routeName,
          path: ArchiveHomeWidget.routePath,
          builder: (context, params) => ArchiveHomeWidget(
            filesRef: params.getParam(
              'filesRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['files'],
            ),
          ),
        ),
        FFRoute(
          name: ArchiveRoutineWidget.routeName,
          path: ArchiveRoutineWidget.routePath,
          builder: (context, params) => ArchiveRoutineWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            filesRef: params.getParam(
              'filesRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['files'],
            ),
            musicAudio: params.getParam(
              'musicAudio',
              ParamType.String,
            ),
            musicName: params.getParam(
              'musicName',
              ParamType.String,
            ),
            musicPath: params.getParam(
              'musicPath',
              ParamType.String,
            ),
            routineName: params.getParam(
              'routineName',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: ParentSettingsWidget.routeName,
          path: ParentSettingsWidget.routePath,
          builder: (context, params) => ParentSettingsWidget(),
        ),
        FFRoute(
          name: TeacherSettingsWidget.routeName,
          path: TeacherSettingsWidget.routePath,
          builder: (context, params) => TeacherSettingsWidget(),
        ),
        FFRoute(
          name: AdminSettingsWidget.routeName,
          path: AdminSettingsWidget.routePath,
          builder: (context, params) => AdminSettingsWidget(),
        ),
        FFRoute(
          name: ClassFilesPageWidget.routeName,
          path: ClassFilesPageWidget.routePath,
          asyncParams: {
            'files': getDoc(['files'], FilesRecord.fromSnapshot),
          },
          builder: (context, params) => ClassFilesPageWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            filesRef: params.getParam(
              'filesRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['files'],
            ),
            files: params.getParam(
              'files',
              ParamType.Document,
            ),
          ),
        ),
        FFRoute(
          name: UploadVideoWidget.routeName,
          path: UploadVideoWidget.routePath,
          builder: (context, params) => UploadVideoWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            isClass: params.getParam(
              'isClass',
              ParamType.bool,
            ),
            uploadSource: params.getParam(
              'uploadSource',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: UploadRecordingWidget.routeName,
          path: UploadRecordingWidget.routePath,
          builder: (context, params) => audioPageOrUnavailable(
            UploadRecordingWidget(
              routineRef: params.getParam(
                'routineRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['routines'],
              ),
              uploadSource: params.getParam(
                'uploadSource',
                ParamType.String,
              ),
            ),
          ),
        ),
        FFRoute(
            name: DiariesHomeWidget.routeName,
            path: DiariesHomeWidget.routePath,
            builder: (context, params) => params.isEmpty
                ? NavBarPage(initialPage: 'DiariesHome')
                : NavBarPage(
                    initialPage: 'DiariesHome',
                    page: DiariesHomeWidget(),
                  )),
        FFRoute(
          name: ViewNotesWidget.routeName,
          path: ViewNotesWidget.routePath,
          asyncParams: {
            'noteRef': getDoc(['notes'], NotesRecord.fromSnapshot),
          },
          builder: (context, params) => ViewNotesWidget(
            noteRef: params.getParam(
              'noteRef',
              ParamType.Document,
            ),
          ),
        ),
        FFRoute(
          name: RecordNotesWidget.routeName,
          path: RecordNotesWidget.routePath,
          builder: (context, params) =>
              audioPageOrUnavailable(RecordNotesWidget()),
        ),
        FFRoute(
          name: RecordingPlayerWidget.routeName,
          path: RecordingPlayerWidget.routePath,
          asyncParams: {
            'noteRef': getDoc(['notes'], NotesRecord.fromSnapshot),
          },
          builder: (context, params) => audioPageOrUnavailable(
            RecordingPlayerWidget(
              noteRef: params.getParam(
                'noteRef',
                ParamType.Document,
              ),
              notesRef: params.getParam(
                'notesRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['notes'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: DancerCorrectionsWidget.routeName,
          path: DancerCorrectionsWidget.routePath,
          builder: (context, params) => DancerCorrectionsWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            audioUrl: params.getParam(
              'audioUrl',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: RoutineBriefWidget.routeName,
          path: RoutineBriefWidget.routePath,
          builder: (context, params) => RoutineBriefWidget(
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
            invitedUsers: params.getParam<DocumentReference>(
              'invitedUsers',
              ParamType.DocumentReference,
              isList: true,
              collectionNamePath: ['users'],
            ),
            routineName: params.getParam(
              'routineName',
              ParamType.String,
            ),
            color: params.getParam(
              'color',
              ParamType.Color,
            ),
          ),
        ),
        FFRoute(
            name: CalendarWidget.routeName,
            path: CalendarWidget.routePath,
            builder: (context, params) => params.isEmpty
                ? NavBarPage(initialPage: 'Calendar')
                : NavBarPage(
                    initialPage: 'Calendar',
                    page: CalendarWidget(),
                  )),
        FFRoute(
          name: AddEventWidget.routeName,
          path: AddEventWidget.routePath,
          builder: (context, params) => AddEventWidget(),
        ),
        FFRoute(
          name: PdfScheduleImportWidget.routeName,
          path: PdfScheduleImportWidget.routePath,
          builder: (context, params) => PdfScheduleImportWidget(),
        ),
        FFRoute(
          name: EventDetailsWidget.routeName,
          path: EventDetailsWidget.routePath,
          asyncParams: {
            'eventR': getDoc(
                ['users', 'timelineEvents'], TimelineEventsRecord.fromSnapshot),
          },
          builder: (context, params) => EventDetailsWidget(
            eventR: params.getParam(
              'eventR',
              ParamType.Document,
            ),
            openEventBoard:
                params.getParam('openEventBoard', ParamType.bool) ?? false,
          ),
        ),
        FFRoute(
          name: CreateCostumeWidget.routeName,
          path: CreateCostumeWidget.routePath,
          asyncParams: {
            'routineR': getDoc(['routines'], RoutinesRecord.fromSnapshot),
          },
          builder: (context, params) => CreateCostumeWidget(
            routineR: params.getParam(
              'routineR',
              ParamType.Document,
            ),
            routineRef: params.getParam(
              'routineRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['routines'],
            ),
          ),
        ),
        FFRoute(
          name: CostumeDashboardWidget.routeName,
          path: CostumeDashboardWidget.routePath,
          asyncParams: {
            'routineR': getDoc(['routines'], RoutinesRecord.fromSnapshot),
          },
          builder: (context, params) => CostumeDashboardWidget(
            routineR: params.getParam(
              'routineR',
              ParamType.Document,
            ),
          ),
        ),
        FFRoute(
          name: EditEventWidget.routeName,
          path: EditEventWidget.routePath,
          asyncParams: {
            'eventR': getDoc(
                ['users', 'timelineEvents'], TimelineEventsRecord.fromSnapshot),
          },
          builder: (context, params) => EditEventWidget(
            eventR: params.getParam(
              'eventR',
              ParamType.Document,
            ),
          ),
        )
      ].map((r) => r.toRoute(appStateNotifier)).toList(),
      observers: ffNavigatorObservers,
    );

extension NavParamExtensions on Map<String, String?> {
  Map<String, String> get withoutNulls => Map.fromEntries(
        entries
            .where((e) => e.value != null)
            .map((e) => MapEntry(e.key, e.value!)),
      );
}

extension NavigationExtensions on BuildContext {
  void goNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : goNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void pushNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : pushNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void safePop() {
    // If there is only one route on the stack, navigate to the initial
    // page instead of popping.
    if (canPop()) {
      pop();
    } else {
      go('/');
    }
  }
}

extension GoRouterExtensions on GoRouter {
  AppStateNotifier get appState => AppStateNotifier.instance;
  void prepareAuthEvent([bool ignoreRedirect = false]) =>
      appState.hasRedirect() && !ignoreRedirect
          ? null
          : appState.updateNotifyOnAuthChange(false);
  bool shouldRedirect(bool ignoreRedirect) =>
      !ignoreRedirect && appState.hasRedirect();
  void clearRedirectLocation() => appState.clearRedirectLocation();
  void setRedirectLocationIfUnset(String location) =>
      appState.updateNotifyOnAuthChange(false);
}

extension _GoRouterStateExtensions on GoRouterState {
  Map<String, dynamic> get extraMap =>
      extra != null ? extra as Map<String, dynamic> : {};
  Map<String, dynamic> get allParams => <String, dynamic>{}
    ..addAll(pathParameters)
    ..addAll(uri.queryParameters)
    ..addAll(extraMap);
  TransitionInfo get transitionInfo => extraMap.containsKey(kTransitionInfoKey)
      ? extraMap[kTransitionInfoKey] as TransitionInfo
      : TransitionInfo.appDefault();
}

class FFParameters {
  FFParameters(this.state, [this.asyncParams = const {}]);

  final GoRouterState state;
  final Map<String, Future<dynamic> Function(String)> asyncParams;

  Map<String, dynamic> futureParamValues = {};

  // Parameters are empty if the params map is empty or if the only parameter
  // present is the special extra parameter reserved for the transition info.
  bool get isEmpty =>
      state.allParams.isEmpty ||
      (state.allParams.length == 1 &&
          state.extraMap.containsKey(kTransitionInfoKey));
  bool isAsyncParam(MapEntry<String, dynamic> param) =>
      asyncParams.containsKey(param.key) && param.value is String;
  bool get hasFutures => state.allParams.entries.any(isAsyncParam);
  Future<bool> completeFutures() => Future.wait(
        state.allParams.entries.where(isAsyncParam).map(
          (param) async {
            final doc = await asyncParams[param.key]!(param.value)
                .onError((_, __) => null);
            if (doc != null) {
              futureParamValues[param.key] = doc;
              return true;
            }
            return false;
          },
        ),
      ).onError((_, __) => [false]).then((v) => v.every((e) => e));

  dynamic getParam<T>(
    String paramName,
    ParamType type, {
    bool isList = false,
    List<String>? collectionNamePath,
    StructBuilder<T>? structBuilder,
  }) {
    if (futureParamValues.containsKey(paramName)) {
      return futureParamValues[paramName];
    }
    if (!state.allParams.containsKey(paramName)) {
      return null;
    }
    final param = state.allParams[paramName];
    // Got parameter from `extras`, so just directly return it.
    if (param is! String) {
      return param;
    }
    // Return serialized value.
    return deserializeParam<T>(
      param,
      type,
      isList,
      collectionNamePath: collectionNamePath,
      structBuilder: structBuilder,
    );
  }
}

class FFRoute {
  const FFRoute({
    required this.name,
    required this.path,
    required this.builder,
    this.requireAuth = false,
    this.asyncParams = const {},
    this.routes = const [],
  });

  final String name;
  final String path;
  final bool requireAuth;
  final Map<String, Future<dynamic> Function(String)> asyncParams;
  final Widget Function(BuildContext, FFParameters) builder;
  final List<GoRoute> routes;

  GoRoute toRoute(AppStateNotifier appStateNotifier) => GoRoute(
        name: name,
        path: path,
        redirect: (context, state) {
          if (appStateNotifier.shouldRedirect) {
            final redirectLocation = appStateNotifier.getRedirectLocation();
            appStateNotifier.clearRedirectLocation();
            return redirectLocation;
          }

          if (requireAuth && !appStateNotifier.loggedIn) {
            appStateNotifier.setRedirectLocationIfUnset(state.uri.toString());
            return '/onboardingChoice';
          }
          return null;
        },
        pageBuilder: (context, state) {
          fixStatusBarOniOS16AndBelow(context);
          final ffParams = FFParameters(state, asyncParams);
          final page = ffParams.hasFutures
              ? FutureBuilder(
                  future: ffParams.completeFutures(),
                  builder: (context, _) => builder(context, ffParams),
                )
              : builder(context, ffParams);
          final child = appStateNotifier.loading
              ? Container(
                  color: Colors.transparent,
                  child: Image.asset(
                    'assets/images/DZ_misc_app_screens.gif',
                    fit: BoxFit.cover,
                  ),
                )
              : PushNotificationsHandler(child: page);

          final transitionInfo = state.transitionInfo;
          return transitionInfo.hasTransition
              ? CustomTransitionPage(
                  key: state.pageKey,
                  name: state.name,
                  child: child,
                  transitionDuration: transitionInfo.duration,
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) =>
                          PageTransition(
                    type: transitionInfo.transitionType,
                    duration: transitionInfo.duration,
                    reverseDuration: transitionInfo.duration,
                    alignment: transitionInfo.alignment,
                    child: child,
                  ).buildTransitions(
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ),
                )
              : MaterialPage(
                  key: state.pageKey, name: state.name, child: child);
        },
        routes: routes,
      );
}

class TransitionInfo {
  const TransitionInfo({
    required this.hasTransition,
    this.transitionType = PageTransitionType.fade,
    this.duration = const Duration(milliseconds: 300),
    this.alignment,
  });

  final bool hasTransition;
  final PageTransitionType transitionType;
  final Duration duration;
  final Alignment? alignment;

  static TransitionInfo appDefault() => TransitionInfo(hasTransition: false);
}

class RootPageContext {
  const RootPageContext(this.isRootPage, [this.errorRoute]);
  final bool isRootPage;
  final String? errorRoute;

  static bool isInactiveRootPage(BuildContext context) {
    final rootPageContext = context.read<RootPageContext?>();
    final isRootPage = rootPageContext?.isRootPage ?? false;
    final location = GoRouterState.of(context).uri.toString();
    return isRootPage &&
        location != '/' &&
        location != rootPageContext?.errorRoute;
  }

  static Widget wrap(Widget child, {String? errorRoute}) => Provider.value(
        value: RootPageContext(true, errorRoute),
        child: child,
      );
}

extension GoRouterLocationExtension on GoRouter {
  String getCurrentLocation() {
    final RouteMatch lastMatch = routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }
}
