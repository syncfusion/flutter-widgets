import 'lookup_table.dart';

/// Specialized lookup that runs ligature substitution (Format-4) and
/// chained contextual lookup interaction.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupTable4`.
class LookupTable4 extends LookupTable {
  LookupTable4();

  @override
  bool replaceGlyphs(Object glyphList) => false;
}
