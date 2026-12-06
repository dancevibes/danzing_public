import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dan_z_i_n_g/backend/schema/timeline_events_record.dart';
import 'package:dan_z_i_n_g/calendar/event_board/event_board_widget.dart';
import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Preview danZING Event Board', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final eventRef = _PreviewDocumentReference();

    final event = TimelineEventsRecord.getDocumentFromData({
      'title': 'Preview Dance Event',
      'start': DateTime(2026, 10, 10, 10),
      'end': DateTime(2026, 10, 10, 12),
      'location': 'Preview Studio',
      'eventBoardEnabled': true,
      'attendeeRefs': <DocumentReference>[],
    }, eventRef);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EventBoardWidget(event: event)),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(EventBoardWidget), findsOneWidget);
    expect(find.text('Preview Dance Event'), findsOneWidget);
  });

  testWidgets('announcement category colors follow the active theme', (
    tester,
  ) async {
    late List<Color> activeColors;
    Future<void> pumpTheme(ThemeMode mode) async {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(mode),
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: mode,
          home: Builder(
            builder: (context) {
              final theme = FlutterFlowTheme.of(context);
              activeColors = [
                theme.announcementQuestion,
                theme.announcementReminder,
                theme.announcementChange,
              ];
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    }

    await pumpTheme(ThemeMode.light);
    expect(activeColors, [
      const Color(0xFF2563EB),
      const Color(0xFF8002B4),
      const Color(0xFFC94F83),
    ]);

    await pumpTheme(ThemeMode.dark);
    expect(activeColors, [
      const Color(0xFF60A5FA),
      const Color(0xFFB77AE8),
      const Color(0xFFF08AB3),
    ]);
  });

  testWidgets('announcement cards render category styling in both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final eventRef = _PreviewDocumentReference(
      posts: [
        _postSnapshot('question', {
          'category': 'question',
          'type': 'question',
          'title': 'Question title',
          'content': 'Question body',
          'authorName': 'Dancer',
          'authorRole': 'dancer',
          'createdAt': DateTime(2026, 10, 10),
          'isPinned': false,
        }),
        _postSnapshot('reminder', {
          'category': 'reminder',
          'type': 'announcement',
          'title': 'Reminder title',
          'content': 'Reminder body',
          'authorName': 'Teacher',
          'authorRole': 'teacher',
          'createdAt': DateTime(2026, 10, 8),
          'isPinned': true,
        }),
        _postSnapshot('change', {
          'category': 'change',
          'type': 'announcement',
          'title': 'Change title',
          'content': 'Change body',
          'authorName': 'Teacher',
          'authorRole': 'teacher',
          'createdAt': DateTime(2026, 10, 9),
          'isPinned': false,
        }),
        _postSnapshot('legacy', {
          'type': 'announcement',
          'content': 'Legacy announcement message',
          'authorName': 'Teacher',
          'authorRole': 'teacher',
          'createdAt': DateTime(2026, 10, 7),
          'isPinned': false,
        }),
      ],
    );
    final event = TimelineEventsRecord.getDocumentFromData({
      'title': 'Preview Dance Event',
      'start': DateTime(2026, 10, 10, 10),
      'end': DateTime(2026, 10, 10, 12),
      'location': 'Preview Studio',
      'eventBoardEnabled': true,
      'attendeeRefs': <DocumentReference>[],
    }, eventRef);

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(mode),
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: mode,
          home: Scaffold(body: EventBoardWidget(event: event)),
        ),
      );
      await tester.pumpAndSettle();

      final theme = mode == ThemeMode.dark ? DarkModeTheme() : LightModeTheme();
      final categoryStyles = [
        (
          label: 'Question',
          title: 'Question title',
          color: theme.announcementQuestion,
          isPinned: false,
        ),
        (
          label: 'Reminder',
          title: 'Reminder title',
          color: theme.announcementReminder,
          isPinned: true,
        ),
        (
          label: 'Change',
          title: 'Change title',
          color: theme.announcementChange,
          isPinned: false,
        ),
        (
          label: 'Change',
          title: 'Legacy announcement message',
          color: theme.announcementChange,
          isPinned: false,
        ),
      ];
      final textColor = mode == ThemeMode.dark ? Colors.white : Colors.black;
      final cardBackground = mode == ThemeMode.dark
          ? Colors.black
          : Colors.white;
      final chipAlpha = mode == ThemeMode.dark ? .2 : .1;

      for (final category in categoryStyles) {
        final titleFinder = find.text(category.title);
        expect(titleFinder, findsOneWidget);
        final cardFinder = find
            .ancestor(
              of: titleFinder,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration! as BoxDecoration).border != null,
              ),
            )
            .first;
        final card = tester.widget<Container>(cardFinder);
        final cardDecoration = card.decoration! as BoxDecoration;
        final expectedBorder = category.color.withValues(
          alpha: category.isPinned ? .65 : .35,
        );
        expect((cardDecoration.border! as Border).top.color, expectedBorder);

        final chipFinder = find.descendant(
          of: cardFinder,
          matching: find.text(category.label),
        );
        expect(chipFinder, findsOneWidget);
        final chipText = tester.widget<Text>(chipFinder);
        expect(chipText.style!.color, textColor);
        final cardRect = tester.getRect(cardFinder);
        final chipRect = tester.getRect(chipFinder);
        expect(chipRect.center.dx, greaterThan(cardRect.center.dx));
        expect(chipRect.top, lessThan(cardRect.top + 40));

        final chipBackground = Color.alphaBlend(
          category.color.withValues(alpha: chipAlpha),
          cardBackground,
        );
        final luminances = [
          textColor.computeLuminance(),
          chipBackground.computeLuminance(),
        ]..sort();
        final contrast = (luminances.last + .05) / (luminances.first + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }

      final cardTitles = [
        'Reminder title',
        'Question title',
        'Change title',
        'Legacy announcement message',
      ];
      final cardTopPositions = cardTitles
          .map((title) => tester.getTopLeft(find.text(title)).dy)
          .toList();
      for (var index = 1; index < cardTopPositions.length; index++) {
        expect(
          cardTopPositions[index],
          greaterThan(cardTopPositions[index - 1]),
        );
      }
      expect(tester.takeException(), isNull);
    }
  });
}

// ignore: subtype_of_sealed_class
class _PreviewDocumentReference
    implements DocumentReference<Map<String, dynamic>> {
  _PreviewDocumentReference({this.posts = const []});

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> posts;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _PreviewCollectionReference(path == 'boardPosts' ? posts : const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

QueryDocumentSnapshot<Map<String, dynamic>> _postSnapshot(
  String id,
  Map<String, dynamic> data,
) => _PreviewQueryDocumentSnapshot(id, data, _PreviewDocumentReference());

// ignore: subtype_of_sealed_class
class _PreviewCollectionReference
    implements CollectionReference<Map<String, dynamic>> {
  _PreviewCollectionReference(this.documents);

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> documents;

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => this;

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => Stream.value(_PreviewQuerySnapshot(documents));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PreviewQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  _PreviewQuerySnapshot(this.docs);

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _PreviewQueryDocumentSnapshot
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _PreviewQueryDocumentSnapshot(this.id, this._data, this.reference);

  @override
  final String id;

  final Map<String, dynamic> _data;

  @override
  final DocumentReference<Map<String, dynamic>> reference;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
