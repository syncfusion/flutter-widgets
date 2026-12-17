import 'base_table.dart';

/// Cursor used while a [BaseTable] walks a glyph list, honouring the
/// lookup's "ignore marks / ignore base glyphs / ignore ligatures"
/// flags.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OpenType.GlyphInfoIndex`.
class GlyphInfoIndexShim {
  GlyphInfoIndexShim();

  OtfGlyphInfoListShim? glyphInfoList;
  int index = 0;

  OtfGlyphInfoStub? get glyphInfo {
    final OtfGlyphInfoListShim? list = glyphInfoList;
    if (list == null || index < 0 || index >= list.glyphs.length) {
      return null;
    }
    return list.glyphs[index];
  }

  /// Advances [index] by one position (no flag filtering yet — the full
  /// implementation reads GDEF glyph-class flags).
  void moveNext() {
    final OtfGlyphInfoListShim? list = glyphInfoList;
    if (list == null) {
      return;
    }
    if (index + 1 < list.glyphs.length) {
      index++;
    }
  }
}
