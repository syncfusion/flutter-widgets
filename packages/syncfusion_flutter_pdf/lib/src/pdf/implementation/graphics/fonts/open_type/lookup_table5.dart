import 'lookup_table.dart';

/// GSUB lookup implementation for Format-5 contextual lookup evaluation.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupTable5`.
class LookupTable5 extends LookupTable {
  LookupTable5();

  @override
  bool replaceGlyphs(Object glyphList) => false;
}
