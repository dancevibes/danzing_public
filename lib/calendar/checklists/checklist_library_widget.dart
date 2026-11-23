import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/calendar/checklists/checklist_data.dart';
import '/calendar/checklists/checklist_template_editor_widget.dart';
import '/calendar/event_type_style.dart';

class ChecklistLibraryWidget extends StatefulWidget {
  const ChecklistLibraryWidget({super.key});

  @override
  State<ChecklistLibraryWidget> createState() => _ChecklistLibraryWidgetState();
}

class _ChecklistLibraryWidgetState extends State<ChecklistLibraryWidget> {
  final _data = ChecklistData(
    FirebaseFirestore.instance,
    FirebaseFunctions.instance,
  );
  late Future<void> _ensureDefaults;

  @override
  void initState() {
    super.initState();
    _ensureDefaults = _initializeDefaults();
  }

  Future<void> _initializeDefaults() async {
    final userRef = currentUserReference;
    if (userRef == null) return;
    await _data.ensureDefaultTemplates(userRef);
  }

  Future<void> _createTemplate() async {
    final name = await _promptForName();
    if (name == null || name.trim().isEmpty) return;
    final userRef = currentUserReference;
    if (userRef == null) {
      _showMessage('Sign in to create a template.');
      return;
    }

    try {
      final templateRef = await _data.createTemplate(
        userRef: userRef,
        name: name,
      );
      await _openEditor(templateRef);
    } catch (error) {
      _showMessage('Unable to create template: $error');
    }
  }

  Future<void> _openEditor(
    DocumentReference<Map<String, dynamic>> templateRef,
  ) async {
    await Navigator.of(context).push<DocumentReference<Map<String, dynamic>>>(
      MaterialPageRoute(
        builder: (_) => ChecklistTemplateEditorWidget(templateRef: templateRef),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _deleteTemplate(
    DocumentReference<Map<String, dynamic>> templateRef,
    String name,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete template?'),
            content: Text('Delete "$name" from your template library?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) {
      return;
    }

    try {
      await _deleteTemplateTree(templateRef);
    } catch (error) {
      _showMessage('Unable to delete template: $error');
    }
  }

  Future<void> _deleteTemplateTree(
    DocumentReference<Map<String, dynamic>> templateRef,
  ) async {
    final sections = await templateRef.collection('sections').get();
    final references = <DocumentReference>[];
    for (final section in sections.docs) {
      final items = await section.reference.collection('items').get();
      references.addAll(items.docs.map((item) => item.reference));
      references.add(section.reference);
    }
    references.add(templateRef);

    for (var start = 0; start < references.length; start += 400) {
      final batch = FirebaseFirestore.instance.batch();
      for (final reference in references.skip(start).take(400)) {
        batch.delete(reference);
      }
      await batch.commit();
    }
  }

  Future<String?> _promptForName() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create a checklist template'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Template name'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final userRef = currentUserReference;
    if (userRef == null) {
      return const Center(child: Text('Sign in to view checklist templates.'));
    }

    return FutureBuilder<void>(
      future: _ensureDefaults,
      builder: (context, seedSnapshot) {
        if (seedSnapshot.hasError) {
          return Center(
            child: Text(
              'Unable to load checklist templates: '
              '${seedSnapshot.error}',
            ),
          );
        }
        if (seedSnapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _data.watchTemplates(userRef),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text('Unable to load templates: ${snapshot.error}'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final systemTemplates =
                <QueryDocumentSnapshot<Map<String, dynamic>>>[];
            final personalTemplates =
                <QueryDocumentSnapshot<Map<String, dynamic>>>[];
            for (final template in snapshot.data!.docs) {
              if (template.data()['isSystemCopy'] == true) {
                systemTemplates.add(template);
              } else {
                personalTemplates.add(template);
              }
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _sectionHeading(
                  'Template library',
                  'Reusable packing lists. Previews are bullets, not checkboxes.',
                ),
                for (final template in systemTemplates) _templateCard(template),
                const SizedBox(height: 18),
                _sectionHeading(
                  'My templates',
                  'Your own checklists and customized starter copies.',
                ),
                if (personalTemplates.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Create a template to keep a checklist you reuse.',
                    ),
                  ),
                for (final template in personalTemplates)
                  _templateCard(template),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _createTemplate,
                  icon: const Icon(Icons.add),
                  label: const Text('Create template'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _sectionHeading(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
  );

  Widget _templateCard(QueryDocumentSnapshot<Map<String, dynamic>> template) {
    final data = template.data();
    final category = data['category'] as String? ?? 'Other';
    final color = eventTypeColor(category);
    final templateRef = template.reference;
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ExpansionTile(
        key: PageStorageKey(template.reference.path),
        title: Text(
          data['name'] as String? ?? 'Checklist',
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(category),
        leading: Icon(Icons.list_alt_rounded, color: color),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
        children: [
          StreamBuilder<ChecklistState>(
            stream: _data.watchTemplate(templateRef),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Unable to load preview: ${snapshot.error}');
              }
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: LinearProgressIndicator(),
                );
              }

              final state = snapshot.data!;
              if (state.items.isEmpty) {
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('No items yet.'),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final section in state.sections)
                    if (state.items.any((item) => item.sectionId == section.id))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (state.sections.length > 1)
                              Text(
                                section.title,
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            for (final item in _flattenItems(
                              state,
                              section.id,
                              null,
                            ))
                              Padding(
                                padding: EdgeInsets.only(
                                  left: 12.0 * item.depth,
                                  top: 2,
                                  bottom: 2,
                                ),
                                child: Text('•  ${item.item.title}'),
                              ),
                          ],
                        ),
                      ),
                ],
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _openEditor(templateRef),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Customize'),
              ),
              if (data['isSystemCopy'] != true)
                IconButton(
                  tooltip: 'Delete template',
                  onPressed: () => _deleteTemplate(
                    templateRef,
                    data['name'] as String? ?? 'Checklist',
                  ),
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<({ChecklistItem item, int depth})> _flattenItems(
    ChecklistState state,
    String sectionId,
    String? parentId, [
    int depth = 0,
  ]) {
    final children =
        state.items
            .where(
              (item) =>
                  item.sectionId == sectionId && item.parentId == parentId,
            )
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return [
      for (final item in children) ...[
        (item: item, depth: depth),
        if (item.isGroup)
          ..._flattenItems(state, sectionId, item.id, depth + 1),
      ],
    ];
  }
}
