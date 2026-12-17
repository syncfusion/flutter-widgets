import 'glyph_info_index.dart';
import 'otf_table.dart';

/// Base class for OpenType lookup-table readers.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OpenType.BaseTable`
/// abstract class.  Subclasses implement [GetSubsetTables] to return the
/// candidate substitution records for a given glyph index.
abstract class BaseTable {
  BaseTable(this._openReader, this._lookupFlag);

  final OtfTable _openReader;
  final int _lookupFlag;

  OtfTable get otFontTable => _openReader;
  int get lookupId => _lookupFlag;

  /// Attempts to find a substitution rule that matches at the cursor.
  ///
  /// Returns `null` when no rule applies.
  SubsetTable? getTable(OtfGlyphInfoListShim glyphList) {
    if (glyphList.index >= glyphList.end) {
      return null;
    }
    // No cmap wired yet — return null so the shaper skips this lookup.
    return null;
  }

  /// Walks the rule, returning the index of the last matched glyph
  /// (or -1 if the rule fails).
  int match(OtfGlyphInfoListShim glyphList, SubsetTable subsetTable) {
    final GlyphInfoIndexShim gidx = GlyphInfoIndexShim();
    gidx.glyphInfoList = glyphList;
    gidx.index = glyphList.index;
    for (int index = 1; index < subsetTable.length; ++index) {
      gidx.moveNext();
      if (gidx.glyphInfo == null ||
          !subsetTable.match(gidx.glyphInfo!.index, index)) {
        return -1;
      }
    }
    return gidx.index;
  }

  /// Returns the candidate substitution records for [index].
  List<SubsetTable> getSubsetTables(int index);
}

/// A single substitution record produced by a lookup table.
abstract class SubsetTable {
  int get length;
  List<LookupSubTableRecord> get lookupRecord;
  bool match(int glyphIndex, int position);
}

/// Placeholder for `LookupSubTableRecord`.
class LookupSubTableRecord {
  LookupSubTableRecord();
}

/// Forward declarations so this file can stand on its own.  The full
/// shaper files in the `open_type` directory extend / replace these.
class OtfGlyphInfoListShim {
  int index = 0;
  int end = 0;
  List<OtfGlyphInfoStub> glyphs = <OtfGlyphInfoStub>[];
}

class OtfGlyphInfoStub {
  OtfGlyphInfoStub(this.index);
  int index;
}
