import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

import '/components/dz_design_system.dart';

import '/calendar/checklists/checklist_data.dart';
import '/calendar/event_type_style.dart';

class ChecklistTemplateEditorWidget extends StatefulWidget {
  const ChecklistTemplateEditorWidget({super.key, required this.templateRef});

  final DocumentReference<Map<String, dynamic>> templateRef;

  @override
  State<ChecklistTemplateEditorWidget> createState() =>
      _ChecklistTemplateEditorWidgetState();
}

class _ChecklistTemplateEditorWidgetState
    extends State<ChecklistTemplateEditorWidget> {
  final _data = ChecklistData(
    FirebaseFirestore.instance,
    FirebaseFunctions.instance,
  );
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTemplate();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplate() async {
    try {
      final snapshot = await widget.templateRef.get();
      if (!snapshot.exists) throw StateError('Checklist template not found.');
      final data = snapshot.data()!;
      _nameController.text = data['name'] as String? ?? '';
      _categoryController.text = data['category'] as String? ?? 'Other';
    } catch (error) {
      _loadError = error.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveTemplate() async {
    if (_nameController.text.trim().isEmpty) {
      _showMessage('Enter a template name.');
      return;
    }
    setState(() => _saving = true);
    try {
      await _data.updateTemplateMetadata(
        widget.templateRef,
        name: _nameController.text,
        category: _categoryController.text.trim().isEmpty
            ? 'Other'
            : _categoryController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(widget.templateRef);
    } catch (error) {
      _showMessage('Unable to save template: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addSection(ChecklistState state) async {
    final title = await _textPrompt(title: 'New section', hint: 'Section name');
    if (title == null || title.trim().isEmpty) return;
    await _run(
      () => _data.addSection(
        templateRef: widget.templateRef,
        title: title,
        sortOrder: state.sections.length,
      ),
    );
  }

  Future<void> _editSection(ChecklistSection section) async {
    final title = await _textPrompt(
      title: 'Edit section',
      hint: 'Section name',
      initialValue: section.title,
    );
    if (title == null || title.trim().isEmpty) return;
    await _run(
      () => widget.templateRef.collection('sections').doc(section.id).update({
        'title': title.trim(),
      }),
    );
  }

  Future<void> _deleteSection(ChecklistSection section) async {
    if (!await _confirmDelete('Delete this section and its preview items?')) {
      return;
    }
    await _run(
      () => _data.deleteTemplateSection(
        widget.templateRef.collection('sections').doc(section.id),
      ),
    );
  }

  Future<void> _editItem(ChecklistItem item, ChecklistSection section) async {
    final title = await _textPrompt(
      title: item.isGroup ? 'Edit sub-checklist' : 'Edit item',
      hint: 'Name',
      initialValue: item.title,
    );
    if (title == null || title.trim().isEmpty) return;
    await _run(
      () => _data.saveTemplateItem(
        sectionRef: widget.templateRef.collection('sections').doc(section.id),
        id: item.id,
        title: title,
        sortOrder: item.sortOrder,
        isGroup: item.isGroup,
        parentId: item.parentId,
      ),
    );
  }

  Future<void> _addItem({
    required ChecklistSection section,
    required ChecklistState state,
    String? parentId,
    bool isGroup = false,
  }) async {
    final title = await _textPrompt(
      title: isGroup ? 'New sub-checklist' : 'New checklist item',
      hint: 'Name',
    );
    if (title == null || title.trim().isEmpty) return;
    final sectionRef = widget.templateRef
        .collection('sections')
        .doc(section.id);
    final itemRef = sectionRef.collection('items').doc();
    final siblings = state.items
        .where(
          (item) => item.sectionId == section.id && item.parentId == parentId,
        )
        .length;
    await _run(
      () => _data.saveTemplateItem(
        sectionRef: sectionRef,
        id: itemRef.id,
        title: title,
        sortOrder: siblings,
        isGroup: isGroup,
        parentId: parentId,
      ),
    );
  }

  Future<void> _deleteItem(ChecklistItem item, ChecklistSection section) async {
    final prompt = item.isGroup
        ? 'Delete "${item.title}" and its contents?'
        : 'Delete "${item.title}"?';
    if (!await _confirmDelete(prompt)) return;
    await _run(
      () => _data.deleteTemplateNode(
        sectionRef: widget.templateRef.collection('sections').doc(section.id),
        id: item.id,
      ),
    );
  }

  Future<void> _moveItem(
    ChecklistItem item,
    ChecklistSection section,
    ChecklistState state,
    int direction,
  ) async {
    final siblings =
        state.items
            .where(
              (candidate) =>
                  candidate.sectionId == section.id &&
                  candidate.parentId == item.parentId,
            )
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final index = siblings.indexWhere((candidate) => candidate.id == item.id);
    final nextIndex = index + direction;
    if (index < 0 || nextIndex < 0 || nextIndex >= siblings.length) return;
    final other = siblings[nextIndex];
    final sectionRef = widget.templateRef
        .collection('sections')
        .doc(section.id);
    final batch = FirebaseFirestore.instance.batch();
    batch.update(sectionRef.collection('items').doc(item.id), {
      'sortOrder': other.sortOrder,
    });
    batch.update(sectionRef.collection('items').doc(other.id), {
      'sortOrder': item.sortOrder,
    });
    await _run(batch.commit);
  }

  Future<void> _moveSection(
    ChecklistSection section,
    ChecklistState state,
    int direction,
  ) async {
    final sections = state.sections;
    final index = sections.indexWhere(
      (candidate) => candidate.id == section.id,
    );
    final nextIndex = index + direction;
    if (index < 0 || nextIndex < 0 || nextIndex >= sections.length) return;
    final other = sections[nextIndex];
    final batch = FirebaseFirestore.instance.batch();
    batch.update(widget.templateRef.collection('sections').doc(section.id), {
      'sortOrder': other.sortOrder,
    });
    batch.update(widget.templateRef.collection('sections').doc(other.id), {
      'sortOrder': section.sortOrder,
    });
    await _run(batch.commit);
  }

  Future<String?> _textPrompt({
    required String title,
    required String hint,
    String initialValue = '',
  }) async {
    final controller = TextEditingController(text: initialValue);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      _showMessage('Unable to update template: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: dzPageBackButtonForRoute(context),
          title: const Text('Edit checklist template'),
        ),
        body: Center(child: Text('Unable to load template: $_loadError')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: dzPageBackButtonForRoute(context),
        title: const Text('Edit checklist template'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _saveTemplate,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: StreamBuilder<ChecklistState>(
        stream: _data.watchTemplate(widget.templateRef),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load checklist items: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final state = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Template name'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Event category',
                  hintText: 'Competition, Convention, Class, or Other',
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 20),
              for (final section in state.sections)
                _sectionCard(section, state),
              OutlinedButton.icon(
                onPressed: () => _addSection(state),
                icon: const Icon(Icons.add),
                label: const Text('Add section'),
              ),
              const SizedBox(height: 12),
              Text(
                'Template previews use bullet points. Checkmarks are only for event-specific lists.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionCard(ChecklistSection section, ChecklistState state) {
    final category = _categoryController.text.trim();
    final color = eventTypeColor(category);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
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
                PopupMenuButton<String>(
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
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'up', child: Text('Move up')),
                    PopupMenuItem(value: 'down', child: Text('Move down')),
                    PopupMenuItem(value: 'edit', child: Text('Edit section')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete section'),
                    ),
                  ],
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
            for (final item in _children(state, section.id, null))
              _itemPreview(item, section, state, 0),
            TextButton.icon(
              onPressed: () => _addItem(section: section, state: state),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add item'),
              style: TextButton.styleFrom(alignment: Alignment.centerLeft),
            ),
            TextButton.icon(
              onPressed: () =>
                  _addItem(section: section, state: state, isGroup: true),
              icon: const Icon(Icons.create_new_folder_outlined, size: 18),
              label: const Text('Add sub-checklist'),
              style: TextButton.styleFrom(alignment: Alignment.centerLeft),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemPreview(
    ChecklistItem item,
    ChecklistSection section,
    ChecklistState state,
    int depth,
  ) {
    final children = _children(state, section.id, item.id);
    return Padding(
      padding: EdgeInsets.only(left: 14.0 * depth),
      child: Column(
        children: [
          Row(
            children: [
              const Text('•  '),
              Expanded(
                child: Text(
                  item.title,
                  style: item.isGroup
                      ? const TextStyle(fontWeight: FontWeight.w600)
                      : null,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (action) {
                  switch (action) {
                    case 'up':
                      _moveItem(item, section, state, -1);
                    case 'down':
                      _moveItem(item, section, state, 1);
                    case 'edit':
                      _editItem(item, section);
                    case 'delete':
                      _deleteItem(item, section);
                    case 'addItem':
                      _addItem(
                        section: section,
                        state: state,
                        parentId: item.id,
                      );
                    case 'addGroup':
                      _addItem(
                        section: section,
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
            _itemPreview(child, section, state, depth + 1),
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
