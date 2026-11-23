import 'package:flutter_test/flutter_test.dart';

import '../lib/calendar/checklists/checklist_data.dart';

void main() {
  group('ChecklistState', () {
    test(
      'partial personal overrides preserve shared item content and progress',
      () {
        final state = ChecklistState.fromRawData(
          sections: const [
            ChecklistSection(
              id: 'general',
              title: 'General',
              kind: 'general',
              sortOrder: 0,
            ),
            ChecklistSection(
              id: 'routine',
              title: 'Routine',
              kind: 'routine',
              sortOrder: 1,
            ),
          ],
          items: const [
            ChecklistItem(
              id: 'same-id',
              sectionId: 'general',
              title: 'Water',
              sortOrder: 0,
              isGroup: false,
            ),
            ChecklistItem(
              id: 'same-id',
              sectionId: 'routine',
              title: 'Costume',
              sortOrder: 0,
              isGroup: false,
            ),
            ChecklistItem(
              id: 'new-item',
              sectionId: 'general',
              title: 'Snacks',
              sortOrder: 1,
              isGroup: false,
            ),
          ],
          overrides: const [
            {
              'targetType': 'item',
              'targetId': 'same-id',
              'sectionId': 'routine',
              'sortOrder': 1,
            },
          ],
          completedItemIds: {checklistProgressKey('general', 'same-id')},
        );

        expect(state.items, hasLength(3));
        expect(
          state.items.singleWhere((item) => item.sectionId == 'routine').title,
          'Costume',
        );
        expect(
          state.items
              .singleWhere((item) => item.sectionId == 'routine')
              .sortOrder,
          1,
        );
        expect(state.completedItemIds, {
          checklistProgressKey('general', 'same-id'),
        });
      },
    );

    test(
      'shared edits keep attendee progress isolated and retain new items',
      () {
        final sharedSections = const [
          ChecklistSection(
            id: 'general',
            title: 'General',
            kind: 'general',
            sortOrder: 0,
          ),
        ];
        final sharedItems = const [
          ChecklistItem(
            id: 'renamed',
            sectionId: 'general',
            title: 'Pack shoes',
            sortOrder: 0,
            isGroup: false,
          ),
          ChecklistItem(
            id: 'deleted',
            sectionId: 'general',
            title: 'Removed item',
            sortOrder: 1,
            isGroup: false,
            isDeleted: true,
          ),
          ChecklistItem(
            id: 'group',
            sectionId: 'general',
            title: 'Dance bag',
            sortOrder: 2,
            isGroup: true,
          ),
          ChecklistItem(
            id: 'new-child',
            sectionId: 'general',
            title: 'Newly added',
            sortOrder: 0,
            isGroup: false,
            parentId: 'group',
          ),
        ];
        final progressA = {
          checklistProgressKey('general', 'renamed'),
          checklistProgressKey('general', 'deleted'),
        };
        final progressB = {checklistProgressKey('general', 'new-child')};

        final attendeeA = ChecklistState.fromRawData(
          sections: sharedSections,
          items: sharedItems,
          overrides: const [],
          completedItemIds: progressA,
        );
        final attendeeB = ChecklistState.fromRawData(
          sections: sharedSections,
          items: sharedItems,
          overrides: const [
            {
              'targetType': 'item',
              'targetId': 'renamed',
              'sectionId': 'general',
              'title': 'My personal name',
            },
          ],
          completedItemIds: progressB,
        );

        expect(
          attendeeA.items.map((item) => item.title),
          containsAll(['Pack shoes', 'Dance bag', 'Newly added']),
        );
        expect(
          attendeeB.items.singleWhere((item) => item.id == 'renamed').title,
          'My personal name',
        );
        expect(attendeeA.completedItemIds, progressA);
        expect(attendeeB.completedItemIds, progressB);
        expect(
          checklistProgressKey('general', 'renamed'),
          isNot(checklistProgressKey('routine', 'renamed')),
        );
      },
    );

    test('deleted personal structure does not change shared state', () {
      const sections = [
        ChecklistSection(
          id: 'general',
          title: 'General',
          kind: 'general',
          sortOrder: 0,
        ),
      ];
      const items = [
        ChecklistItem(
          id: 'water',
          sectionId: 'general',
          title: 'Water',
          sortOrder: 0,
          isGroup: false,
        ),
      ];

      final attendeeA = ChecklistState.fromRawData(
        sections: sections,
        items: items,
        overrides: const [
          {
            'targetType': 'item',
            'targetId': 'water',
            'sectionId': 'general',
            'isDeleted': true,
          },
        ],
      );
      final attendeeB = ChecklistState.fromRawData(
        sections: sections,
        items: items,
        overrides: const [],
      );

      expect(attendeeA.items, isEmpty);
      expect(attendeeB.items.single.title, 'Water');
    });
  });
}
