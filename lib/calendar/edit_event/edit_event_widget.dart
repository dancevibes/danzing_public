import 'package:flutter/material.dart';

import '/backend/schema/timeline_events_record.dart';
import '/calendar/event_form_widget.dart';
export 'edit_event_model.dart';

class EditEventWidget extends StatelessWidget {
  const EditEventWidget({
    super.key,
    required this.eventR,
  });

  final TimelineEventsRecord? eventR;

  static String routeName = 'EditEvent';
  static String routePath = '/editEvent';

  @override
  Widget build(BuildContext context) => EventFormWidget(event: eventR);
}
