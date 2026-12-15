/// Parses the OpenType `GDEF` (Glyph Definition) table.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OpenType.GDEFTable`.
/// Exposes the glyph class definition (`CDEF`) — which glyphs are bases,
/// marks, ligatures or components — used by the Arabic / mark-positioning
/// shapers.
class GDEFTable {
  GDEFTable();

  /// Glyph class map keyed by glyph id.  Possible values match the .NET
  /// implementation:
  ///   * 1 = Base
  ///   * 2 = Ligature
  ///   * 3 = Mark
  ///   * 4 = Component
  Map<int, int> glyphClasses = <int, int>{};

  /// Returns `true` if [glyphIndex] has been classified as a mark.
  bool isMark(int glyphIndex) => glyphClasses[glyphIndex] == 3;
}
