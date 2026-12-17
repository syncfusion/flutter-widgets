import '../complex_script/otf_glyph_info.dart';
import 'lookup_sub_table.dart';

/// Format-1 lookup: single substitution (`1 glyph → 1 glyph`).
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable1`.  Used by
/// `locl`, `ccmp`, `liga` etc.
class LookupSubTable1 extends LookupSubTable {
  LookupSubTable1();

  /// Source glyph id → replacement glyph id.
  Map<int, int> substitutions = <int, int>{};

  /// Returns the replacement glyph for [glyphIndex] or `null` if no
  /// substitution is defined.
  int? substituteFor(int glyphIndex) {
    final int? result = substitutions[glyphIndex];
    return result;
  }

  /// Tries to substitute the glyph at [list.index] in [list] using
  /// the recorded `substitutions` map.  When a match is found, the
  /// glyph is replaced in-place via
  /// `OtfGlyphInfoList.combineAlternateGlyphsSingle`.
  ///
  /// Returns `true` if a substitution happened.
  @override
  bool replaceGlyph(Object list) {
    if (list is! OtfGlyphInfoList) {
      return false;
    }
    return _replaceGlyphInList(list);
  }

  bool _replaceGlyphInList(OtfGlyphInfoList list) {
    if (substitutions.isEmpty) {
      return false;
    }
    if (list.index < list.start || list.index >= list.end) {
      return false;
    }
    final OtfGlyphInfo current = list.glyphs[list.index];
    final int? replacement = substituteFor(current.index);
    if (replacement == null) {
      return false;
    }
    // Build a fresh OtfGlyphInfo that inherits the width of the
    // source glyph but uses the substitution glyph id.
    final OtfGlyphInfo alternate = OtfGlyphInfo(
      current.charCode,
      replacement,
      current.width,
    );
    alternate.characters = current.characters;
    list.combineAlternateGlyphsSingle(list.index, alternate);
    return true;
  }
}
