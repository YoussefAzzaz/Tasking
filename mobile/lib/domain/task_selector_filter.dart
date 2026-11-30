/// Pure domain search & filtering helpers for task project and tag selectors.
abstract final class TaskSelectorFilter {
  /// Legacy hardcoded project IDs excluded from custom project pickers.
  static const Set<String> legacyDefaultProjectIds = {
    'work',
    'personal',
    'growth',
  };

  /// Filters [items] representing projects by [query], excluding legacy IDs
  /// and prioritizing prefix matches over substring matches.
  ///
  /// When [isFiltering] is false and [query] matches [selectedProject], all
  /// non-legacy projects remain visible so reopening a prefilled field lets
  /// the user pick another project without clearing the input first.
  static List<T> filterProjects<T>({
    required Iterable<T> items,
    required String Function(T) idOf,
    required String Function(T) nameOf,
    required String query,
    required bool isFiltering,
    String? selectedProject,
  }) {
    final available = items.where((item) {
      return !legacyDefaultProjectIds.contains(idOf(item).toLowerCase());
    }).toList();

    final cleanQuery = query.trim().toLowerCase();
    final cleanSelected = selectedProject?.trim().toLowerCase();
    final showingUneditedSelection =
        !isFiltering && cleanSelected != null && cleanQuery == cleanSelected;

    if (cleanQuery.isEmpty || showingUneditedSelection) {
      return available;
    }

    final matches = available
        .where((item) => nameOf(item).toLowerCase().contains(cleanQuery))
        .toList();

    matches.sort((a, b) {
      final aName = nameOf(a).toLowerCase();
      final bName = nameOf(b).toLowerCase();
      final aStarts = aName.startsWith(cleanQuery);
      final bStarts = bName.startsWith(cleanQuery);
      if (aStarts != bStarts) return aStarts ? -1 : 1;
      return aName.compareTo(bName);
    });
    return matches;
  }

  /// Whether the default "Inbox (No Project)" option should be shown for [query].
  static bool shouldShowInboxOption({
    required String query,
    required bool isFiltering,
    String? selectedProject,
  }) {
    final cleanQuery = query.trim().toLowerCase();
    final cleanSelected = selectedProject?.trim().toLowerCase();
    final showingUneditedSelection =
        !isFiltering && cleanSelected != null && cleanQuery == cleanSelected;

    if (cleanQuery.isEmpty || showingUneditedSelection) {
      return true;
    }
    return 'inbox (no project)'.contains(cleanQuery) ||
        'صندوق الوارد (بدون مشروع)'.contains(cleanQuery);
  }

  /// Filters [tags] case-insensitively for [query] (ignoring `@`), prefix-first.
  static List<String> filterTags({
    required Iterable<String> tags,
    required String query,
  }) {
    final cleanQuery = query.trim().toLowerCase().replaceAll('@', '');
    if (cleanQuery.isEmpty) {
      return tags.toList();
    }

    final matches = tags
        .where((tag) => tag.toLowerCase().contains(cleanQuery))
        .toList();

    matches.sort((a, b) {
      final aLower = a.toLowerCase();
      final bLower = b.toLowerCase();
      final aStarts = aLower.startsWith(cleanQuery);
      final bStarts = bLower.startsWith(cleanQuery);
      if (aStarts != bStarts) return aStarts ? -1 : 1;
      return aLower.compareTo(bLower);
    });
    return matches;
  }
}
