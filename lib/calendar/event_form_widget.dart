import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/notifications/notification_service.dart';
import '/calendar/calendar/calendar_widget.dart';
import '/calendar/checklists/checklist_data.dart';
import '/calendar/checklists/checklist_template_editor_widget.dart';
import '/calendar/pdf_schedule/pdf_schedule_import_widget.dart';
import '/calendar/pdf_schedule/pdf_schedule_permissions.dart';
import '/components/dz_design_system.dart';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';

import 'event_form_components.dart';
import 'event_type_style.dart';

class EventFormWidget extends StatefulWidget {
  const EventFormWidget({super.key, this.event});

  final TimelineEventsRecord? event;

  @override
  State<EventFormWidget> createState() => _EventFormWidgetState();
}

class _EventFormWidgetState extends State<EventFormWidget> {
  final _checklistData = ChecklistData(
    FirebaseFirestore.instance,
    FirebaseFunctions.instance,
  );
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  final _reminderOptions = <String>{};

  bool _reminderOptionsLoaded = false;
  Object? _reminderLoadError;
  String? _eventType;
  String? _repeat;
  DateTime? _start;
  DateTime? _repeatUntil;
  int _durationMinutes = 60;
  bool _saving = false;
  bool _enableEventBoard = false;
  bool _loadingRoutines = false;
  String? _routineLoadError;
  String? _selectedTemplateId;
  List<DocumentReference> _selectedRoutineRefs = [];
  List<RoutinesRecord> _availableRoutines = [];
  late Future<void> _templateDefaults;

  bool get _isEditing => widget.event != null;
  bool get _isEventCreator =>
      widget.event?.reference.parent.parent?.path ==
      currentUserReference?.path;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    final userRef = currentUserReference;
    _templateDefaults = userRef == null
        ? Future<void>.value()
        : _checklistData.ensureDefaultTemplates(userRef);
    if (event == null) {
      _reminderOptionsLoaded = true;
      _loadAvailableRoutines();
      return;
    }

    _reminderOptionsLoaded = !_isEventCreator;
    if (_isEventCreator) {
      _loadReminderOptions(event);
    }
    _nameController.text = event.title;
    _locationController.text = event.location;
    _notesController.text = event.notes;
    _eventType = eventTypes.contains(event.eventType)
        ? event.eventType
        : 'Other';
    _start = event.start;
    _repeat = event.recurrence.isEmpty ? null : event.recurrence;
    _selectedRoutineRefs = List<DocumentReference>.from(event.routineRefs);
    _loadAvailableRoutines();
    final start = event.start;
    final end = event.end;
    if (start != null && end != null && end.isAfter(start)) {
      _durationMinutes = end
          .difference(start)
          .inMinutes
          .clamp(1, 5256000)
          .toInt();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseStart() async {
    final selected = await showStartDateTimePicker(
      context,
      initialDateTime: _start,
    );
    if (selected == null) return;
    setState(() {
      _start = selected;
      if (_eventType != null &&
          eventTypeHasEndTime(_eventType!) &&
          _durationMinutes <= 0) {
        _durationMinutes = 60;
      }
    });
  }

  Future<void> _chooseRepeatUntil() async {
    final start = _start;
    if (start == null) return;
    final firstDate = DateTime(start.year, start.month, start.day);
    final lastDate = DateTime(2050);
    var initialDate = _repeatUntil ?? start.add(const Duration(days: 30));
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date != null) {
      setState(
        () => _repeatUntil = DateTime(
          date.year,
          date.month,
          date.day,
          start.hour,
          start.minute,
        ),
      );
    }
  }

  Future<void> _openScheduleImporter() async {
    final eventType = _eventType;
    if (eventType == null ||
        !canUsePdfSchedule(currentUserDocument) ||
        (eventType != 'Competition' && eventType != 'Convention')) {
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PdfScheduleImportWidget(eventType: eventType),
      ),
    );
  }

  Future<void> _loadAvailableRoutines() async {
    final userRef = currentUserReference;
    if (userRef == null) return;
    if (mounted) setState(() => _loadingRoutines = true);
    _routineLoadError = null;
    try {
      final queries = <Future<List<RoutinesRecord>>>[
        queryRoutinesRecordOnce(
          queryBuilder: (query) => query.where('createdBy', isEqualTo: userRef),
          limit: 100,
        ),
        queryRoutinesRecordOnce(
          queryBuilder: (query) =>
              query.where('invitedUsers', arrayContains: userRef),
          limit: 100,
        ),
      ];
      final teamRef = currentUserDocument?.teamRef;
      final isAdmin =
          currentUserDocument?.isAdmin == true ||
          currentUserDocument?.userRole.toLowerCase() == 'admin';
      if (teamRef != null && isAdmin) {
        queries.add(
          queryRoutinesRecordOnce(
            queryBuilder: (query) => query.where('teamRef', isEqualTo: teamRef),
            limit: 100,
          ),
        );
      }

      final results = await Future.wait(queries);
      final routines = <String, RoutinesRecord>{};
      for (final record in results.expand((records) => records)) {
        if (!record.isArchive) routines[record.reference.path] = record;
      }
      if (mounted) {
        setState(() {
          _availableRoutines = routines.values.toList()
            ..sort((a, b) => a.routineName.compareTo(b.routineName));
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _routineLoadError = error.toString());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to load routines: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingRoutines = false);
    }
  }

  Future<void> _createTemplateFromEventForm() async {
    final name = await _promptForTemplateName();
    if (name == null || name.trim().isEmpty) return;
    final userRef = currentUserReference;
    if (userRef == null) return;
    try {
      final templateRef = await _checklistData.createTemplate(
        userRef: userRef,
        name: name,
        category: _eventType ?? 'Other',
      );
      final savedTemplate = await Navigator.of(context)
          .push<DocumentReference<Map<String, dynamic>>>(
            MaterialPageRoute(
              builder: (_) =>
                  ChecklistTemplateEditorWidget(templateRef: templateRef),
            ),
          );
      if (mounted && savedTemplate != null) {
        setState(() => _selectedTemplateId = savedTemplate.id);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to create template: $error')),
        );
      }
    }
  }

  Future<String?> _promptForTemplateName() {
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
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Future<List<DocumentReference>> _createEvents() async {
    final owner = currentUserReference;
    final start = _start;
    final type = _eventType;
    if (owner == null || start == null || type == null) {
      throw StateError('An event type and start date/time are required.');
    }

    var attendees = <DocumentReference>[owner];
    final teamRef = currentUserDocument?.teamRef;
    if (teamRef != null) {
      final teamMembers = await queryUsersRecordOnce(
        queryBuilder: (usersRecord) =>
            usersRecord.where('teamRef', isEqualTo: teamRef),
      );
      attendees = teamMembers.map((member) => member.reference).toList();
      if (!attendees.contains(owner)) attendees.add(owner);
    }

    final occurrenceStarts = _repeat == null
        ? <DateTime>[start]
        : actions.generateRecurrenceDates(start, _repeatUntil!, _repeat!);
    final eventReferences = <DocumentReference>[];
    final endOffset = Duration(minutes: _durationMinutes);

    for (final occurrenceStart in occurrenceStarts) {
      final reference = TimelineEventsRecord.createDoc(owner);
      await reference.set(
        createTimelineEventsRecordData(
          title: _nameController.text.trim(),
          start: occurrenceStart,
          end: eventTypeHasEndTime(type)
              ? occurrenceStart.add(endOffset)
              : null,
          location: eventTypeHasLocation(type)
              ? _locationController.text.trim()
              : null,
          notes: eventTypeHasNotes(type) ? _notesController.text.trim() : null,
          ownerRef: owner,
          attendeeRefs: attendees,
          routineRefs: _selectedRoutineRefs,
          priority: eventPriorityForType(type),
          recurrence: _repeat,
          eventType: type,
          eventBoardEnabled: _enableEventBoard ? true : null,
        ),
      );
      eventReferences.add(reference);
    }

    return eventReferences;
  }

  Future<void> _scheduleReminders(TimelineEventsRecord event) async {
    const offsets = {
      '1 month before': 'month',
      '1 week before': 'week',
      '1 day before': 'day',
      '1 hour before': 'hour',
    };
    await scheduleEventCountdowns(
      event,
      _reminderOptions.map((option) => offsets[option]!).toSet(),
    );
  }

  Future<void> _loadReminderOptions(TimelineEventsRecord event) async {
    const optionNames = {
      'month': '1 month before',
      'week': '1 week before',
      'day': '1 day before',
      'hour': '1 hour before',
    };
    try {
      final offsets = await getEventCountdownOffsets(event);
      if (!mounted) return;
      setState(() {
        _reminderOptions
          ..clear()
          ..addAll(offsets.map((offset) => optionNames[offset]).whereType<String>());
        _reminderOptionsLoaded = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _reminderLoadError = error;
        _reminderOptionsLoaded = true;
      });
    }
  }

  Future<void> _save() async {
    final type = _eventType;
    if (type == null || _nameController.text.trim().isEmpty || _start == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choose an event type, name, and start time.'),
        ),
      );
      return;
    }
    if (!_isEditing && _repeat != null && _repeatUntil == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose when this repeating event ends.')),
      );
      return;
    }

    setState(() => _saving = true);
    var eventSaved = false;
    Object? checklistSetupError;
    Object? reminderSetupError;
    try {
      if (_isEditing) {
        final event = widget.event!;
        final data = createTimelineEventsRecordData(
          title: _nameController.text.trim(),
          start: _start,
          end: eventTypeHasEndTime(type)
              ? _start!.add(Duration(minutes: _durationMinutes))
              : null,
          location: eventTypeHasLocation(type)
              ? _locationController.text.trim()
              : null,
          notes: eventTypeHasNotes(type) ? _notesController.text.trim() : null,
          ownerRef: event.ownerRef ?? currentUserReference,
          priority: event.hasEventType()
              ? eventPriorityForType(type)
              : event.priority,
          recurrence: _repeat,
          eventType: type,
          routineRefs: _selectedRoutineRefs,
        );
        if (!eventTypeHasEndTime(type)) {
          data['end'] = FieldValue.delete();
        }
        if (!eventTypeHasLocation(type)) {
          data['location'] = FieldValue.delete();
        }
        if (_repeat == null && event.recurrence.isNotEmpty) {
          data['recurrence'] = FieldValue.delete();
        }
        await event.reference.update(data);
        eventSaved = true;
        try {
          await _checklistData.initializeEventChecklist(
            eventRef: event.reference,
          );
        } catch (error) {
          checklistSetupError = error;
        }
        if (_isEventCreator &&
            _reminderOptionsLoaded &&
            _reminderLoadError == null) {
          await _scheduleReminders(
            await TimelineEventsRecord.getDocumentOnce(event.reference),
          );
        } else if (_isEventCreator) {
          reminderSetupError = _reminderLoadError ??
              StateError('The current reminder selection is still loading.');
        }
      } else {
        final references = await _createEvents();
        if (references.isEmpty) {
          throw StateError('No event occurrences were generated.');
        }
        eventSaved = true;
        if (_selectedTemplateId != null || _selectedRoutineRefs.isNotEmpty) {
          for (final reference in references) {
            try {
              await _checklistData.initializeEventChecklist(
                eventRef: reference,
                templateId: _selectedTemplateId,
              );
            } catch (error) {
              checklistSetupError ??= error;
            }
          }
        }
        for (final reference in references) {
          final createdEvent = await TimelineEventsRecord.getDocumentOnce(
            reference,
          );
          await _scheduleReminders(createdEvent);
        }
      }

      if (!mounted) return;
      final warnings = <String>[
        if (checklistSetupError != null)
          'Checklist setup failed: $checklistSetupError. Edit the event to retry.',
        if (reminderSetupError != null)
          'Reminder selections were not changed: $reminderSetupError',
      ];
      final message = warnings.isEmpty
          ? (_isEditing ? 'Event updated.' : 'Event saved.')
          : 'Event saved, but ${warnings.join(' ')}';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      context.pushNamed(CalendarWidget.routeName);
    } catch (error) {
      if (!mounted) return;
      final message = eventSaved
          ? 'Event details may already be saved. Check the calendar before trying again: $error'
          : 'Unable to save event: $error';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = _eventType;
    final selectedColor = type == null ? null : eventTypeColor(type);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F8),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: dzPageBackButtonForRoute(context),
        backgroundColor: FlutterFlowTheme.of(context).primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(_isEditing ? 'Edit event' : 'Add event'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            EventTypeSelector(
              selectedType: type,
              onSelected: (value) {
                setState(() {
                  if (type != null &&
                      eventTypeHasEndTime(type) &&
                      !eventTypeHasEndTime(value)) {
                    _durationMinutes = 60;
                  }
                  _eventType = value;
                  if (!eventTypeHasRepeat(value)) _repeat = null;
                });
              },
            ),
            if (!_isEditing && canUsePdfSchedule(currentUserDocument)) ...[
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE3E1E8)),
                ),
                child: SwitchListTile(
                  value: _enableEventBoard,
                  onChanged: (value) =>
                      setState(() => _enableEventBoard = value),
                  title: const Text(
                    'Enable Event Board',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Give event attendees a place for announcements and questions.',
                  ),
                  secondary: const Icon(Icons.forum_outlined),
                  activeThumbColor: selectedColor ?? const Color(0xFF51477D),
                ),
              ),
            ],
            if (type != null) ...[
              const SizedBox(height: 24),
              _sectionLabel('Event Name'),
              const SizedBox(height: 8),
              _textField(
                controller: _nameController,
                hint: 'Name this event',
                textCapitalization: TextCapitalization.sentences,
              ),
              if ((type == 'Competition' || type == 'Convention') &&
                  canUsePdfSchedule(currentUserDocument)) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _openScheduleImporter,
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 19),
                  label: Text('Import $type schedule from PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: selectedColor,
                    side: BorderSide(
                      color: selectedColor!.withValues(alpha: .45),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              EventTimeDurationPicker(
                start: _start,
                durationMinutes: _durationMinutes,
                showDuration: eventTypeHasEndTime(type),
                onChooseStart: _chooseStart,
                onDurationChanged: (value) =>
                    setState(() => _durationMinutes = value),
              ),
              if (eventTypeHasLocation(type)) ...[
                const SizedBox(height: 18),
                _sectionLabel('Location'),
                const SizedBox(height: 8),
                _textField(
                  controller: _locationController,
                  hint: 'Studio, venue, or address',
                  icon: Icons.place_outlined,
                  textCapitalization: TextCapitalization.words,
                ),
              ],
              if (eventTypeHasNotes(type)) ...[
                const SizedBox(height: 18),
                _sectionLabel('Notes'),
                const SizedBox(height: 8),
                _textField(
                  controller: _notesController,
                  hint: 'Add useful details',
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
              if (eventTypeHasRepeat(type)) ...[
                const SizedBox(height: 18),
                _repeatSection(type),
              ],
              if (eventTypeHasReminders(type)) ...[
                const SizedBox(height: 18),
                _remindersSection(selectedColor!),
              ],
              const SizedBox(height: 18),
              _routineSection(selectedColor!),
              if (!_isEditing) ...[
                const SizedBox(height: 18),
                _checklistTemplateSection(selectedColor!),
              ],
              const SizedBox(height: 26),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: selectedColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Save event'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _checklistTemplateSection(Color color) => FutureBuilder<void>(
    future: _templateDefaults,
    builder: (context, seedSnapshot) {
      if (seedSnapshot.hasError) {
        return _surface(
          child: Text(
            'Unable to load checklist templates: ${seedSnapshot.error}',
          ),
        );
      }
      if (seedSnapshot.connectionState != ConnectionState.done) {
        return _surface(
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      final userRef = currentUserReference;
      if (userRef == null) {
        return const Text('Sign in to choose an event checklist.');
      }
      return _surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionLabel('Event checklist (optional)'),
            const SizedBox(height: 4),
            const Text(
              'Choose a template, or skip this step. Each attendee gets independent progress.',
              style: TextStyle(fontSize: 12, color: Color(0xFF777381)),
            ),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _checklistData.watchTemplates(userRef),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Unable to load templates: ${snapshot.error}');
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator();
                }
                final templates = snapshot.data!.docs;
                final selectedExists = templates.any(
                  (template) => template.id == _selectedTemplateId,
                );
                return DropdownButtonFormField<String?>(
                  initialValue: selectedExists ? _selectedTemplateId : null,
                  decoration: const InputDecoration(
                    labelText: 'Checklist template',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Skip checklist'),
                    ),
                    for (final template in templates)
                      DropdownMenuItem<String?>(
                        value: template.id,
                        child: Text(
                          template.data()['name'] as String? ?? 'Checklist',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _selectedTemplateId = value),
                );
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _createTemplateFromEventForm,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create a new checklist'),
              style: OutlinedButton.styleFrom(foregroundColor: color),
            ),
          ],
        ),
      );
    },
  );

  Widget _routineSection(Color color) => _surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Routines'),
        const SizedBox(height: 4),
        const Text(
          'Routine sections will be added to the event checklist automatically.',
          style: TextStyle(fontSize: 12, color: Color(0xFF777381)),
        ),
        const SizedBox(height: 8),
        if (_loadingRoutines)
          const LinearProgressIndicator()
        else if (_routineLoadError != null)
          Text('Unable to load routines: $_routineLoadError')
        else if (_availableRoutines.isEmpty)
          const Text('No routines are available to associate.')
        else ...[
          if (_selectedRoutineRefs.isEmpty)
            const Text('No routines selected.')
          else
            Wrap(
              spacing: 6,
              children: [
                for (final routine in _availableRoutines)
                  if (_selectedRoutineRefs.contains(routine.reference))
                    Chip(
                      label: Text(routine.routineName),
                      onDeleted: () => setState(
                        () => _selectedRoutineRefs.remove(routine.reference),
                      ),
                      deleteIconColor: color,
                    ),
              ],
            ),
          if (_selectedRoutineRefs.length >
              _availableRoutines
                  .where(
                    (routine) =>
                        _selectedRoutineRefs.contains(routine.reference),
                  )
                  .length)
            Text(
              '${_selectedRoutineRefs.length} routines associated; some are unavailable to edit.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _selectRoutines,
              icon: const Icon(Icons.library_add_outlined, size: 18),
              label: Text(
                _selectedRoutineRefs.isEmpty
                    ? 'Associate routines'
                    : 'Edit routine selection',
              ),
              style: OutlinedButton.styleFrom(foregroundColor: color),
            ),
          ),
        ],
      ],
    ),
  );

  Future<void> _selectRoutines() async {
    final controller = TextEditingController();
    final currentSelection = _selectedRoutineRefs
        .map((reference) => reference.path)
        .toSet();
    final selectedPaths = await showDialog<Set<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, dialogSetState) {
          final query = controller.text.trim().toLowerCase();
          final routines = _availableRoutines
              .where(
                (routine) => routine.routineName.toLowerCase().contains(query),
              )
              .toList();
          return AlertDialog(
            title: const Text('Associate routines'),
            content: SizedBox(
              width: 440,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search routines',
                    ),
                    onChanged: (_) => dialogSetState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: routines.isEmpty
                        ? const Center(child: Text('No matching routines.'))
                        : ListView.builder(
                            itemCount: routines.length,
                            itemBuilder: (context, index) {
                              final routine = routines[index];
                              final selected = currentSelection.contains(
                                routine.reference.path,
                              );
                              return CheckboxListTile(
                                value: selected,
                                title: Text(routine.routineName),
                                onChanged: (value) => dialogSetState(() {
                                  if (value == true) {
                                    currentSelection.add(
                                      routine.reference.path,
                                    );
                                  } else {
                                    currentSelection.remove(
                                      routine.reference.path,
                                    );
                                  }
                                }),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, currentSelection),
                child: const Text('Done'),
              ),
            ],
          );
        },
      ),
    );
    controller.dispose();
    if (selectedPaths == null || !mounted) return;
    final existingByPath = {
      for (final reference in _selectedRoutineRefs) reference.path: reference,
    };
    final availableByPath = {
      for (final routine in _availableRoutines)
        routine.reference.path: routine.reference,
    };
    setState(() {
      _selectedRoutineRefs = [
        for (final path in selectedPaths)
          if (availableByPath[path] != null)
            availableByPath[path]!
          else if (existingByPath[path] != null)
            existingByPath[path]!,
      ];
    });
  }

  Widget _repeatSection(String type) {
    return _surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Repeat'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            initialValue: _repeat,
            decoration: _inputDecoration(),
            items: const [
              DropdownMenuItem<String?>(
                value: null,
                child: Text('Does not repeat'),
              ),
              DropdownMenuItem<String?>(value: 'Daily', child: Text('Daily')),
              DropdownMenuItem<String?>(value: 'Weekly', child: Text('Weekly')),
              DropdownMenuItem<String?>(
                value: 'Monthly',
                child: Text('Monthly'),
              ),
            ],
            onChanged: (value) => setState(() {
              _repeat = value;
              if (value != null && _repeatUntil == null && _start != null) {
                _repeatUntil = _start!.add(const Duration(days: 30));
              }
            }),
          ),
          if (_repeat != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _chooseRepeatUntil,
              icon: const Icon(Icons.event_repeat_outlined, size: 18),
              label: Text(
                _repeatUntil == null
                    ? 'Choose repeat end date'
                    : 'Repeat until ${_dateLabel(_repeatUntil!)}',
              ),
            ),
          ],
          if (type == 'Rehearsal')
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Set a recurring schedule for regular rehearsals.',
                style: TextStyle(fontSize: 12, color: Color(0xFF777381)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _remindersSection(Color color) => _surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Reminders'),
        const SizedBox(height: 4),
        const Text(
          'Choose when you would like to be notified.',
          style: TextStyle(fontSize: 12, color: Color(0xFF777381)),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in [
              '1 month before',
              '1 week before',
              '1 day before',
              '1 hour before',
            ])
              FilterChip(
                label: Text(option),
                selected: _reminderOptions.contains(option),
                onSelected: (!_isEditing ||
                        (_isEventCreator &&
                            _reminderOptionsLoaded &&
                            _reminderLoadError == null))
                    ? (selected) => setState(() {
                          if (selected) {
                            _reminderOptions.add(option);
                          } else {
                            _reminderOptions.remove(option);
                          }
                        })
                    : null,
                selectedColor: color.withValues(alpha: .14),
                checkmarkColor: color,
                side: const BorderSide(color: Color(0xFFE3E1E8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                showCheckmark: true,
              ),
          ],
        ),
        if (_isEditing && !_isEventCreator)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Only the event creator can configure reminders.',
              style: TextStyle(fontSize: 12, color: Color(0xFF777381)),
            ),
          ),
        if (_reminderLoadError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Could not load the current reminder selection: $_reminderLoadError',
              style: const TextStyle(fontSize: 12, color: Color(0xFFB3261E)),
            ),
          ),
      ],
    ),
  );

  Widget _sectionLabel(String label) => Text(
    label,
    style: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: Color(0xFF383540),
    ),
  );

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    int maxLines = 1,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) => TextField(
    controller: controller,
    maxLines: maxLines,
    textCapitalization: textCapitalization,
    decoration: _inputDecoration(hint: hint, icon: icon),
  );

  InputDecoration _inputDecoration({String? hint, IconData? icon}) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: icon == null ? null : Icon(icon, size: 19),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE3E1E8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE3E1E8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF766A9F)),
        ),
      );

  Widget _surface({required Widget child}) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE3E1E8)),
    ),
    child: child,
  );

  String _dateLabel(DateTime date) => '${date.month}/${date.day}/${date.year}';
}
