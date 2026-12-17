import '../complex_script/otf_glyph_info.dart';
import 'lookup_sub_table.dart';
import 'lookup_sub_table5.dart';
import 'lookup_table.dart';

/// Format-6 lookup: chaining contextual substitution rules.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable6`.  Used by
/// advanced Indic / Arabic chaining features.
class LookupSubTable6 extends LookupSubTable {
  LookupSubTable6();

  /// Format selector (1..3).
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
