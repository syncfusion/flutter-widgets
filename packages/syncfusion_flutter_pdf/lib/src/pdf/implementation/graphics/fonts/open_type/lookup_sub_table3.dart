import '../complex_script/otf_glyph_info.dart';
import 'lookup_sub_table.dart';

/// Format-3 lookup: alternate substitution
/// (`1 glyph → 1 of N alternatives`).
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable3`.  Used by
/// `salt`, `aalt`, `nalt`.
class LookupSubTable3 extends LookupSubTable {
  LookupSubTable3();

  /// Source glyph id → list of alternate glyph ids.
  Map<int, List<int>> alternatives = <int, List<int>>{};

  /// Source glyph id → the index of the alternative to use.  When the
  /// index is missing the first alternative is used.
  Map<int, int> alternativeIndex = <int, int>{};

  /// Tries to substitute the glyph at [list.index] with the
  /// user-selected alternative.  Returns `true` if a substitution
  /// happened.
  @override
  bool replaceGlyph(Object list) {
    if (list is! OtfGlyphInfoList) {
      return false;
    }
    return _replaceGlyphInList(list);
  }

  bool _replaceGlyphInList(OtfGlyphInfoList list) {
    if (alternatives.isEmpty ||
        list.index < list.start ||
        list.index >= list.end) {
      return false;
    }
    final OtfGlyphInfo current = list.glyphs[list.index];
    final List<int>? alts = alternatives[current.index];
    if (alts == null || alts.isEmpty) {
      return false;
    }
    final int idx = (alternativeIndex[current.index] ?? 0).clamp(
      0,
      alts.length - 1,
    );
    final OtfGlyphInfo alternate = OtfGlyphInfo(
      current.charCode,
      alts[idx],
      current.width,
    );
    alternate.characters = current.characters;
    list.combineAlternateGlyphsSingle(list.index, alternate);
    return true;
  }
}
