import 'otf_glyph_info.dart';

/// Per-script tuning parameters for the Indic shaper.
///
/// Matches the .NET `Syncfusion.Pdf.Graphics.Fonts.IndicScript` struct.
class IndicScript {
  IndicScript({
    this.oldVersion = true,
    this.initialChar = 0,
    this.position = 0,
    this.rephPosition = 0,
    this.rephMode = 0,
    this.blwfMode = 0,
    this.length = 0,
  });

  /// `true` if the OpenType script tag is the legacy v1 form (no `2`
  /// suffix).
  bool oldVersion;

  /// Base codepoint used to seed the position-class recognition.
  int initialChar;

  /// Position-class index used for syllable-boundary placement.
  /// `0` = pre-base, `1` = post-base, `2` = below-base+post-base.
  int position;

  /// Reph glyph expected offset within a syllable.
  int rephPosition;

  /// Reph shaping mode (`0` = standard, `1` = Telugu / Kannada-style,
  /// `2` = Khmer, `3` = Malayalam).
  int rephMode;

  /// Blwf shaping mode (`0` = standard, `1` = Telugu / Kannada).
  int blwfMode;

  /// Length of the canonical syllable to test during reph/prebase
  /// substitution probing (usually `2`).
  int length;
}

/// Compares two [OtfGlyphInfo] instances by Indic syllable position.
///
/// Used as the merge criterion in the Indic ordering routine
/// `IndicGlyphInfoList.DoOrder`.  Mirrors the .NET `GlyphComparer`
/// implementation: only callable on [OtfGlyphInfo] instances that
/// carry an `_indicPosition` field.
class GlyphComparer {
  const GlyphComparer();

  /// Returns -1 / 0 / +1 according to the stored position field.
  ///
  /// Recognises the local `_indicPosition` int field, falling back to
  /// `0` when the operation runs against an [OtfGlyphInfo] that has
  /// no Indic metadata.  Matches the .NET behavior of throwing an
  /// `InvalidOperationException` for plain glyphs, but in this port
  /// we degrade gracefully so that callers do not crash during the
  /// ordering phase.
  int compare(OtfGlyphInfo otg1, OtfGlyphInfo otg2) {
    final int p1 = _positionOf(otg1);
    final int p2 = _positionOf(otg2);
    if (p1 == p2) {
      return 0;
    }
    return p1 < p2 ? -1 : 1;
  }

  int _positionOf(OtfGlyphInfo g) {
    try {
      // IndicGlyphInfo stores its position in `_indicPosition`; for
      // plain OtfGlyphInfo instances this access falls back to 0.
      // The dynamic getter throws if the field is missing; we use
      // tryGet-style fallback via noSuchMethod interception.
      return (g as dynamic)._indicPosition as int? ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
