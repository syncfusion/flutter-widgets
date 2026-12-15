/// A.OpenType feature tag bound to a syllable-mask flag.
///
/// Used by [ScriptLayouter] to walk per-glyph masks when applying
/// GSUB and GPOS lookups during Indic shaping.  Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.ScriptFeature` class.
class ScriptFeature {
  ScriptFeature(this.name, this.isComplete, this.mask);

  /// The 4-character feature tag (e.g. `"nukt"`, `"akhn"`).
  String name;

  /// When `true`, the [ScriptLayouter] walks the entire syllable
  /// regardless of mask filters.  When `false`, only glyphs with the
  /// matching mask bit are exposed to the lookup.
  bool isComplete;

  /// Single-bit mask value (`1 << n`) used by the per-glyph filter.
  int mask;
}
