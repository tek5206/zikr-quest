// Data-integrity checks for the built-in dhikr catalog
// (lib/models/dhikr.dart). Pure Dart, no Flutter bindings needed — catches
// mistakes like a duplicate id or an empty field in the long hand-written
// list, and pins down dhikrById's documented fallback behavior.

import 'package:flutter_test/flutter_test.dart';
import 'package:zikr_quest/models/dhikr.dart';

void main() {
  group('builtInDhikrs catalog', () {
    test('every dhikr has a unique id', () {
      final ids = builtInDhikrs.map((d) => d.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('every dhikr has non-empty Arabic text, transliteration and meaning', () {
      for (final d in builtInDhikrs) {
        expect(d.arabic, isNotEmpty, reason: '${d.id} is missing Arabic text');
        expect(d.transliteration, isNotEmpty, reason: '${d.id} is missing a transliteration');
        expect(d.meaning, isNotEmpty, reason: '${d.id} is missing a meaning');
      }
    });

    test('every dhikr has a positive default target and only positive presets', () {
      for (final d in builtInDhikrs) {
        expect(d.defaultTarget, greaterThan(0),
            reason: '${d.id} has a non-positive defaultTarget');
        expect(d.targetPresets, isNotEmpty, reason: '${d.id} has no target presets');
        for (final preset in d.targetPresets) {
          expect(preset, greaterThan(0), reason: '${d.id} has a non-positive preset');
        }
      }
    });
  });

  group('dhikrById', () {
    test('finds a known dhikr by its id', () {
      final found = dhikrById('subhanallah');
      expect(found.id, 'subhanallah');
      expect(found.transliteration, 'Subhanallah');
    });

    test('falls back to the first catalog entry for an unknown id', () {
      final found = dhikrById('does_not_exist');
      expect(found, same(builtInDhikrs.first));
    });
  });
}
