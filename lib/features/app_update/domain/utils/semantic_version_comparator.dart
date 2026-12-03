/// Semantic version comparator for `major.minor.patch` version strings.
///
/// Ignores build metadata (e.g. `+1`) and pre-release suffixes (e.g. `-beta`).
abstract final class SemanticVersionComparator {
  /// Returns `true` when [currentVersion] is strictly lower than
  /// [minSupportedVersion].
  static bool isUpdateRequired({
    required String currentVersion,
    required String minSupportedVersion,
  }) {
    final List<int> current = _parse(currentVersion);
    final List<int> minSupported = _parse(minSupportedVersion);

    for (int i = 0; i < 3; i++) {
      if (current[i] < minSupported[i]) return true;
      if (current[i] > minSupported[i]) return false;
    }
    return false;
  }

  /// Strips build metadata (`+...`) and pre-release tags (`-...`), returning a
  /// normalized `major.minor.patch` string.
  static String normalize(String version) {
    final String withoutBuild = version.trim().split('+').first;
    return withoutBuild.split('-').first.trim();
  }

  static List<int> _parse(String version) {
    final String core = normalize(version);
    if (core.isEmpty) return const <int>[0, 0, 0];

    final List<String> parts = core.split('.');
    int partAt(int index) {
      if (index >= parts.length) return 0;
      return int.tryParse(parts[index].trim()) ?? 0;
    }

    return <int>[partAt(0), partAt(1), partAt(2)];
  }
}
