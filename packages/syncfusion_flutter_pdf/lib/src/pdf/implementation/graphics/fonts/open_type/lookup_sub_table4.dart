import '../complex_script/otf_glyph_info.dart';
import 'lookup_sub_table.dart';

/// Format-4 lookup: ligature substitution
/// (`N input glyphs → 1 glyph`).
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable4`.  Used by
/// `rlig`, `liga`, and Indic conjunct ligatures.
class LookupSubTable4 extends LookupSubTable {
  LookupSubTable4();

  /// Maps the *first* glyph id of the sequence to all ligature records
  /// that start with it.
  Map<int, List<LigatureRecord>> ligatures = <int, List<LigatureRecord>>{};

  /// Tries to substitute a sequence of glyphs starting at
  /// [list.index] with a ligature.  When a record matches, the input
  /// glyphs are merged via
  /// `OtfGlyphInfoList.combineAlternateGlyphsLigature`.
  ///
  /// Returns `true` if a ligature substitution happened.
  @override
  bool replaceGlyph(Object list) {
    if (list is! OtfGlyphInfoList) {
      return false;
    }
    return _replaceGlyphInList(list);
  }

  bool _replaceGlyphInList(OtfGlyphInfoList list) {
    if (ligatures.isEmpty ||
        list.index < list.start ||
        list.index >= list.end) {
      return false;
    }
    final OtfGlyphInfo first = list.glyphs[list.index];
    final List<LigatureRecord>? candidates = ligatures[first.index];
    if (candidates == null || candidates.isEmpty) {
      return false;
    }
    for (final LigatureRecord record in candidates) {
      if (record.components.length + 1 > list.end - list.index) {
        continue;
      }
      bool ok = true;
      for (int i = 0; i < record.components.length; i++) {
        final OtfGlyphInfo next = list.glyphs[list.index + 1 + i];
        if (next.index != record.components[i]) {
          ok = false;
          break;
        }
      }
      if (!ok) {
        continue;
      }
      // Build the ligature glyph by reusing the source glyph's width
      // and character code but switching the glyph id to the
      // ligature's glyph id.
      final OtfGlyphInfo ligature = OtfGlyphInfo(
        first.charCode,
        record.ligatureGlyph,
        first.width,
      );
      ligature.characters = first.characters;
      list.combineAlternateGlyphsLigature(
        list.index,
        list.index + record.components.length,
        ligature,
      );
      return true;
    }
    return false;
  }
}

/// One entry in a Format-4 ligature table.
class LigatureRecord {
  LigatureRecord();

  /// Component glyph ids that follow the first one (in order).
  List<int> components = <int>[];

  /// Glyph id of the resulting ligature.
  int ligatureGlyph = 0;
}
