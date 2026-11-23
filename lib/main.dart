import 'dart:async';

import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth/firebase_auth/firebase_user_provider.dart';
import 'auth/firebase_auth/auth_util.dart';

import 'backend/push_notifications/push_notifications_util.dart';
import 'backend/firebase/firebase_config.dart';
import 'components/dz_design_system.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'flutter_flow/flutter_flow_util.dart';
import 'flutter_flow/retained_indexed_stack.dart';
import 'package:google_fonts/google_fonts.dart';
import 'flutter_flow/nav/nav.dart';
import 'index.dart';

import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth/firebase_auth/firebase_user_provider.dart';
import 'auth/firebase_auth/auth_util.dart';

import 'backend/push_notifications/push_notifications_util.dart';
import 'backend/firebase/firebase_config.dart';
import 'flutter_flow/flutter_flow_util.dart';
import 'flutter_flow/nav/nav.dart';
import 'index.dart';

import 'package:flutter/services.dart';

const MethodChannel _quickActionChannel = MethodChannel(
  'com.danzing.app/quick_actions',
);

void _initQuickActionListener() {
  _quickActionChannel.setMethodCallHandler((call) async {
    if (call.method == 'shortcutTapped') {
      final type = call.arguments as String?;
      if (type != null) {
        _navigateForQuickAction(type);
      }
    }
  });
  _quickActionChannel.invokeMethod<String>('getPendingShortcut').then((type) {
    if (type != null) {
      FFAppState().update(() {
        FFAppState().pendingQuickAction = type;
      });
    }
  });
}

void _navigateForQuickAction(String type) {
  final context = appNavigatorKey.currentContext;
  if (context == null) return;
  switch (type) {
    case 'com.danzing.app.newRoutine':
      context.pushNamed(CreateRoutinePageWidget.routeName);
      break;
    case 'com.danzing.app.newEvent':
      context.pushNamed(AddEventWidget.routeName);
      break;
    case 'com.danzing.app.newNote':
      context.pushNamed(DiariesHomeWidget.routeName);
      break;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  usePathUrlStrategy();

  await initFirebase();

  await FlutterFlowTheme.initialize();

  final appState = FFAppState(); // Initialize FFAppState
  await appState.initializePersistedState();

  _initQuickActionListener();

  runApp(ChangeNotifierProvider(create: (context) => appState, child: MyApp()));
}

class MyApp extends StatefulWidget {
  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class MyAppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = FlutterFlowTheme.themeMode;

  late AppStateNotifier _appStateNotifier;
  late GoRouter _router;
  String getRoute([RouteMatch? routeMatch]) {
    final RouteMatch lastMatch =
        routeMatch ?? _router.routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : _router.routerDelegate.currentConfiguration;
    return matchList.uri.path;
  }

  List<String> getRouteStack() => _router
      .routerDelegate
      .currentConfiguration
      .matches
      .map((e) => getRoute(e))
      .toList();
  late StreamSubscription<BaseAuthUser> _userStreamSubscription;
  late StreamSubscription<Future<String?>> _jwtTokenSubscription;
  Timer? _splashTimer;

  final authUserSub = authenticatedUserStream.listen((_) {});
  final fcmTokenSub = fcmTokenUserStream.listen(
    (_) {},
    // Registering a token can fail for reasons outside the app's control (a
    // browser without the Notification API, a revoked permission, a blocked
    // cloud call). Swallow it here so it can't surface as an unhandled zone
    // error and take down the app on login.
    onError: (e) => print('Error registering FCM token: $e'),
  );

  @override
  void initState() {
    super.initState();

    _appStateNotifier = AppStateNotifier.instance;
    _router = createRouter(_appStateNotifier);
    _userStreamSubscription = danZINGFirebaseUserStream().listen((user) {
      _appStateNotifier.update(user);
    });
    _jwtTokenSubscription = jwtTokenStream.listen((_) {});
    _splashTimer = Timer(
      const Duration(milliseconds: 2000),
      () => _appStateNotifier.stopShowingSplashImage(),
    );
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _userStreamSubscription.cancel();
    _jwtTokenSubscription.cancel();
    authUserSub.cancel();
    fcmTokenSub.cancel();
    super.dispose();
  }

  void setThemeMode(ThemeMode mode) => safeSetState(() {
    _themeMode = mode;
    FlutterFlowTheme.saveThemeMode(mode);
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'danZING',
      scrollBehavior: MyAppScrollBehavior(),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', '')],
      theme: applyDzDesignSystemTheme(
        ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: kPageBackgroundColor,
          appBarTheme: const AppBarTheme(
            backgroundColor: kComponentBackgroundColor,
            foregroundColor: kPrimaryTextColor,
          ),
          scrollbarTheme: ScrollbarThemeData(
            thickness: MaterialStateProperty.all(10.0),
            radius: Radius.circular(5.0),
            thumbColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.dragged)) {
                return Color(4285014393);
              }
              if (states.contains(MaterialState.hovered)) {
                return Color(4285014393);
              }
              return Color(4285014393);
            }),
            minThumbLength: 5.0,
            crossAxisMargin: 5.0,
            mainAxisMargin: 5.0,
          ),
        ),
        LightModeTheme(),
      ),
      darkTheme: applyDzDesignSystemTheme(
        ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: kDarkPageBackgroundColor,
          appBarTheme: const AppBarTheme(
            backgroundColor: kDarkComponentBackgroundColor,
            foregroundColor: kDarkPrimaryTextColor,
          ),
          scrollbarTheme: ScrollbarThemeData(
            thickness: MaterialStateProperty.all(10.0),
            radius: Radius.circular(5.0),
            thumbColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.dragged)) {
                return Color(4290415806);
              }
              if (states.contains(MaterialState.hovered)) {
                return Color(4290415806);
              }
              return Color(4290415806);
            }),
            minThumbLength: 5.0,
            crossAxisMargin: 5.0,
            mainAxisMargin: 5.0,
          ),
        ),
        DarkModeTheme(),
      ),
      themeMode: _themeMode,
      routerConfig: _router,
    );
  }
}

class NavBarPage extends StatefulWidget {
  NavBarPage({
    Key? key,
    this.initialPage,
    this.page,
    this.disableResizeToAvoidBottomInset = false,
  }) : super(key: key);

  final String? initialPage;
  final Widget? page;
  final bool disableResizeToAvoidBottomInset;

  @override
  _NavBarPageState createState() => _NavBarPageState();
}

/// This is the private State class that goes with NavBarPage.
class _NavBarPageState extends State<NavBarPage> {
  String _currentPageName = 'HomePage';
  late final List<String> _tabNames;
  late final List<Widget> _tabPages;

  @override
  void initState() {
    super.initState();
    _currentPageName = widget.initialPage ?? _currentPageName;
    final tabs = {
      'FileStoragePage': FileStoragePageWidget(),
      'Calendar': CalendarWidget(),
      'HomePage': HomePageWidget(),
      'DanceRoutinesCorrectionsPage': DanceRoutinesCorrectionsPageWidget(),
      'DiariesHome': DiariesHomeWidget(),
    };
    _tabNames = tabs.keys.toList(growable: false);
    _tabPages = List<Widget>.of(tabs.values);
    final initialIndex = _tabNames.indexOf(_currentPageName);
    if (widget.page != null && initialIndex >= 0) {
      _tabPages[initialIndex] = widget.page!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _tabNames.indexOf(_currentPageName);

    return Scaffold(
      resizeToAvoidBottomInset: !widget.disableResizeToAvoidBottomInset,
      body: RetainedIndexedStack(index: currentIndex, children: _tabPages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) => safeSetState(() {
          _currentPageName = _tabNames[i];
        }),
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        selectedItemColor: FlutterFlowTheme.of(context).primary,
        unselectedItemColor: FlutterFlowTheme.of(context).secondaryText,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.drive_file_move, size: 24.0),
            label: 'File storage',
            tooltip: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_rounded),
            label: '',
            tooltip: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined, size: 24.0),
            label: 'Home',
            tooltip: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note_sharp, size: 24.0),
            label: 'Correction page',
            tooltip: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: '',
            tooltip: '',
          ),
        ],
      ),
    );
  }
}
