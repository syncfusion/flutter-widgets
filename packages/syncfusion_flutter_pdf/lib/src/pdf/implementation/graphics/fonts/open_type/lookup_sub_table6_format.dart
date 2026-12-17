/// Enumerates the three Format-6 chaining substitution rule subtypes.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LookupSubTable6Format`.
class LookupSubTable6Format {
  LookupSubTable6Format._();

  /// Simple chaining context.
  static const int simpleChainingContext = 1;

  /// Class-based chaining context.
  static const int classBasedChainingContext = 2;

  /// Coverage-based chaining context.
  static const int coverageBasedChainingContext = 3;
}
