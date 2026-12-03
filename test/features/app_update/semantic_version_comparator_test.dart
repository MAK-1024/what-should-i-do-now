import 'package:flutter_test/flutter_test.dart';
import 'package:wsidappp/features/app_update/domain/utils/semantic_version_comparator.dart';

void main() {
  group('SemanticVersionComparator', () {
    test('returns true when currentVersion is lower than minSupportedVersion', () {
      expect(
        SemanticVersionComparator.isUpdateRequired(
          currentVersion: '1.0.0',
          minSupportedVersion: '1.1.0',
        ),
        isTrue,
      );
      expect(
        SemanticVersionComparator.isUpdateRequired(
          currentVersion: '1.9.9',
          minSupportedVersion: '2.0.0',
        ),
        isTrue,
      );
      expect(
        SemanticVersionComparator.isUpdateRequired(
          currentVersion: '1.2.3',
          minSupportedVersion: '1.2.4',
        ),
        isTrue,
      );
    });

    test('returns false when currentVersion >= minSupportedVersion', () {
      expect(
        SemanticVersionComparator.isUpdateRequired(
          currentVersion: '1.2.0',
          minSupportedVersion: '1.2.0',
        ),
        isFalse,
      );
      expect(
        SemanticVersionComparator.isUpdateRequired(
          currentVersion: '2.0.0',
          minSupportedVersion: '1.9.9',
        ),
        isFalse,
      );
    });

    test('ignores build metadata (+1) and pre-release suffixes', () {
      expect(
        SemanticVersionComparator.normalize('1.0.0+1'),
        equals('1.0.0'),
      );
      expect(
        SemanticVersionComparator.normalize('2.1.0-beta+42'),
        equals('2.1.0'),
      );
      expect(
        SemanticVersionComparator.isUpdateRequired(
          currentVersion: '1.0.0+99',
          minSupportedVersion: '1.0.0+1',
        ),
        isFalse,
      );
      expect(
        SemanticVersionComparator.isUpdateRequired(
          currentVersion: '1.0.0+99',
          minSupportedVersion: '1.1.0+1',
        ),
        isTrue,
      );
    });
  });
}
