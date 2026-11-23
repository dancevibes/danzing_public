import 'package:flutter_test/flutter_test.dart';

import 'package:dan_z_i_n_g/calendar/checklists/checklist_section_expansion.dart';

void main() {
  test(
    'sections expand independently and reset without touching checklist data',
    () {
      final expansion = ChecklistSectionExpansion();

      expect(expansion.isExpanded('general'), isTrue);
      expect(expansion.isExpanded('routine'), isTrue);

      expansion.toggle('routine');

      expect(expansion.isExpanded('general'), isTrue);
      expect(expansion.isExpanded('routine'), isFalse);

      expansion.toggle('routine');
      expect(expansion.isExpanded('routine'), isTrue);

      expansion.toggle('general');
      expansion.clear();
      expect(expansion.isExpanded('general'), isTrue);
    },
  );
}
