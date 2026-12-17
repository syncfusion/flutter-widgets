/// Enumerates the four Format-5 contextual substitution rule subtypes.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable5Format`.
class LookupSubTable5Format {
  LookupSubTable5Format._();

  /// Simple context (no classes, glyph-by-glyph).
  static const int simpleContext = 1;

  /// Class-based context.
  static const int classBasedContext = 2;

  /// Coverage-based context.
  static const int coverageBasedContext = 3;

  /// Reverse-chain context.
  static const int reverseChainContext = 4;
}
