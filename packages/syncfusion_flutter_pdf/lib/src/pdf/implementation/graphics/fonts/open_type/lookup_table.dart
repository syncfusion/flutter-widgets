import '../complex_script/otf_glyph_info.dart';
import 'lookup_sub_table.dart';

/// Abstract base for an OpenType lookup table.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupTable`.  Subclasses
/// correspond to lookup format 1 (single), 2 (multiple), 3 (alternate),
/// 4 (ligature), 5 (contextual), 6 (chaining contextual).
abstract class LookupTable {
  LookupTable();

  /// All sub-tables that belong to this lookup, in order.
  List<LookupSubTable> subTables = <LookupSubTable>[];

  int lookupType = 0;

  /// Lookup flags.  Bit 0 = ignore base glyphs, bit 1 = ignore
  /// ligatures, bit 2 = ignore marks, bit 3 = use mark filtering set,
  /// etc.  See OpenType §5.6.4.
  int lookupFlag = 0;

  /// Runs the lookup's substitution against the glyph list, returning
  /// `true` if anything was changed.
  ///
  /// The default implementation walks every sub-table and lets each
  /// one substitute the glyph at [OtfGlyphInfoList.index].  Subclasses
  /// can override this for type-specific behaviour (e.g. contextual
  /// sub-tables need to walk the cursor forward themselves).
  bool replaceGlyphs(Object glyphList) {
    if (glyphList is! OtfGlyphInfoList) {
      return false;
    }
    final OtfGlyphInfoList list = glyphList;
    if (list.glyphs.isEmpty) {
      return false;
    }
    bool changed = false;
    // Walk through every position of the list and let each sub-table
    // try to substitute.  `OtfGlyphInfoList.index` is the cursor the
    // sub-tables consult.
    for (list.index = list.start; list.index < list.end; list.index++) {
      for (final LookupSubTable subTable in subTables) {
        if (subTable.replaceGlyph(list)) {
          changed = true;
        }
      }
    }
    return changed;
  }

  bool replaceGlyph(Object glyphList) {
    if (glyphList is! OtfGlyphInfoList) {
      return false;
    }
    for (final LookupSubTable subTable in subTables) {
      if (subTable.replaceGlyph(glyphList)) {
        return true;
      }
    }
    return false;
  }

  bool replaceGlyphAt(OtfGlyphInfoList glyphList, int index) {
    if (index < glyphList.start || index >= glyphList.end) {
      return false;
    }
    glyphList.index = index;
    return replaceGlyph(glyphList);
  }
}
