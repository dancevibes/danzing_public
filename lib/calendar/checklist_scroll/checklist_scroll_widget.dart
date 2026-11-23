import 'package:flutter/material.dart';

import '/calendar/checklists/checklist_library_widget.dart';

export 'checklist_scroll_model.dart';

class ChecklistScrollWidget extends StatelessWidget {
  const ChecklistScrollWidget({super.key});

  @override
  Widget build(BuildContext context) => const ChecklistLibraryWidget();
}
