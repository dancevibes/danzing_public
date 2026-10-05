import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'event_type_style.dart';

const _maxTimelineDurationMinutes = 1440;
const _maxManualDurationMinutes = 5256000;

class EventTypeSelector extends StatelessWidget {
  const EventTypeSelector({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  final String? selectedType;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Event Type',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in eventTypes)
              _EventTypeChip(
                type: type,
                selected: type == selectedType,
                onTap: () => onSelected(type),
              ),
          ],
        ),
      ],
    );
  }
}

class _EventTypeChip extends StatelessWidget {
  const _EventTypeChip({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final String type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = eventTypeColor(type);
    return Material(
      color: selected ? color : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border:
                Border.all(color: selected ? color : const Color(0xFFE3E1E8)),
          ),
          child: Text(
            type,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class EventTimeDurationPicker extends StatefulWidget {
  const EventTimeDurationPicker({
    super.key,
    required this.start,
    required this.durationMinutes,
    this.showDuration = true,
    required this.onChooseStart,
    required this.onDurationChanged,
  });

  final DateTime? start;
  final int durationMinutes;
  final bool showDuration;
  final Future<void> Function() onChooseStart;
  final ValueChanged<int> onDurationChanged;

  @override
  State<EventTimeDurationPicker> createState() =>
      _EventTimeDurationPickerState();
}

class _EventTimeDurationPickerState extends State<EventTimeDurationPicker> {
  late final TextEditingController _durationController;

  @override
  void initState() {
    super.initState();
    _durationController =
        TextEditingController(text: '${widget.durationMinutes}');
  }

  @override
  void didUpdateWidget(covariant EventTimeDurationPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.durationMinutes != widget.durationMinutes &&
        _durationController.text != '${widget.durationMinutes}') {
      _durationController.value = TextEditingValue(
        text: '${widget.durationMinutes}',
        selection: TextSelection.collapsed(
          offset: '${widget.durationMinutes}'.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  String _durationLabel(int minutes) {
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    if (hours == 0) return '$remainder min';
    if (remainder == 0) return '$hours hr';
    return '$hours hr $remainder min';
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.start;
    final duration = widget.durationMinutes > 0 ? widget.durationMinutes : 1;
    final end = start?.add(Duration(minutes: duration));
    final sliderValue =
        duration.clamp(15, _maxTimelineDurationMinutes).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3E1E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Date & time',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: widget.onChooseStart,
            icon: const Icon(Icons.calendar_month_outlined, size: 19),
            label: Text(
              start == null
                  ? 'Choose start date and time'
                  : '${_dateLabel(start)}  ·  ${_timeLabel(start)}',
            ),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              foregroundColor: const Color(0xFF454052),
              side: const BorderSide(color: Color(0xFFE3E1E8)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          if (start != null && widget.showDuration) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TimeValue(label: 'START', value: _timeLabel(start)),
                _TimeValue(
                  label: 'END',
                  value: end == null ? '—' : _timeLabel(end),
                  alignEnd: true,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.circle, size: 10, color: Color(0xFF536F8D)),
                Expanded(
                  child: Slider(
                    min: 15,
                    max: _maxTimelineDurationMinutes.toDouble(),
                    divisions: 95,
                    value: sliderValue,
                    onChanged: (value) => widget.onDurationChanged(
                      (value / 15).round() * 15,
                    ),
                  ),
                ),
                const Icon(Icons.circle, size: 13, color: Color(0xFF536F8D)),
              ],
            ),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Drag to adjust duration',
                    style: TextStyle(fontSize: 12, color: Color(0xFF777381)),
                  ),
                ),
                const Text(
                  'Duration',
                  style: TextStyle(fontSize: 12, color: Color(0xFF777381)),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      isDense: true,
                      suffixText: 'min',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 9,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFFE3E1E8),
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      final minutes = int.tryParse(value);
                      if (minutes != null &&
                          minutes > 0 &&
                          minutes <= _maxManualDurationMinutes) {
                        widget.onDurationChanged(minutes);
                      }
                    },
                    onEditingComplete: () {
                      final minutes = int.tryParse(_durationController.text);
                      if (minutes == null ||
                          minutes <= 0 ||
                          minutes > _maxManualDurationMinutes) {
                        _durationController.text = '$duration';
                      }
                      FocusScope.of(context).unfocus();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _durationLabel(duration),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _dateLabel(DateTime value) =>
      '${value.month}/${value.day}/${value.year}';

  String _timeLabel(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

class _TimeValue extends StatelessWidget {
  const _TimeValue({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 0.8,
              color: Color(0xFF777381),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ],
      );
}

Future<DateTime?> showStartDateTimePicker(
  BuildContext context, {
  DateTime? initialDateTime,
}) async {
  var selected = initialDateTime ?? DateTime.now();
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (context) => Container(
      height: 340,
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const Text(
                  'Start date & time',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(selected),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
          Expanded(
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.dateAndTime,
              minimumDate: selected.isBefore(DateTime.now())
                  ? selected
                  : DateTime.now().subtract(const Duration(days: 1)),
              maximumDate: DateTime(2050),
              initialDateTime: selected,
              onDateTimeChanged: (value) => selected = value,
            ),
          ),
        ],
      ),
    ),
  );
}
