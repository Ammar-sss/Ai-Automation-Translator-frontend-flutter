import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_sort_control.dart';

void main() {
  const termA = TermEntity(
    id: 1,
    termWord: 'Apple',
    definitions: {},
    examples: {},
    exampleDefinitions: {},
  );
  const termB = TermEntity(
    id: 2,
    termWord: 'Banana',
    definitions: {},
    examples: {},
    exampleDefinitions: {},
  );
  const termC = TermEntity(
    id: 3,
    termWord: 'Cherry',
    definitions: {},
    examples: {},
    exampleDefinitions: {},
  );

  final terms = [termB, termC, termA];

  group('TermSortOption', () {
    test('original returns terms in original order', () {
      final sorted = TermSortOption.original.sort(terms);
      expect(sorted, equals([termB, termC, termA]));
    });

    test('alphabetical sorts terms A to Z', () {
      final sorted = TermSortOption.alphabetical.sort(terms);
      expect(
        sorted.map((t) => t.termWord),
        equals(['Apple', 'Banana', 'Cherry']),
      );
    });

    test('reverseAlphabetical sorts terms Z to A', () {
      final sorted = TermSortOption.reverseAlphabetical.sort(terms);
      expect(
        sorted.map((t) => t.termWord),
        equals(['Cherry', 'Banana', 'Apple']),
      );
    });

    test('newest sorts terms by ID descending', () {
      final sorted = TermSortOption.newest.sort(terms);
      expect(sorted.map((t) => t.id), equals([3, 2, 1]));
    });

    test('oldest sorts terms by ID ascending', () {
      final sorted = TermSortOption.oldest.sort(terms);
      expect(sorted.map((t) => t.id), equals([1, 2, 3]));
    });
  });
}
