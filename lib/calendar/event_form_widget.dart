import 'package:flutter/material.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/calendar/calendar/calendar_widget.dart';
import '/calendar/pdf_schedule/pdf_schedule_import_widget.dart';
import '/calendar/pdf_schedule/pdf_schedule_permissions.dart';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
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
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  final _reminderOptions = <String>{};

  String? _eventType;
  String? _repeat;
  DateTime? _start;
  DateTime? _repeatUntil;
  int _durationMinutes = 60;
  bool _saving = false;
  bool _enableEventBoard = false;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    if (event == null) return;

    _nameController.text = event.title;
    _locationController.text = event.location;
    _notesController.text = event.notes;
    _eventType =
        eventTypes.contains(event.eventType) ? event.eventType : 'Other';
    _start = event.start;
    _repeat = event.recurrence.isEmpty ? null : event.recurrence;
    final start = event.start;
    final end = event.end;
    if (start != null && end != null && end.isAfter(start)) {
      _durationMinutes =
          end.difference(start).inMinutes.clamp(1, 5256000).toInt();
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
      setState(() => _repeatUntil = DateTime(
            date.year,
            date.month,
            date.day,
            start.hour,
            start.minute,
          ));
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
        : actions.generateRecurrenceDates(
            start,
            _repeatUntil!,
            _repeat!,
          );
    final eventReferences = <DocumentReference>[];
    final endOffset = Duration(minutes: _durationMinutes);

    for (final occurrenceStart in occurrenceStarts) {
      final reference = TimelineEventsRecord.createDoc(owner);
      await reference.set(createTimelineEventsRecordData(
        title: _nameController.text.trim(),
        start: occurrenceStart,
        end: eventTypeHasEndTime(type) ? occurrenceStart.add(endOffset) : null,
        location:
            eventTypeHasLocation(type) ? _locationController.text.trim() : null,
        notes: eventTypeHasNotes(type) ? _notesController.text.trim() : null,
        ownerRef: owner,
        attendeeRefs: attendees,
        priority: eventPriorityForType(type),
        recurrence: _repeat,
        eventType: type,
        eventBoardEnabled: _enableEventBoard ? true : null,
      ));
      eventReferences.add(reference);
    }

    return eventReferences;
  }

  void _scheduleReminders(TimelineEventsRecord event) {
    final start = event.start;
    if (start == null || currentUserReference == null) return;

    final reminderTimes = <String, DateTime Function(DateTime)>{
      '1 week before': functions.oneWeekBefore,
      '1 day before': functions.oneDayBefore,
      '1 hour before': functions.oneHourBefore,
      '1 month before': functions.oneMonthBefore,
    };
    for (final reminder in _reminderOptions) {
      final scheduledTime = reminderTimes[reminder]!(start);
      if (!scheduledTime.isAfter(DateTime.now())) continue;
      triggerPushNotification(
        notificationTitle: 'Upcoming: ${event.title}',
        notificationText: 'Starts in ${reminder.replaceFirst(' before', '')}!',
        scheduledTime: scheduledTime,
        notificationSound: 'default',
        userRefs: [currentUserReference!],
        initialPageName: 'EventDetails',
        parameterData: {'eventR': event},
      );
    }
  }

  Future<void> _save() async {
    final type = _eventType;
    if (type == null || _nameController.text.trim().isEmpty || _start == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Choose an event type, name, and start time.')),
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
        if (_reminderOptions.isNotEmpty) {
          _scheduleReminders(
            await TimelineEventsRecord.getDocumentOnce(event.reference),
          );
        }
      } else {
        final references = await _createEvents();
        if (references.isEmpty) {
          throw StateError('No event occurrences were generated.');
        }
        if (_reminderOptions.isNotEmpty) {
          final createdEvent =
              await TimelineEventsRecord.getDocumentOnce(references.first);
          _scheduleReminders(createdEvent);
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Event updated.' : 'Event saved.'),
        ),
      );
      context.pushNamed(CalendarWidget.routeName);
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
        backgroundColor: const Color(0xFFF7F6F8),
        foregroundColor: const Color(0xFF302D37),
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
                  value: null, child: Text('Does not repeat')),
              DropdownMenuItem<String?>(value: 'Daily', child: Text('Daily')),
              DropdownMenuItem<String?>(value: 'Weekly', child: Text('Weekly')),
              DropdownMenuItem<String?>(
                  value: 'Monthly', child: Text('Monthly')),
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
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _reminderOptions.add(option);
                      } else {
                        _reminderOptions.remove(option);
                      }
                    }),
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
  }) =>
      TextField(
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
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
