import '../complex_script/otf_glyph_info.dart';
import 'lookup_sub_table.dart';
import 'lookup_table.dart';

/// Format-5 lookup: contextual substitution rules.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable5`.  Used by
/// `calt`, `clig` and Indic positional joins.
class LookupSubTable5 extends LookupSubTable {
  LookupSubTable5();

  /// Format selector (1 = simple context, 2 = class-based,
  /// 3 = coverage-based, 4 = reverse chain).
  int format = 0;

  Map<int, List<ContextualRule>> rules = <int, List<ContextualRule>>{};
  List<LookupTable> lookupList = <LookupTable>[];

  @override
  bool replaceGlyph(Object list) {
    if (list is! OtfGlyphInfoList ||
        list.index < list.start ||
        list.index >= list.end) {
      return false;
    }
    final List<ContextualRule>? candidates = rules[list[list.index].index];
    if (candidates == null) {
      return false;
    }
    for (final ContextualRule rule in candidates) {
      if (rule.matches(list, list.index) &&
          rule.apply(list, list.index, lookupList)) {
        return true;
      }
    }
    return false;
  }
}

class ContextualRule {
  ContextualRule({
    required this.input,
    this.backtrack = const <Set<int>>[],
    this.lookahead = const <Set<int>>[],
    this.lookupRecords = const <ContextLookupRecord>[],
  });

  final List<Set<int>> input;
  final List<Set<int>> backtrack;
  final List<Set<int>> lookahead;
  final List<ContextLookupRecord> lookupRecords;

  bool matches(OtfGlyphInfoList glyphs, int start) {
    if (start < glyphs.start || start + input.length > glyphs.end) {
      return false;
    }
    for (int i = 0; i < input.length; i++) {
      if (!input[i].contains(glyphs[start + i].index)) {
        return false;
      }
    }
    for (int i = 0; i < backtrack.length; i++) {
      final int index = start - i - 1;
      if (index < glyphs.start || !backtrack[i].contains(glyphs[index].index)) {
        return false;
      }
    }
    final int lookaheadStart = start + input.length;
    for (int i = 0; i < lookahead.length; i++) {
      final int index = lookaheadStart + i;
      if (index >= glyphs.end || !lookahead[i].contains(glyphs[index].index)) {
        return false;
      }
    }
    return true;
  }

  bool apply(OtfGlyphInfoList glyphs, int start, List<LookupTable> lookups) {
    bool changed = false;
    int indexShift = 0;
    for (final ContextLookupRecord record in lookupRecords) {
      if (record.lookupIndex < 0 || record.lookupIndex >= lookups.length) {
        continue;
      }
      final int target = start + record.sequenceIndex + indexShift;
      if (target < glyphs.start || target >= glyphs.end) {
        continue;
      }
      final int oldLength = glyphs.glyphs.length;
      final bool lookupChanged = lookups[record.lookupIndex].replaceGlyphAt(
        glyphs,
        target,
      );
      final int delta = glyphs.glyphs.length - oldLength;
      indexShift += delta;
      changed = changed || lookupChanged;
    }
    return changed;
  }
}

class ContextLookupRecord {
  const ContextLookupRecord(this.sequenceIndex, this.lookupIndex);

  final int sequenceIndex;
  final int lookupIndex;
}
