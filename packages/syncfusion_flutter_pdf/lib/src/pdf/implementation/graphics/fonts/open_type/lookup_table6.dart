import 'lookup_table.dart';

/// GSUB lookup implementation for Format-6 chaining contextual lookup
/// evaluation.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupTable6`.
class LookupTable6 extends LookupTable {
  LookupTable6();

  @override
  bool replaceGlyphs(Object glyphList) => false;
}
