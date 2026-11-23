import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:rxdart/rxdart.dart';

const checklistTemplateDefaults = <ChecklistTemplateDefault>[
  ChecklistTemplateDefault(
    id: 'system_competition',
    name: 'Competition',
    category: 'Competition',
    items: [
      'Dance shoes',
      'Costume pieces',
      'Safety pins',
      'Phone charger',
      'Water',
      'Hair gel',
      'Hair comb',
      'Makeup',
      'First Aid supplies',
      'Team jacket',
      'Snacks',
      'Lunch/Dinner',
      'Phone',
      'Earbuds',
    ],
  ),
  ChecklistTemplateDefault(
    id: 'system_convention',
    name: 'Convention',
    category: 'Convention',
    items: [
      'Dance shoes',
      'Costume pieces',
      'Convention number',
      'Phone charger',
      'Water',
      'Snacks',
      'Hair gel',
      'Hair comb',
      'Makeup',
      'First Aid supplies',
      'Team jacket',
      'Phone',
      'Earbuds/Headphones',
    ],
  ),
  ChecklistTemplateDefault(
    id: 'system_class',
    name: 'Class',
    category: 'Class',
    items: [
      'Dance shoes',
      'Water',
      'Snacks',
      'Hair comb',
      'Makeup',
      'Team jacket',
      'Phone',
      'Earbuds',
    ],
  ),
];

class ChecklistTemplateDefault {
  const ChecklistTemplateDefault({
    required this.id,
    required this.name,
    required this.category,
    required this.items,
  });

  final String id;
  final String name;
  final String category;
  final List<String> items;
}

class ChecklistSection {
  const ChecklistSection({
    required this.id,
    required this.title,
    required this.kind,
    required this.sortOrder,
    this.routineRef,
    this.isDeleted = false,
  });

  final String id;
  final String title;
  final String kind;
  final int sortOrder;
  final DocumentReference? routineRef;
  final bool isDeleted;

  factory ChecklistSection.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return ChecklistSection(
      id: document.id,
      title: data['title'] as String? ?? '',
      kind: data['kind'] as String? ?? 'general',
      sortOrder: data['sortOrder'] as int? ?? 0,
      routineRef: data['routineRef'] as DocumentReference?,
      isDeleted: data['isDeleted'] as bool? ?? false,
    );
  }

  factory ChecklistSection.fromOverride(String id, Map<String, dynamic> data) =>
      ChecklistSection(
        id: id,
        title: data['title'] as String? ?? '',
        kind: data['kind'] as String? ?? 'general',
        sortOrder: data['sortOrder'] as int? ?? 0,
        routineRef: data['routineRef'] as DocumentReference?,
        isDeleted: data['isDeleted'] as bool? ?? false,
      );
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.sectionId,
    required this.title,
    required this.sortOrder,
    required this.isGroup,
    this.parentId,
    this.isDeleted = false,
  });

  final String id;
  final String sectionId;
  final String title;
  final int sortOrder;
  final bool isGroup;
  final String? parentId;
  final bool isDeleted;

  factory ChecklistItem.fromDocument(
    String sectionId,
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return ChecklistItem(
      id: document.id,
      sectionId: sectionId,
      title: data['title'] as String? ?? '',
      sortOrder: data['sortOrder'] as int? ?? 0,
      isGroup: data['isGroup'] as bool? ?? false,
      parentId: data['parentId'] as String?,
      isDeleted: data['isDeleted'] as bool? ?? false,
    );
  }

  factory ChecklistItem.fromOverride(String id, Map<String, dynamic> data) =>
      ChecklistItem(
        id: id,
        sectionId: data['sectionId'] as String? ?? '',
        title: data['title'] as String? ?? '',
        sortOrder: data['sortOrder'] as int? ?? 0,
        isGroup: data['isGroup'] as bool? ?? false,
        parentId: data['parentId'] as String?,
        isDeleted: data['isDeleted'] as bool? ?? false,
      );
}

class ChecklistState {
  const ChecklistState({
    required this.sections,
    required this.items,
    required this.completedItemIds,
  });

  final List<ChecklistSection> sections;
  final List<ChecklistItem> items;
  final Set<String> completedItemIds;

  factory ChecklistState.merge({
    required List<ChecklistSection> sections,
    required List<ChecklistItem> items,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> overrides,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> progress,
  }) {
    return ChecklistState.fromRawData(
      sections: sections,
      items: items,
      overrides: overrides.map((document) => document.data()).toList(),
      completedItemIds: {
        for (final document in progress)
          if (document.data()['completed'] == true)
            checklistProgressKey(
              document.data()['sectionId'] as String? ?? '',
              document.data()['itemId'] as String? ?? '',
            ),
      },
    );
  }

  factory ChecklistState.fromRawData({
    required List<ChecklistSection> sections,
    required List<ChecklistItem> items,
    required List<Map<String, dynamic>> overrides,
    Set<String> completedItemIds = const {},
  }) {
    final mergedSections = {
      for (final section in sections) section.id: section,
    };
    final mergedItems = {
      for (final item in items) _itemKey(item.sectionId, item.id): item,
    };

    for (final data in overrides) {
      final targetId = data['targetId'] as String? ?? '';
      if (data['targetType'] == 'section') {
        mergedSections[targetId] = ChecklistSection.fromOverride(targetId, {
          if (mergedSections.containsKey(targetId)) ...{
            'title': mergedSections[targetId]!.title,
            'kind': mergedSections[targetId]!.kind,
            'sortOrder': mergedSections[targetId]!.sortOrder,
            'routineRef': mergedSections[targetId]!.routineRef,
            'isDeleted': mergedSections[targetId]!.isDeleted,
          },
          ...data,
        });
      } else if (data['targetType'] == 'item') {
        final sectionId = data['sectionId'] as String? ?? '';
        final key = _itemKey(sectionId, targetId);
        final existing = mergedItems[key];
        mergedItems[key] = ChecklistItem.fromOverride(targetId, {
          if (existing != null) ...{
            'sectionId': existing.sectionId,
            'title': existing.title,
            'sortOrder': existing.sortOrder,
            'isGroup': existing.isGroup,
            'parentId': existing.parentId,
            'isDeleted': existing.isDeleted,
          },
          ...data,
        });
      }
    }

    return ChecklistState(
      sections: mergedSections.values
          .where((section) => !section.isDeleted)
          .sortedByOrder((section) => section.sortOrder),
      items: mergedItems.values
          .where((item) => !item.isDeleted)
          .sortedByOrder((item) => item.sortOrder),
      completedItemIds: completedItemIds,
    );
  }
}

String _itemKey(String sectionId, String itemId) => '$sectionId\u0000$itemId';

String checklistProgressKey(String sectionId, String itemId) => base64Url
    .encode(utf8.encode(jsonEncode([sectionId, itemId])))
    .replaceAll('=', '');

extension<T> on Iterable<T> {
  List<T> sortedByOrder(int Function(T value) order) =>
      toList()..sort((a, b) => order(a).compareTo(order(b)));
}

class ChecklistData {
  ChecklistData(this.firestore, this.functions);

  final FirebaseFirestore firestore;
  final FirebaseFunctions functions;

  CollectionReference<Map<String, dynamic>> templateCollection(
    DocumentReference userRef,
  ) => userRef.collection('checklistTemplates');

  Future<void> ensureDefaultTemplates(DocumentReference userRef) async {
    final templates = templateCollection(userRef);
    for (final template in checklistTemplateDefaults) {
      final templateRef = templates.doc(template.id);
      await firestore.runTransaction((transaction) async {
        if ((await transaction.get(templateRef)).exists) return;
        final sectionRef = templateRef.collection('sections').doc('general');
        transaction.set(templateRef, {
          'name': template.name,
          'category': template.category,
          'isSystemCopy': true,
          'systemTemplateId': template.id,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        transaction.set(sectionRef, {
          'title': 'General',
          'kind': 'general',
          'sortOrder': 0,
          'isDeleted': false,
        });
        for (
          var itemIndex = 0;
          itemIndex < template.items.length;
          itemIndex++
        ) {
          transaction
              .set(sectionRef.collection('items').doc('item_$itemIndex'), {
                'title': template.items[itemIndex],
                'sortOrder': itemIndex,
                'isGroup': false,
                'isDeleted': false,
              });
        }
      });
    }

    final profile = await userRef.get();
    final profileValue = profile.data();
    final profileData = profileValue is Map
        ? Map<String, dynamic>.from(profileValue)
        : <String, dynamic>{};
    const legacyTemplates = <String, ({String name, String category})>{
      'savedChecklist': (name: 'My saved checklist', category: 'Other'),
      'customChecklist': (name: 'My custom checklist', category: 'Other'),
      'customClassChecklist': (name: 'My Class checklist', category: 'Class'),
      'customConventionChecklist': (
        name: 'My Convention checklist',
        category: 'Convention',
      ),
      'customPhotoChecklist': (
        name: 'My Photoshoot checklist',
        category: 'Photoshoot',
      ),
    };
    for (final entry in legacyTemplates.entries) {
      final rawItems = profileData[entry.key];
      if (rawItems is! List) continue;
      final items = rawItems.whereType<String>().toList();
      if (items.isEmpty) continue;

      final templateRef = templates.doc('legacy_${entry.key}');
      final existingTemplate = await templateRef.get();
      if (existingTemplate.exists &&
          (existingTemplate.data()?['migratedFromLegacyProfile'] != true ||
              existingTemplate.data()?['legacyMigrationComplete'] == true)) {
        continue;
      }
      await _writeLegacyTemplate(
        templateRef: templateRef,
        name: entry.value.name,
        category: entry.value.category,
        items: items,
      );
    }
  }

  Future<void> _writeLegacyTemplate({
    required DocumentReference<Map<String, dynamic>> templateRef,
    required String name,
    required String category,
    required List<String> items,
  }) async {
    final sectionRef = templateRef.collection('sections').doc('general');
    final templateSnapshot = await templateRef.get();
    final sectionSnapshot = await sectionRef.get();
    final initialBatch = firestore.batch();
    var hasInitialWrites = false;
    if (!templateSnapshot.exists) {
      initialBatch.set(templateRef, {
        'name': name,
        'category': category,
        'isSystemCopy': false,
        'migratedFromLegacyProfile': true,
        'legacyMigrationComplete': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      hasInitialWrites = true;
    }
    if (!sectionSnapshot.exists) {
      initialBatch.set(sectionRef, {
        'title': 'General',
        'kind': 'general',
        'sortOrder': 0,
        'isDeleted': false,
      });
      hasInitialWrites = true;
    }
    if (hasInitialWrites) {
      await initialBatch.commit();
    }

    final existingItems = await sectionRef.collection('items').get();
    final existingItemIds = existingItems.docs.map((item) => item.id).toSet();
    for (var start = 0; start < items.length; start += 400) {
      final batch = firestore.batch();
      var hasItemWrites = false;
      for (
        var index = start;
        index < items.length && index < start + 400;
        index++
      ) {
        final itemId = 'legacy_$index';
        if (existingItemIds.contains(itemId)) continue;
        batch.set(sectionRef.collection('items').doc(itemId), {
          'title': items[index],
          'sortOrder': index,
          'isGroup': false,
          'isDeleted': false,
        });
        hasItemWrites = true;
      }
      if (hasItemWrites) {
        await batch.commit();
      }
    }
    await templateRef.update({
      'legacyMigrationComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchTemplates(
    DocumentReference userRef,
  ) => templateCollection(userRef).orderBy('createdAt').snapshots();

  Stream<ChecklistState> watchTemplate(DocumentReference templateRef) {
    return templateRef.collection('sections').snapshots().switchMap((
      sectionSnapshot,
    ) {
      final sections = sectionSnapshot.docs
          .map(ChecklistSection.fromDocument)
          .toList();
      final itemStreams = sectionSnapshot.docs.map(
        (section) => section.reference
            .collection('items')
            .snapshots()
            .map(
              (items) => items.docs
                  .map((item) => ChecklistItem.fromDocument(section.id, item))
                  .toList(),
            ),
      );
      final itemsStream = itemStreams.isEmpty
          ? Stream.value(<List<ChecklistItem>>[])
          : CombineLatestStream.list(itemStreams);

      return itemsStream.map(
        (items) => ChecklistState.merge(
          sections: sections,
          items: items.expand((sectionItems) => sectionItems).toList(),
          overrides: const [],
          progress: const [],
        ),
      );
    });
  }

  Stream<ChecklistState> watchEventChecklist({
    required DocumentReference eventRef,
    required String attendeeUid,
  }) {
    final participantRef = eventRef
        .collection('attendeeChecklists')
        .doc(attendeeUid);
    final overridesStream = participantRef
        .collection('structureOverrides')
        .snapshots()
        .map((snapshot) => snapshot.docs);
    final progressStream = participantRef
        .collection('progress')
        .snapshots()
        .map((snapshot) => snapshot.docs);

    return eventRef.collection('checklistSections').snapshots().switchMap((
      sectionSnapshot,
    ) {
      final sections = sectionSnapshot.docs
          .map(ChecklistSection.fromDocument)
          .toList();
      final itemStreams = sectionSnapshot.docs.map(
        (section) => section.reference
            .collection('items')
            .snapshots()
            .map(
              (items) => items.docs
                  .map((item) => ChecklistItem.fromDocument(section.id, item))
                  .toList(),
            ),
      );
      final itemsStream = itemStreams.isEmpty
          ? Stream.value(<List<ChecklistItem>>[])
          : CombineLatestStream.list(itemStreams);

      return Rx.combineLatest3(
        itemsStream,
        overridesStream,
        progressStream,
        (items, overrides, progress) => ChecklistState.merge(
          sections: sections,
          items: items.expand((sectionItems) => sectionItems).toList(),
          overrides: overrides,
          progress: progress,
        ),
      );
    });
  }

  Future<DocumentReference<Map<String, dynamic>>> createTemplate({
    required DocumentReference userRef,
    required String name,
    String? category,
  }) async {
    final templateRef = templateCollection(userRef).doc();
    final batch = firestore.batch();
    batch.set(templateRef, {
      'name': name.trim(),
      'category': category ?? 'Other',
      'isSystemCopy': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(templateRef.collection('sections').doc('general'), {
      'title': 'General',
      'kind': 'general',
      'sortOrder': 0,
      'isDeleted': false,
    });
    await batch.commit();
    return templateRef;
  }

  Future<void> updateTemplateMetadata(
    DocumentReference templateRef, {
    String? name,
    String? category,
  }) => templateRef.update({
    if (name != null) 'name': name.trim(),
    if (category != null) 'category': category,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> addSection({
    required DocumentReference templateRef,
    required String title,
    required int sortOrder,
  }) {
    final sectionRef = templateRef.collection('sections').doc();
    return sectionRef.set({
      'title': title.trim(),
      'kind': 'general',
      'sortOrder': sortOrder,
      'isDeleted': false,
    });
  }

  Future<void> saveTemplateItem({
    required DocumentReference sectionRef,
    required String id,
    required String title,
    required int sortOrder,
    required bool isGroup,
    String? parentId,
  }) => sectionRef.collection('items').doc(id).set({
    'title': title.trim(),
    'sortOrder': sortOrder,
    'isGroup': isGroup,
    'parentId': parentId,
    'isDeleted': false,
  }, SetOptions(merge: true));

  Future<void> deleteTemplateNode({
    required DocumentReference sectionRef,
    required String id,
  }) async {
    final itemCollection = sectionRef.collection('items');
    final snapshot = await itemCollection.get();
    final childrenByParent = <String, List<String>>{};
    for (final document in snapshot.docs) {
      final parentId = document.data()['parentId'] as String?;
      if (parentId == null) continue;
      childrenByParent.putIfAbsent(parentId, () => []).add(document.id);
    }

    final itemIds = <String>[id];
    final included = <String>{id};
    for (var index = 0; index < itemIds.length; index++) {
      for (final childId in childrenByParent[itemIds[index]] ?? const []) {
        if (included.add(childId)) itemIds.add(childId);
      }
    }

    for (var start = 0; start < itemIds.length; start += 400) {
      final batch = firestore.batch();
      for (final itemId in itemIds.skip(start).take(400)) {
        batch.set(itemCollection.doc(itemId), {
          'isDeleted': true,
        }, SetOptions(merge: true));
      }
      await batch.commit();
    }
  }

  Future<void> deleteTemplateSection(DocumentReference sectionRef) =>
      sectionRef.update({'isDeleted': true});

  Future<void> setCompleted({
    required DocumentReference eventRef,
    required String attendeeUid,
    required String sectionId,
    required String itemId,
    required bool completed,
  }) => eventRef
      .collection('attendeeChecklists')
      .doc(attendeeUid)
      .collection('progress')
      .doc(checklistProgressKey(sectionId, itemId))
      .set({
        'sectionId': sectionId,
        'itemId': itemId,
        'completed': completed,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> applyEventStructureChange({
    required DocumentReference eventRef,
    required String scope,
    required String operation,
    required String targetType,
    required String targetId,
    required Map<String, dynamic> values,
  }) async {
    await functions.httpsCallable('applyEventChecklistStructure').call({
      'eventPath': eventRef.path,
      'scope': scope,
      'operation': operation,
      'targetType': targetType,
      'targetId': targetId,
      'values': values,
    });
  }

  Future<void> initializeEventChecklist({
    required DocumentReference eventRef,
    String? templateId,
  }) async {
    await functions.httpsCallable('initializeEventChecklist').call({
      'eventPath': eventRef.path,
      if (templateId != null) 'templateId': templateId,
    });
  }

  Future<void> saveEventChecklistAsTemplate({
    required DocumentReference eventRef,
    required DocumentReference templateRef,
  }) async {
    await functions.httpsCallable('saveEventChecklistAsTemplate').call({
      'eventPath': eventRef.path,
      'templatePath': templateRef.path,
    });
  }
}
