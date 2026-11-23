import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/calendar/checklists/checklist_data.dart';
import '/calendar/checklists/checklist_section_expansion.dart';
import '/calendar/checklists/checklist_template_editor_widget.dart';
import '/calendar/event_type_style.dart';

class EventChecklistWidget extends StatefulWidget {
  const EventChecklistWidget({
    super.key,
    required this.eventRef,
    required this.eventType,
    required this.showEmptyChecklist,
    required this.hasSourceTemplate,
  });

  final DocumentReference eventRef;
  final String eventType;
  final bool showEmptyChecklist;
  final bool hasSourceTemplate;

  @override
  State<EventChecklistWidget> createState() => _EventChecklistWidgetState();
}

class _EventChecklistWidgetState extends State<EventChecklistWidget> {
  final _data = ChecklistData(
    FirebaseFirestore.instance,
    FirebaseFunctions.instance,
  );
  final _sectionExpansion = ChecklistSectionExpansion();
  bool _busy = false;

  String? get _attendeeUid => currentUserReference?.id;

  @override
  void didUpdateWidget(covariant EventChecklistWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventRef.path != widget.eventRef.path) {
      _sectionExpansion.clear();
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<String?> _changeScope() => showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Apply checklist changes'),
      content: const Text(
        'Choose who should see this structural change. Completion status stays personal.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, 'personal'),
          child: const Text('Just for me'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, 'shared'),
          child: const Text('Everyone in this event'),
        ),
      ],
    ),
  );

  Future<void> _apply({
    required String scope,
    required String operation,
    required String targetType,
    required String targetId,
    required Map<String, dynamic> values,
  }) async {
    setState(() => _busy = true);
    try {
      await _data.applyEventStructureChange(
        eventRef: widget.eventRef,
        scope: scope,
        operation: operation,
        targetType: targetType,
        targetId: targetId,
        values: values,
      );
    } catch (error) {
      _message('Unable to update checklist: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _promptAndApply({
    required String title,
    required String targetType,
    required String targetId,
    required String operation,
    required Map<String, dynamic> values,
    String initialValue = '',
    bool needsName = true,
  }) async {
    var changedValues = values;
    if (needsName) {
      final name = await _promptForName(title, initialValue);
      if (name == null || name.trim().isEmpty) return;
      changedValues = {...values, 'title': name.trim()};
    }
    final scope = await _changeScope();
    if (scope == null) return;
    await _apply(
      scope: scope,
      operation: operation,
      targetType: targetType,
      targetId: targetId,
      values: changedValues,
    );
  }

  Future<String?> _promptForName(String title, [String initialValue = '']) {
    final controller = TextEditingController(text: initialValue);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Name'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _addSection(ChecklistState state) async {
    final id = FirebaseFirestore.instance.collection('_checklist_ids').doc().id;
    await _promptAndApply(
      title: 'Add checklist section',
      targetType: 'section',
      targetId: id,
      operation: 'upsert',
      values: {'kind': 'general', 'sortOrder': state.sections.length},
    );
  }

  Future<void> _addItem({
    required ChecklistSection section,
    required ChecklistState state,
    String? parentId,
    bool isGroup = false,
  }) async {
    final id = FirebaseFirestore.instance.collection('_checklist_ids').doc().id;
    final siblings = state.items
        .where(
          (item) => item.sectionId == section.id && item.parentId == parentId,
        )
        .length;
    await _promptAndApply(
      title: isGroup ? 'Add sub-checklist' : 'Add checklist item',
      targetType: 'item',
      targetId: id,
      operation: 'upsert',
      values: {
        'sectionId': section.id,
        'parentId': parentId,
        'isGroup': isGroup,
        'sortOrder': siblings,
      },
    );
  }

  Future<void> _editSection(ChecklistSection section) => _promptAndApply(
    title: 'Edit section',
    targetType: 'section',
    targetId: section.id,
    operation: 'upsert',
    initialValue: section.title,
    values: {'kind': section.kind, 'sortOrder': section.sortOrder},
  );

  Future<void> _editItem(ChecklistItem item) => _promptAndApply(
    title: item.isGroup ? 'Edit sub-checklist' : 'Edit item',
    targetType: 'item',
    targetId: item.id,
    operation: 'upsert',
    initialValue: item.title,
    values: {
      'sectionId': item.sectionId,
      'parentId': item.parentId,
      'isGroup': item.isGroup,
      'sortOrder': item.sortOrder,
    },
  );

  Future<void> _deleteSection(ChecklistSection section) async {
    if (!await _confirmDelete('Delete "${section.title}" and its items?')) {
      return;
    }
    final scope = await _changeScope();
    if (scope == null) return;
    await _apply(
      scope: scope,
      operation: 'delete',
      targetType: 'section',
      targetId: section.id,
      values: const {},
    );
  }

  Future<void> _deleteItem(ChecklistItem item) async {
    final prompt = item.isGroup
        ? 'Delete "${item.title}" and its contents?'
        : 'Delete "${item.title}"?';
    if (!await _confirmDelete(prompt)) return;
    final scope = await _changeScope();
    if (scope == null) return;
    await _apply(
      scope: scope,
      operation: 'delete',
      targetType: 'item',
      targetId: item.id,
      values: {'sectionId': item.sectionId},
    );
  }

  Future<bool> _confirmDelete(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _moveSection(
    ChecklistSection section,
    ChecklistState state,
    int direction,
  ) async {
    final index = state.sections.indexWhere((item) => item.id == section.id);
    final next = index + direction;
    if (index < 0 || next < 0 || next >= state.sections.length) return;
    final scope = await _changeScope();
    if (scope == null) return;
    await _apply(
      scope: scope,
      operation: 'swapOrder',
      targetType: 'section',
      targetId: section.id,
      values: {'otherId': state.sections[next].id},
    );
  }

  Future<void> _moveItem(
    ChecklistItem item,
    ChecklistState state,
    int direction,
  ) async {
    final siblings =
        state.items
            .where(
              (candidate) =>
                  candidate.sectionId == item.sectionId &&
                  candidate.parentId == item.parentId,
            )
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final index = siblings.indexWhere((candidate) => candidate.id == item.id);
    final next = index + direction;
    if (index < 0 || next < 0 || next >= siblings.length) return;
    final scope = await _changeScope();
    if (scope == null) return;
    await _apply(
      scope: scope,
      operation: 'swapOrder',
      targetType: 'item',
      targetId: item.id,
      values: {'sectionId': item.sectionId, 'otherId': siblings[next].id},
    );
  }

  Future<void> _toggleProgress(ChecklistItem item, bool completed) async {
    final attendeeUid = _attendeeUid;
    if (attendeeUid == null) {
      _message('Sign in to update checklist progress.');
      return;
    }
    try {
      await _data.setCompleted(
        eventRef: widget.eventRef,
        attendeeUid: attendeeUid,
        sectionId: item.sectionId,
        itemId: item.id,
        completed: completed,
      );
    } catch (error) {
      _message('Unable to update checklist progress: $error');
    }
  }

  Future<void> _saveToTemplate() async {
    final userRef = currentUserReference;
    if (userRef == null) return;
    QueryDocumentSnapshot<Map<String, dynamic>>? selectedTemplate;
    try {
      final templates = await _data.templateCollection(userRef).get();
      if (!mounted) return;
      if (templates.docs.isEmpty) {
        _message('Create or customize a template first.');
        return;
      }
      selectedTemplate =
          await showModalBottomSheet<
            QueryDocumentSnapshot<Map<String, dynamic>>
          >(
            context: context,
            builder: (context) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  const ListTile(
                    title: Text('Save checklist changes to a template'),
                  ),
                  for (final template in templates.docs)
                    ListTile(
                      title: Text(
                        template.data()['name'] as String? ?? 'Checklist',
                      ),
                      subtitle: Text(
                        template.data()['category'] as String? ?? 'Other',
                      ),
                      onTap: () => Navigator.pop(context, template),
                    ),
                ],
              ),
            ),
          );
      final template = selectedTemplate;
      if (template == null) return;
      await _data.saveEventChecklistAsTemplate(
        eventRef: widget.eventRef,
        templateRef: template.reference,
      );
      _message('Checklist changes saved to the selected template.');
    } catch (error) {
      if (!mounted) return;
      final conflictTemplate = selectedTemplate;
      if (error is FirebaseFunctionsException &&
          error.code == 'failed-precondition' &&
          conflictTemplate != null) {
        final reviewTemplate = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Template changed'),
            content: const Text(
              'The selected template has changed since this event checklist was created, or this event predates version tracking. Nothing was saved. Review the current template, or cancel this update; newer template content will not be replaced.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel update'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Review template'),
              ),
            ],
          ),
        );
        if (reviewTemplate != true || !mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => ChecklistTemplateEditorWidget(
              templateRef: conflictTemplate.reference,
            ),
          ),
        );
        return;
      }
      _message('Unable to save changes to template: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendeeUid = _attendeeUid;
    if (attendeeUid == null) {
      return const Center(child: Text('Sign in to view this checklist.'));
    }
    final color = eventTypeColor(widget.eventType);

    return StreamBuilder<ChecklistState>(
      stream: _data.watchEventChecklist(
        eventRef: widget.eventRef,
        attendeeUid: attendeeUid,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Unable to load event checklist: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final state = snapshot.data!;
        if (state.sections.isEmpty && !widget.showEmptyChecklist) {
          return const SizedBox.shrink();
        }
        final generalSections = state.sections.where(
          (section) => section.kind != 'routine',
        );
        final routineSections = state.sections.where(
          (section) => section.kind == 'routine',
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Event checklist',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (widget.hasSourceTemplate)
                    TextButton(
                      onPressed: _busy ? null : _saveToTemplate,
                      child: const Text('Save changes to template'),
                    ),
                  IconButton(
                    tooltip: 'Add section',
                    onPressed: _busy ? null : () => _addSection(state),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (generalSections.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    'General event',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                for (final section in generalSections)
                  _sectionCard(section, state, color),
              ],
              if (routineSections.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 16, left: 4),
                  child: Text(
                    'Routine checklists',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                for (final section in routineSections)
                  _sectionCard(section, state, color),
              ],
              if (state.sections.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No checklist sections yet. Add one to get started.',
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionCard(
    ChecklistSection section,
    ChecklistState state,
    Color color,
  ) {
    final topLevelItems = _children(state, section.id, null);
    final expanded = _sectionExpansion.isExpanded(section.id);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    section.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: expanded ? 'Collapse section' : 'Expand section',
                  onPressed: () =>
                      setState(() => _sectionExpansion.toggle(section.id)),
                  icon: Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                ),
                PopupMenuButton<String>(
                  enabled: !_busy,
                  onSelected: (action) {
                    switch (action) {
                      case 'up':
                        _moveSection(section, state, -1);
                      case 'down':
                        _moveSection(section, state, 1);
                      case 'edit':
                        _editSection(section);
                      case 'delete':
                        _deleteSection(section);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'up', child: Text('Move up')),
                    const PopupMenuItem(
                      value: 'down',
                      child: Text('Move down'),
                    ),
                    if (section.kind != 'routine')
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit section'),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete section'),
                    ),
                  ],
                ),
              ],
            ),
            if (expanded) ...[
              if (topLevelItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text('No items yet.'),
                ),
              for (final item in topLevelItems) _itemRow(item, state, color, 0),
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _addItem(section: section, state: state),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add item'),
                  ),
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _addItem(
                            section: section,
                            state: state,
                            isGroup: true,
                          ),
                    icon: const Icon(
                      Icons.create_new_folder_outlined,
                      size: 18,
                    ),
                    label: const Text('Add sub-checklist'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemRow(
    ChecklistItem item,
    ChecklistState state,
    Color color,
    int depth,
  ) {
    final children = _children(state, item.sectionId, item.id);
    final completed = state.completedItemIds.contains(
      checklistProgressKey(item.sectionId, item.id),
    );
    return Padding(
      padding: EdgeInsets.only(left: 14.0 * depth),
      child: Column(
        children: [
          Row(
            children: [
              if (!item.isGroup)
                Checkbox(
                  value: completed,
                  activeColor: color,
                  onChanged: _busy
                      ? null
                      : (value) => _toggleProgress(item, value == true),
                )
              else
                const SizedBox(width: 48),
              Expanded(
                child: Text(
                  item.title,
                  style: item.isGroup
                      ? const TextStyle(fontWeight: FontWeight.w600)
                      : null,
                ),
              ),
              PopupMenuButton<String>(
                enabled: !_busy,
                onSelected: (action) {
                  switch (action) {
                    case 'up':
                      _moveItem(item, state, -1);
                    case 'down':
                      _moveItem(item, state, 1);
                    case 'edit':
                      _editItem(item);
                    case 'delete':
                      _deleteItem(item);
                    case 'addItem':
                      _addItem(
                        section: state.sections.firstWhere(
                          (section) => section.id == item.sectionId,
                        ),
                        state: state,
                        parentId: item.id,
                      );
                    case 'addGroup':
                      _addItem(
                        section: state.sections.firstWhere(
                          (section) => section.id == item.sectionId,
                        ),
                        state: state,
                        parentId: item.id,
                        isGroup: true,
                      );
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'up', child: Text('Move up')),
                  const PopupMenuItem(value: 'down', child: Text('Move down')),
                  if (item.isGroup) ...[
                    const PopupMenuItem(
                      value: 'addItem',
                      child: Text('Add item'),
                    ),
                    const PopupMenuItem(
                      value: 'addGroup',
                      child: Text('Add sub-checklist'),
                    ),
                  ],
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
          for (final child in children)
            _itemRow(child, state, color, depth + 1),
        ],
      ),
    );
  }

  List<ChecklistItem> _children(
    ChecklistState state,
    String sectionId,
    String? parentId,
  ) =>
      state.items
          .where(
            (item) => item.sectionId == sectionId && item.parentId == parentId,
          )
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
}
