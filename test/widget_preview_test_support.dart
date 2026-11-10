import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dan_z_i_n_g/auth/base_auth_user_provider.dart' as auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:dan_z_i_n_g/app_state.dart';

var _previewFirebaseInitialized = false;
var _previewAppStateInitialized = false;

Future<void> initializeWidgetPreviewFirebase() async {
  if (!_previewFirebaseInitialized) {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    _previewFirebaseInitialized = true;
  }
  if (!_previewAppStateInitialized) {
    FlutterSecureStorage.setMockInitialValues({});
    await FFAppState().initializePersistedState();
    _previewAppStateInitialized = true;
  }
}

DocumentReference<Map<String, dynamic>> previewFirestoreReference(
  String collection,
  String id,
) => FirebaseFirestore.instance.collection(collection).doc(id);

void setPreviewAuthenticatedUser() {
  auth.currentUser = PreviewAuthUser();
}

class PreviewAuthUser extends auth.BaseAuthUser {
  @override
  bool get loggedIn => true;

  @override
  bool get emailVerified => true;

  @override
  auth.AuthUserInfo get authUserInfo => const auth.AuthUserInfo(
    uid: 'preview-user',
    email: 'preview@example.com',
    displayName: 'Preview User',
  );

  @override
  Future<void> delete() async {}

  @override
  Future<void> updateEmail(String email) async {}

  @override
  Future<void> updatePassword(String newPassword) async {}

  @override
  Future<void> sendEmailVerification() async {}
}

Future<void> pumpWidgetPreview(
  WidgetTester tester,
  Widget widget, {
  bool withRouter = false,
}) async {
  await initializeWidgetPreviewFirebase();
  tester.view.physicalSize = const Size(1440, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await HttpOverrides.runZoned(() async {
    final previewContent = ChangeNotifierProvider<FFAppState>.value(
      value: FFAppState(),
      child: Scaffold(body: widget),
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF1800AD),
    );
    if (withRouter) {
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (context, state) => previewContent),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: theme,
          routerConfig: router,
        ),
      );
    } else {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: previewContent,
        ),
      );
    }
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 1));
  }, createHttpClient: (_) => _PreviewHttpClient());
}

// ignore: subtype_of_sealed_class
class PreviewDocumentReference
    implements DocumentReference<Map<String, dynamic>> {
  PreviewDocumentReference({
    this.id = 'preview-document',
    Map<String, dynamic>? data,
  }) : data = Map<String, dynamic>.from(data ?? const {});

  @override
  final String id;

  final Map<String, dynamic> data;

  @override
  String get path => 'preview/$id';

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      PreviewCollectionReference(data: data, path: '$path/$collectionPath');

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => PreviewDocumentSnapshot(this, data);

  @override
  Future<void> update(Map<Object, Object?> data) async {
    this.data.addAll(Map<String, dynamic>.from(data));
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => Stream.value(PreviewDocumentSnapshot(this, data));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class PreviewCollectionReference
    implements CollectionReference<Map<String, dynamic>> {
  PreviewCollectionReference({this.data = const {}, this.path = 'preview'});

  final Map<String, dynamic> data;

  @override
  final String path;

  @override
  String get id => path.split('/').last;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? documentPath]) =>
      PreviewDocumentReference(
        id: documentPath ?? 'preview-document',
        data: data,
      );

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => const PreviewQuerySnapshot();

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => Stream.value(const PreviewQuerySnapshot());

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (const {
      #where,
      #orderBy,
      #limit,
      #startAt,
      #startAfter,
      #endAt,
      #endBefore,
    }.contains(invocation.memberName)) {
      return this;
    }
    return super.noSuchMethod(invocation);
  }
}

// ignore: subtype_of_sealed_class
class PreviewDocumentSnapshot
    implements DocumentSnapshot<Map<String, dynamic>> {
  PreviewDocumentSnapshot(this.reference, this._data);

  @override
  final DocumentReference<Map<String, dynamic>> reference;

  final Map<String, dynamic> _data;

  @override
  String get id => reference.id;

  @override
  bool get exists => true;

  @override
  Map<String, dynamic> data() => Map<String, dynamic>.from(_data);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class PreviewQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  const PreviewQuerySnapshot();

  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PreviewHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _PreviewHttpRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isSetter) return null;
    return super.noSuchMethod(invocation);
  }
}

class _PreviewHttpRequest implements HttpClientRequest {
  @override
  HttpHeaders get headers => _PreviewHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _PreviewHttpResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isSetter) return null;
    return super.noSuchMethod(invocation);
  }
}

class _PreviewHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  static final List<int> _imageBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/pXcAAAAASUVORK5CYII=',
  );

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _imageBytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _PreviewHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(_imageBytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isSetter) return null;
    return super.noSuchMethod(invocation);
  }
}

class _PreviewHttpHeaders implements HttpHeaders {
  @override
  ContentType? get contentType => ContentType('image', 'png');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
