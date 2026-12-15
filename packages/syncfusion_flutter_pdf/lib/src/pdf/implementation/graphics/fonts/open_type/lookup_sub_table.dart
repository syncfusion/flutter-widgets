/// Base class for OpenType lookup sub-tables.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable` class.
/// One sub-table corresponds to one coverage/coverage+1+record pair in
/// the binary `Lookup` data.
abstract class LookupSubTable {
  LookupSubTable();

  /// Default no-op substitution.  Sub-table formats 1..4 override
  /// this with a real implementation.
  bool replaceGlyph(Object list) => false;
}
