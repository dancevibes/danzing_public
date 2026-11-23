import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/calendar/event_type_style.dart';
import '/components/dz_design_system.dart';
import 'pdf_schedule_permissions.dart';
import 'pdf_schedule_service.dart';

class PdfScheduleImportWidget extends StatefulWidget {
  const PdfScheduleImportWidget({super.key, this.eventType});

  static const routeName = 'PdfScheduleImport';
  static const routePath = '/pdfScheduleImport';

  final String? eventType;

  @override
  State<PdfScheduleImportWidget> createState() =>
      _PdfScheduleImportWidgetState();
}

class _PdfScheduleImportWidgetState extends State<PdfScheduleImportWidget> {
  Uint8List? _bytes;
  String? _fileName;
  PdfScheduleParseResult? _result;
  final _selected = <String>{};
  final _sharedWith = <DocumentReference>{};
  List<UsersRecord> _teamUsers = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadTeamUsers();
  }

  Future<void> _loadTeamUsers() async {
    final teamRef = currentUserDocument?.teamRef;
    if (teamRef == null) return;
    final users = await queryUsersRecordOnce(
      queryBuilder: (query) => query.where('teamRef', isEqualTo: teamRef),
    );
    if (mounted) setState(() => _teamUsers = users);
  }

  Future<void> _pickPdf() async {
    if (!canUsePdfSchedule(currentUserDocument)) {
      _showMessage(
        'PDF schedule imports are available to admins and independent users.',
      );
      return;
    }
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (picked == null || picked.files.single.bytes == null) return;
    setState(() {
      _bytes = picked.files.single.bytes;
      _fileName = picked.files.single.name;
      _result = null;
      _selected.clear();
    });
    await _parse();
  }

  Future<void> _parse({DateTime? defaultDate}) async {
    final bytes = _bytes;
    if (bytes == null) return;
    setState(() => _busy = true);
    final result = await PdfScheduleService.parse(
      bytes,
      studioFilter: currentUserDocument?.studio.isNotEmpty == true
          ? currentUserDocument!.studio
          : null,
      defaultDate: defaultDate,
    );
    if (!mounted) return;
    setState(() {
      _result = result;
      _selected
        ..clear()
        ..addAll(result.events.map((event) => event.deduplicationKey));
      _busy = false;
    });
    if (result.events.isEmpty &&
        result.hasUnscheduledRows &&
        defaultDate == null) {
      final date = await showDatePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
        initialDate: DateTime.now(),
      );
      if (date != null) await _parse(defaultDate: date);
    }
  }

  Future<void> _addEvents() async {
    final result = _result;
    final parent = currentUserReference;
    if (result == null || parent == null) return;
    setState(() => _busy = true);
    final existing = await queryTimelineEventsRecordOnce(parent: parent);
    final existingKeys = existing
        .map(
          (event) =>
              '${event.start?.toIso8601String()}|${event.end?.toIso8601String()}|'
              '${event.title.toLowerCase().trim()}',
        )
        .toSet();
    for (final event in result.events.where(
      (event) => _selected.contains(event.deduplicationKey),
    )) {
      final key =
          '${event.start.toIso8601String()}|${event.end.toIso8601String()}|'
          '${event.title.toLowerCase().trim()}';
      if (existingKeys.contains(key)) continue;
      final reference = TimelineEventsRecord.createDoc(parent);
      await reference.set(
        createTimelineEventsRecordData(
          title: event.title,
          start: event.start,
          end: event.end,
          location: event.studio,
          notes: 'Imported from ${_fileName ?? 'PDF schedule'}',
          ownerRef: parent,
          attendeeRefs: [parent],
          priority: eventPriorityForType(widget.eventType ?? 'Competition'),
          eventType: widget.eventType ?? 'Competition',
        ),
      );
      existingKeys.add(key);
    }
    if (mounted) {
      setState(() => _busy = false);
      _showMessage('Selected schedule items were added without duplicates.');
    }
  }

  Future<void> _savePdf() async {
    final bytes = _bytes;
    final owner = currentUserReference;
    if (bytes == null || owner == null) return;
    setState(() => _busy = true);
    final fileRef = FilesRecord.collection.doc();
    final path = 'users/${owner.id}/pdfs/${fileRef.id}.pdf';
    final url = await uploadData(path, bytes);
    if (url == null) {
      if (mounted) setState(() => _busy = false);
      _showMessage('The PDF could not be uploaded. Nothing was saved.');
      return;
    }
    final viewers = <DocumentReference>{owner, ..._sharedWith};
    await fileRef.set(
      createFilesRecordData(
        fileName: _fileName ?? 'schedule.pdf',
        filePath: path,
        fileType: 'pdf',
        uploadedBy: owner,
        createdAt: DateTime.now(),
        videoUrl: url,
        sharedWith: viewers.toList(),
      ),
    );
    if (mounted) {
      setState(() => _busy = false);
      _showMessage('PDF saved and shared with the selected users.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final eligible = canUsePdfSchedule(currentUserDocument);
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: dzPageBackButtonForRoute(context),
        title: const Text('PDF schedule'),
      ),
      body: !eligible
          ? const Center(
              child: Text(
                'This feature is available to admins and independent users.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ElevatedButton.icon(
                  onPressed: _busy ? null : _pickPdf,
                  icon: const Icon(Icons.upload_file),
                  label: Text(_fileName == null ? 'Choose PDF' : _fileName!),
                ),
                if (_busy) const LinearProgressIndicator(),
                if (result != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    '${result.events.length} schedule items found. Review before saving.',
                  ),
                  ...result.events.map(
                    (event) => CheckboxListTile(
                      value: _selected.contains(event.deduplicationKey),
                      onChanged: (value) => setState(() {
                        if (value == true) {
                          _selected.add(event.deduplicationKey);
                        } else {
                          _selected.remove(event.deduplicationKey);
                        }
                      }),
                      title: Text(event.title),
                      subtitle: Text(
                        '${event.start} - ${event.studio ?? 'Competition schedule'}',
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _busy ? null : _addEvents,
                    child: const Text('Add selected items to calendar'),
                  ),
                  const SizedBox(height: 12),
                  const Text('Share this PDF with:'),
                  ..._teamUsers.map(
                    (user) => CheckboxListTile(
                      value: _sharedWith.contains(user.reference),
                      title: Text(
                        user.displayName.isEmpty
                            ? user.email
                            : user.displayName,
                      ),
                      onChanged: user.reference == currentUserReference
                          ? null
                          : (value) => setState(() {
                              if (value == true) {
                                _sharedWith.add(user.reference);
                              } else {
                                _sharedWith.remove(user.reference);
                              }
                            }),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _busy ? null : _savePdf,
                    child: const Text('Save PDF to files'),
                  ),
                ],
                const SizedBox(height: 24),
                const Text('Saved PDFs'),
                FutureBuilder<List<FilesRecord>>(
                  future: queryFilesRecordOnce(
                    queryBuilder: (filesRecord) => filesRecord
                        .where('fileType', isEqualTo: 'pdf')
                        .where(
                          'sharedWith',
                          arrayContains: currentUserReference,
                        ),
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    if (snapshot.data!.isEmpty) {
                      return const Text('No shared PDFs yet.');
                    }
                    return Column(
                      children: snapshot.data!
                          .map(
                            (file) => ListTile(
                              title: Text(file.fileName),
                              subtitle: Text(
                                'Shared with ${file.sharedWith.length} user(s)',
                              ),
                              onTap: () => launchUrl(Uri.parse(file.videoUrl)),
                              onLongPress: () => _showMessage(
                                'This PDF is visible only to its selected users.',
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
