import '../complex_script/otf_glyph_info.dart';
import 'lookup_sub_table.dart';

/// Format-2 lookup: multiple substitution (`1 glyph → N glyphs`).
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable2`.
class LookupSubTable2 extends LookupSubTable {
  LookupSubTable2();

  /// Source glyph id → list of replacement glyph ids.
  Map<int, List<int>> substitutions = <int, List<int>>{};

  /// Tries to substitute the glyph at [list.index] with the sequence
  /// of replacement glyph ids.  Returns `true` if a substitution
  /// happened.
  @override
  bool replaceGlyph(Object list) {
    if (list is! OtfGlyphInfoList) {
      return false;
    }
    return _replaceGlyphInList(list);
  }

  bool _replaceGlyphInList(OtfGlyphInfoList list) {
    if (substitutions.isEmpty ||
        list.index < list.start ||
        list.index >= list.end) {
      return false;
    }
    final OtfGlyphInfo current = list.glyphs[list.index];
    final List<int>? replacement = substitutions[current.index];
    if (replacement == null || replacement.isEmpty) {
      return false;
    }
    final List<OtfGlyphInfo> alternates = <OtfGlyphInfo>[];
    for (int i = 0; i < replacement.length; i++) {
      final OtfGlyphInfo g = OtfGlyphInfo(
        current.charCode,
        replacement[i],
        current.width,
      );
      g.characters = current.characters;
      alternates.add(g);
    }
    list.combineAlternateGlyphsMany(list.index, alternates);
    return true;
  }
}
