import 'package:flutter/material.dart';

import '/calendar/event_form_widget.dart';
export 'add_event_model.dart';

class AddEventWidget extends StatelessWidget {
  const AddEventWidget({super.key});

  static String routeName = 'AddEvent';
  static String routePath = '/addEvent';

  @override
  Widget build(BuildContext context) => const EventFormWidget();
}
