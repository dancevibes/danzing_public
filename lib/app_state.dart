import 'package:flutter/material.dart';
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:csv/csv.dart';
import 'package:synchronized/synchronized.dart';
import 'flutter_flow/flutter_flow_util.dart';
import 'dart:convert';

class FFAppState extends ChangeNotifier {
  static FFAppState _instance = FFAppState._internal();

  factory FFAppState() {
    return _instance;
  }

  FFAppState._internal();

  static void reset() {
    _instance = FFAppState._internal();
  }

  Future initializePersistedState() async {
    secureStorage = FlutterSecureStorage();
    await _safeInitAsync(() async {
      if (await secureStorage.read(key: 'ff_classJSON') != null) {
        try {
          _classJSON =
              jsonDecode(await secureStorage.getString('ff_classJSON') ?? '');
        } catch (e) {
          print("Can't decode persisted json. Error: $e.");
        }
      }
    });
    await _safeInitAsync(() async {
      _currentQuote =
          await secureStorage.getString('ff_currentQuote') ?? _currentQuote;
    });
    await _safeInitAsync(() async {
      _selectedThumbnailURL =
          await secureStorage.getString('ff_selectedThumbnailURL') ??
              _selectedThumbnailURL;
    });
    await _safeInitAsync(() async {
      _welcomeMes =
          await secureStorage.getString('ff_welcomeMes') ?? _welcomeMes;
    });
    await _safeInitAsync(() async {
      _currentAppIndex =
          await secureStorage.getInt('ff_currentAppIndex') ?? _currentAppIndex;
    });
    await _safeInitAsync(() async {
      _pendingStartMs =
          await secureStorage.getInt('ff_pendingStartMs') ?? _pendingStartMs;
    });
    await _safeInitAsync(() async {
      _pendingEndMs =
          await secureStorage.getInt('ff_pendingEndMs') ?? _pendingEndMs;
    });
    await _safeInitAsync(() async {
      _teacherTip =
          await secureStorage.getString('ff_teacherTip') ?? _teacherTip;
    });
    await _safeInitAsync(() async {
      _directorTip =
          await secureStorage.getString('ff_directorTip') ?? _directorTip;
    });
    await _safeInitAsync(() async {
      _parentTip = await secureStorage.getString('ff_parentTip') ?? _parentTip;
    });
    await _safeInitAsync(() async {
      _targetUserRefAS =
          (await secureStorage.getStringList('ff_targetUserRefAS'))
                  ?.map((path) => path.ref)
                  .toList() ??
              _targetUserRefAS;
    });
    await _safeInitAsync(() async {
      _taggedNameAS =
          await secureStorage.getStringList('ff_taggedNameAS') ?? _taggedNameAS;
    });
    await _safeInitAsync(() async {
      _onboardingVisible =
          await secureStorage.getBool('ff_onboardingVisible') ??
              _onboardingVisible;
    });
  }

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  late FlutterSecureStorage secureStorage;

  DocumentReference? _currentTeamRef;
  DocumentReference? get currentTeamRef => _currentTeamRef;
  set currentTeamRef(DocumentReference? value) {
    _currentTeamRef = value;
  }

  dynamic _classJSON = jsonDecode(
      '{\"dance_class\":[{\"id\":\"1\",\"title\":\"Dance shoes\"},{\"id\":\"2\",\"title\":\"Water\"},{\"id\":\"3\",\"title\":\"Snacks\"},{\"id\":\"4\",\"title\":\"Hair comb\"},{\"id\":\"5\",\"title\":\"Makeup\"},{\"id\":\"6\",\"title\":\"Team jacket\"},{\"id\":\"7\",\"title\":\"Phone\"},{\"id\":\"8\",\"title\":\"Earbuds\"}],\"performance\":[{\"id\":\"1\",\"title\":\"Dance shoes\"},{\"id\":\"2\",\"title\":\"Costume pieces\"},{\"id\":\"3\",\"title\":\"Safety pins\"},{\"id\":\"4\",\"title\":\"Phone charger\"},{\"id\":\"5\",\"title\":\"Water\"},{\"id\":\"6\",\"title\":\"Hair gel\"},{\"id\":\"7\",\"title\":\"Hair comb\"},{\"id\":\"8\",\"title\":\"Makeup\"},{\"id\":\"9\",\"title\":\"First Aid supplies\"},{\"id\":\"10\",\"title\":\"Team jacket\"},{\"id\":\"11\",\"title\":\"Snacks\"},{\"id\":\"12\",\"title\":\"Lunch/Dinner\"},{\"id\":\"13\",\"title\":\"Phone\"},{\"id\":\"14\",\"title\":\"Earbuds\"}],\"convention\":[{\"id\":\"1\",\"title\":\"Dance shoes\"},{\"id\":\"2\",\"title\":\"Costume pieces\"},{\"id\":\"3\",\"title\":\"Convention number\"},{\"id\":\"4\",\"title\":\"Phone charger\"},{\"id\":\"5\",\"title\":\"Water\"},{\"id\":\"6\",\"title\":\"Snacks\"},{\"id\":\"7\",\"title\":\"Hair gel\"},{\"id\":\"8\",\"title\":\"Hair comb\"},{\"id\":\"9\",\"title\":\"Makeup\"},{\"id\":\"10\",\"title\":\"First Aid supplies\"},{\"id\":\"11\",\"title\":\"Team jacket\"},{\"id\":\"12\",\"title\":\"Phone\"},{\"id\":\"13\",\"title\":\"Earbuds/Headphones\"}],\"photoshoot\":[{\"id\":\"1\",\"title\":\"Outfits\"},{\"id\":\"2\",\"title\":\"Shoes\"},{\"id\":\"3\",\"title\":\"Steamer\"},{\"id\":\"4\",\"title\":\"Safety pins\"},{\"id\":\"5\",\"title\":\"Hair gel\"},{\"id\":\"6\",\"title\":\"Hair comb\"},{\"id\":\"7\",\"title\":\"Makeup\"},{\"id\":\"8\",\"title\":\"Phone charger\"},{\"id\":\"9\",\"title\":\"Water\"},{\"id\":\"10\",\"title\":\"Snacks\"},{\"id\":\"11\",\"title\":\"Phone\"}]}');
  dynamic get classJSON => _classJSON;
  set classJSON(dynamic value) {
    _classJSON = value;
    secureStorage.setString('ff_classJSON', jsonEncode(value));
  }

  void deleteClassJSON() {
    secureStorage.delete(key: 'ff_classJSON');
  }

  String _currentQuote = '';
  String get currentQuote => _currentQuote;
  set currentQuote(String value) {
    _currentQuote = value;
    secureStorage.setString('ff_currentQuote', value);
  }

  void deleteCurrentQuote() {
    secureStorage.delete(key: 'ff_currentQuote');
  }

  String _selectedThumbnailURL = '';
  String get selectedThumbnailURL => _selectedThumbnailURL;
  set selectedThumbnailURL(String value) {
    _selectedThumbnailURL = value;
    secureStorage.setString('ff_selectedThumbnailURL', value);
  }

  void deleteSelectedThumbnailURL() {
    secureStorage.delete(key: 'ff_selectedThumbnailURL');
  }

  String _welcomeMes = '';
  String get welcomeMes => _welcomeMes;
  set welcomeMes(String value) {
    _welcomeMes = value;
    secureStorage.setString('ff_welcomeMes', value);
  }

  void deleteWelcomeMes() {
    secureStorage.delete(key: 'ff_welcomeMes');
  }

  int _currentAppIndex = 0;
  int get currentAppIndex => _currentAppIndex;
  set currentAppIndex(int value) {
    _currentAppIndex = value;
    secureStorage.setInt('ff_currentAppIndex', value);
  }

  void deleteCurrentAppIndex() {
    secureStorage.delete(key: 'ff_currentAppIndex');
  }

  int _pendingStartMs = 0;
  int get pendingStartMs => _pendingStartMs;
  set pendingStartMs(int value) {
    _pendingStartMs = value;
    secureStorage.setInt('ff_pendingStartMs', value);
  }

  void deletePendingStartMs() {
    secureStorage.delete(key: 'ff_pendingStartMs');
  }

  int _pendingEndMs = 0;
  int get pendingEndMs => _pendingEndMs;
  set pendingEndMs(int value) {
    _pendingEndMs = value;
    secureStorage.setInt('ff_pendingEndMs', value);
  }

  void deletePendingEndMs() {
    secureStorage.delete(key: 'ff_pendingEndMs');
  }

  String _teacherTip = '';
  String get teacherTip => _teacherTip;
  set teacherTip(String value) {
    _teacherTip = value;
    secureStorage.setString('ff_teacherTip', value);
  }

  void deleteTeacherTip() {
    secureStorage.delete(key: 'ff_teacherTip');
  }

  String _directorTip = '';
  String get directorTip => _directorTip;
  set directorTip(String value) {
    _directorTip = value;
    secureStorage.setString('ff_directorTip', value);
  }

  void deleteDirectorTip() {
    secureStorage.delete(key: 'ff_directorTip');
  }

  String _parentTip = '';
  String get parentTip => _parentTip;
  set parentTip(String value) {
    _parentTip = value;
    secureStorage.setString('ff_parentTip', value);
  }

  void deleteParentTip() {
    secureStorage.delete(key: 'ff_parentTip');
  }

  List<DocumentReference> _targetUserRefAS = [];
  List<DocumentReference> get targetUserRefAS => _targetUserRefAS;
  set targetUserRefAS(List<DocumentReference> value) {
    _targetUserRefAS = value;
    secureStorage.setStringList(
        'ff_targetUserRefAS', value.map((x) => x.path).toList());
  }

  void deleteTargetUserRefAS() {
    secureStorage.delete(key: 'ff_targetUserRefAS');
  }

  void addToTargetUserRefAS(DocumentReference value) {
    targetUserRefAS.add(value);
    secureStorage.setStringList(
        'ff_targetUserRefAS', _targetUserRefAS.map((x) => x.path).toList());
  }

  void removeFromTargetUserRefAS(DocumentReference value) {
    targetUserRefAS.remove(value);
    secureStorage.setStringList(
        'ff_targetUserRefAS', _targetUserRefAS.map((x) => x.path).toList());
  }

  void removeAtIndexFromTargetUserRefAS(int index) {
    targetUserRefAS.removeAt(index);
    secureStorage.setStringList(
        'ff_targetUserRefAS', _targetUserRefAS.map((x) => x.path).toList());
  }

  void updateTargetUserRefASAtIndex(
    int index,
    DocumentReference Function(DocumentReference) updateFn,
  ) {
    targetUserRefAS[index] = updateFn(_targetUserRefAS[index]);
    secureStorage.setStringList(
        'ff_targetUserRefAS', _targetUserRefAS.map((x) => x.path).toList());
  }

  void insertAtIndexInTargetUserRefAS(int index, DocumentReference value) {
    targetUserRefAS.insert(index, value);
    secureStorage.setStringList(
        'ff_targetUserRefAS', _targetUserRefAS.map((x) => x.path).toList());
  }

  List<String> _taggedNameAS = [];
  List<String> get taggedNameAS => _taggedNameAS;
  set taggedNameAS(List<String> value) {
    _taggedNameAS = value;
    secureStorage.setStringList('ff_taggedNameAS', value);
  }

  void deleteTaggedNameAS() {
    secureStorage.delete(key: 'ff_taggedNameAS');
  }

  void addToTaggedNameAS(String value) {
    taggedNameAS.add(value);
    secureStorage.setStringList('ff_taggedNameAS', _taggedNameAS);
  }

  void removeFromTaggedNameAS(String value) {
    taggedNameAS.remove(value);
    secureStorage.setStringList('ff_taggedNameAS', _taggedNameAS);
  }

  void removeAtIndexFromTaggedNameAS(int index) {
    taggedNameAS.removeAt(index);
    secureStorage.setStringList('ff_taggedNameAS', _taggedNameAS);
  }

  void updateTaggedNameASAtIndex(
    int index,
    String Function(String) updateFn,
  ) {
    taggedNameAS[index] = updateFn(_taggedNameAS[index]);
    secureStorage.setStringList('ff_taggedNameAS', _taggedNameAS);
  }

  void insertAtIndexInTaggedNameAS(int index, String value) {
    taggedNameAS.insert(index, value);
    secureStorage.setStringList('ff_taggedNameAS', _taggedNameAS);
  }

  bool _onboardingVisible = true;
  bool get onboardingVisible => _onboardingVisible;
  set onboardingVisible(bool value) {
    _onboardingVisible = value;
    secureStorage.setBool('ff_onboardingVisible', value);
  }

  void deleteOnboardingVisible() {
    secureStorage.delete(key: 'ff_onboardingVisible');
  }

  String _selectedNoteTypeAS = '';
  String get selectedNoteTypeAS => _selectedNoteTypeAS;
  set selectedNoteTypeAS(String value) {
    _selectedNoteTypeAS = value;
  }

  String _pendingQuickAction = '';
  String get pendingQuickAction => _pendingQuickAction;
  set pendingQuickAction(String value) {
    _pendingQuickAction = value;
  }
}

void _safeInit(Function() initializeField) {
  try {
    initializeField();
  } catch (_) {}
}

Future _safeInitAsync(Function() initializeField) async {
  try {
    await initializeField();
  } catch (_) {}
}

extension FlutterSecureStorageExtensions on FlutterSecureStorage {
  static final _lock = Lock();

  Future<void> writeSync({required String key, String? value}) async =>
      await _lock.synchronized(() async {
        await write(key: key, value: value);
      });

  void remove(String key) => delete(key: key);

  Future<String?> getString(String key) async => await read(key: key);
  Future<void> setString(String key, String value) async =>
      await writeSync(key: key, value: value);

  Future<bool?> getBool(String key) async => (await read(key: key)) == 'true';
  Future<void> setBool(String key, bool value) async =>
      await writeSync(key: key, value: value.toString());

  Future<int?> getInt(String key) async =>
      int.tryParse(await read(key: key) ?? '');
  Future<void> setInt(String key, int value) async =>
      await writeSync(key: key, value: value.toString());

  Future<double?> getDouble(String key) async =>
      double.tryParse(await read(key: key) ?? '');
  Future<void> setDouble(String key, double value) async =>
      await writeSync(key: key, value: value.toString());

  Future<List<String>?> getStringList(String key) async =>
      await read(key: key).then((result) {
        if (result == null || result.isEmpty) {
          return null;
        }
        return CsvToListConverter()
            .convert(result)
            .first
            .map((e) => e.toString())
            .toList();
      });
  Future<void> setStringList(String key, List<String> value) async =>
      await writeSync(key: key, value: ListToCsvConverter().convert([value]));
}
