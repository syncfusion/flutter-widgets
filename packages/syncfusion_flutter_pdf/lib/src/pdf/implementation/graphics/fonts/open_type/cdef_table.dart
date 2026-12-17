/// Parses the OpenType `CDEF` table (part of `GDEF`).
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.CDEFTable`.
class CDEFTable {
  CDEFTable();

  /// Glyph → class index (1 base, 2 ligature, 3 mark, 4 component).
  Map<int, int> glyphClass = <int, int>{};
}
