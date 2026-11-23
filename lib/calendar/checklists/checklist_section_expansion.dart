class ChecklistSectionExpansion {
  final Set<String> _collapsedSectionIds = {};

  bool isExpanded(String sectionId) =>
      !_collapsedSectionIds.contains(sectionId);

  void toggle(String sectionId) {
    if (!_collapsedSectionIds.add(sectionId)) {
      _collapsedSectionIds.remove(sectionId);
    }
  }

  void clear() => _collapsedSectionIds.clear();
}
