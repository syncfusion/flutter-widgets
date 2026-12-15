import 'language_util/language_util.dart';
import 'script_tags.dart';

/// Internal helper used to call [LanguageUtil] without holding a static
/// instance reference on the public class.
LanguageUtil _languageScriptTagsUtil = LanguageUtil();

/// Per-glyph bookkeeping used by the OpenType shaping pipeline.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OtfGlyphInfo` class.
/// Each instance describes a single glyph after (or before) substitution
/// and positioning.
class OtfGlyphInfo {
  /// Creates a new glyph info for an existing font glyph.
  ///
  /// * [charCode] is the Unicode code point (`-1` for synthesized
  ///   glyphs produced by a GSUB lookup).
  /// * [index] is the glyph index into the font's `cmap`.
  /// * [width] is the advance width.
  OtfGlyphInfo(this.charCode, this.index, this.width) {
    if (charCode > -1) {
      characters = String.fromCharCode(charCode).split('');
      unicodeText = String.fromCharCode(charCode);
    }
  }

  /// Copy constructor.
  OtfGlyphInfo.fromGlyph(OtfGlyphInfo glyph)
    : charCode = glyph.charCode,
      index = glyph.index,
      characters = List<String>.from(glyph.characters ?? <String>[]),
      unicodeText = glyph.unicodeText,
      width = glyph.width,
      leadingX = glyph.leadingX,
      leadingY = glyph.leadingY,
      xAdvance = glyph.xAdvance,
      yAdvance = glyph.yAdvance,
      _placement = glyph._placement,
      unsupportedGlyph = glyph.unsupportedGlyph;

  /// Copy constructor that additionally copies placement / advance info.
  OtfGlyphInfo.withPlacement(
    OtfGlyphInfo glyph, {
    this.leadingX = 0,
    this.leadingY = 0,
    this.xAdvance = 0,
    this.yAdvance = 0,
    this._placement = 0,
  }) : charCode = glyph.charCode,
       index = glyph.index,
       characters = List<String>.from(glyph.characters ?? <String>[]),
       unicodeText = glyph.unicodeText,
       width = glyph.width,
       unsupportedGlyph = glyph.unsupportedGlyph;

  /// Copy constructor that additionally overrides the leading X/Y
  /// offsets.  Mirrors the .NET
  /// `OtfGlyphInfo(OtfGlyphInfo glyph, int x, int y)` constructor.
  OtfGlyphInfo.withLeading(
    OtfGlyphInfo glyph, {
    this.leadingX = 0,
    this.leadingY = 0,
  }) : charCode = glyph.charCode,
       index = glyph.index,
       characters = List<String>.from(glyph.characters ?? <String>[]),
       unicodeText = glyph.unicodeText,
       width = glyph.width,
       xAdvance = glyph.xAdvance,
       yAdvance = glyph.yAdvance,
       _placement = glyph._placement,
       unsupportedGlyph = glyph.unsupportedGlyph;

  /// Glyph index into the font's `cmap`.
  int index;

  /// Unicode code point (`-1` for synthesized glyphs).
  int charCode;

  /// Normalized source characters that produced this glyph.
  List<String>? characters;

  /// Unicode text emitted by this glyph in the PDF ToUnicode map.
  String? unicodeText;

  /// Advance width in font units.
  double width;

  /// GPOS X placement offset.
  int leadingX = 0;

  /// GPOS Y placement offset.
  int leadingY = 0;

  /// GPOS X advance delta.
  int xAdvance = 0;

  /// GPOS Y advance delta.
  int yAdvance = 0;

  int _placement = 0;

  /// `true` if no glyph could be resolved for this code point.
  bool unsupportedGlyph = false;

  /// Indic syllable-position classification bitmask; default 0 for non-Indic
  /// glyphs.  The lower 21 bits are written to by the Indic shaper
  /// (`IndicScriptLayouter.GetIndicMask`).  Mirrors the .NET
  /// `OtfGlyphInfo.Mask` field.
  int mask = 0;

  /// Returns `true` if the glyph has any non-zero advance or placement.
  bool hasOffset() => hasAdvance() || hasPlacement();

  /// Returns `true` if a placement offset was set by GPOS.
  bool hasPlacement() => _placement != 0;

  /// Returns `true` if an advance delta was set by GPOS.
  bool hasAdvance() => xAdvance != 0 || yAdvance != 0;
}

/// A mutable list of [OtfGlyphInfo] plus cursor indices that sub-blocks
/// (syllables, words, ligature contexts) can use without copying.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OtfGlyphInfoList`
/// class.
class OtfGlyphInfoList {
  /// Wraps the given glyph list with explicit `start`/`end` cursors.
  OtfGlyphInfoList(this.glyphs, this.start, this.end);

  /// Wraps an array of glyphs with explicit `start`/`end` cursors.
  OtfGlyphInfoList.fromArray(List<OtfGlyphInfo> source, this.start, this.end)
    : glyphs = List<OtfGlyphInfo>.from(source);

  /// Wraps the given glyph list (start = 0, end = length).
  OtfGlyphInfoList.fromFullList(this.glyphs) : start = 0, end = 0 {
    end = glyphs.length;
  }

  /// Empty list.
  OtfGlyphInfoList.empty() : glyphs = <OtfGlyphInfo>[], start = 0, end = 0;

  /// Returns a *copy* of the [source] sub-range as a new list.
  OtfGlyphInfoList.subRange(OtfGlyphInfoList source, this.start, int endPos)
    : glyphs = List<OtfGlyphInfo>.from(
        source.glyphs.sublist(source.start + start, source.start + endPos),
      ),
      end = 0 {
    end = endPos - start;
    if (source.text.isNotEmpty) {
      text = List<String>.from(
        source.text.sublist(source.start + start, source.start + endPos),
      );
    }
    index = source.index - start;
  }

  /// Underlying glyph storage.
  List<OtfGlyphInfo> glyphs;

  /// Index of the first glyph this list covers.
  int start;

  /// Index of the first glyph *after* the last glyph this list covers.
  int end;

  /// Cursor index used while walking the list.
  int index = 0;

  /// Original source text segments aligned 1:1 with [glyphs].
  List<String> text = <String>[];

  /// Set to `true` while a Thai-specific shaping pass is running.
  bool isThaiShaping = false;

  /// Returns `true` if any glyph has a non-zero Y placement.
  bool hasYPlacement() {
    for (final OtfGlyphInfo g in glyphs) {
      if (g.leadingY != 0) {
        return true;
      }
    }
    return false;
  }

  /// Replaces the underlying glyph list and resets the cursors.
  void setGlyphs(List<OtfGlyphInfo> list) {
    glyphs = list;
    start = 0;
    end = list.length;
    text = <String>[];
  }

  /// Mirrors .NET `OtfGlyphInfoList[int]` — direct access to the
  /// underlying [glyphs] vector.
  OtfGlyphInfo operator [](int index) => glyphs[index];

  /// Mirrors .NET `OtfGlyphInfoList[int] = OtfGlyphInfo`.
  void operator []=(int index, OtfGlyphInfo value) {
    glyphs[index] = value;
  }

  /// Inserts [value] at [index].
  void insertGlyphs(int insertAt, List<OtfGlyphInfo> value) {
    glyphs.insertAll(insertAt, value);
    end += value.length;
  }

  /// Removes the glyph at [removeAt].  When [text] is non-empty, the
  /// parallel entry is removed too (matches .NET
  /// `OtfGlyphInfoList.RemoveGlyph`).
  void removeGlyph(int removeAt) {
    glyphs.removeAt(removeAt);
    if (text.isNotEmpty && removeAt < text.length) {
      text.removeAt(removeAt);
    }
    end--;
  }

  /// Replaces the glyph at [setIndex] with [glyph].
  OtfGlyphInfo set(int setIndex, OtfGlyphInfo glyph) {
    final OtfGlyphInfo old = glyphs[setIndex];
    glyphs[setIndex] = glyph;
    return old;
  }

  /// Returns the cursor advance width.
  bool hasXAdvance() {
    for (final OtfGlyphInfo g in glyphs) {
      if (g.xAdvance != 0) {
        return true;
      }
    }
    return false;
  }

  /// Returns a *copy* of the requested sub-range.
  OtfGlyphInfoList subSet(int startIndex, int endIndex) {
    return OtfGlyphInfoList.subRange(this, startIndex, endIndex);
  }

  /// Splices the glyphs from [replacement] back into this list at the
  /// current [index] cursor.
  void replaceContent(OtfGlyphInfoList replacement) {
    final int removeCount = end - index;
    if (removeCount > 0) {
      glyphs.removeRange(index, index + removeCount);
    }
    glyphs.insertAll(index, replacement.glyphs);
    end = index + replacement.glyphs.length;
  }

  /// Replaces this list's glyphs and (optionally) text with the
  /// contents of [replacement].  Mirrors the .NET
  /// `OtfGlyphInfoList.ReplaceContent` which copies both glyphs and
  /// text and resets `Start`/`End` to the replacement's range.
  void replaceAllContent(OtfGlyphInfoList replacement) {
    glyphs.clear();
    glyphs.addAll(replacement.glyphs);
    if (text.isNotEmpty) {
      text.clear();
    }
    if (replacement.text.isNotEmpty) {
      text.addAll(replacement.text);
    }
    start = replacement.start;
    end = replacement.end;
  }

  /// Writes [segment] into the parallel [text] array spanning
  /// `[startIndex, endIndex)`.
  void setText(int startIndex, int endIndex, String segment) {
    // Match the .NET behavior: grow the text list to glyphs.length
    // with null placeholders if it is currently empty.
    if (text.isEmpty) {
      while (text.length < glyphs.length) {
        text.add('');
      }
    }
    for (int i = startIndex; i < endIndex && i < text.length; i++) {
      text[i] = segment;
    }
  }

  /// Detects whether any glyph in the list belongs to the Telugu script
  /// (used to enable script-specific shaping decisions).  Mirrors the
  /// .NET implementation: only Telugu and Latin glyphs count as
  /// "Telugu" — any other script forces the result to `false`.
  bool hasTeluguScript() {
    bool result = true;
    if (glyphs.isNotEmpty) {
      for (final OtfGlyphInfo g in glyphs) {
        if (g.characters == null || g.characters!.isEmpty) {
          continue;
        }
        final int script = _languageScriptTagsUtil.getLanguage(
          g.characters!.first,
        );
        if (script == ScriptTags.common ||
            script == ScriptTags.unknown ||
            script == ScriptTags.inherited) {
          continue;
        }
        if (script != ScriptTags.telugu && script != ScriptTags.latin) {
          result = false;
          break;
        }
      }
    }
    return result;
  }

  /// Detects whether any glyph in the list belongs to the Arabic script.
  bool hasArabicScript() {
    for (final OtfGlyphInfo g in glyphs) {
      if (g.charCode > 0 &&
          _languageScriptTagsUtil.getGlyphTag(g.charCode) ==
              ScriptTags.arabic) {
        return true;
      }
    }
    return false;
  }

  /// Returns `true` if any glyph has a non-zero placement OR
  /// leading/advance offset.  Mirrors .NET
  /// `OtfGlyphInfoList.HasOffSet`.
  bool hasOffSet() {
    return hasAdvance() || hasPlacement();
  }

  /// Returns `true` if any glyph has a non-zero leadingX or leadingY.
  bool hasAdvance() {
    if (glyphs.isEmpty) {
      return false;
    }
    for (final OtfGlyphInfo g in glyphs) {
      if (g.leadingY != 0 || g.leadingX != 0) {
        return true;
      }
    }
    return false;
  }

  /// Returns `true` if any glyph has a non-zero placement value.
  bool hasPlacement() {
    if (glyphs.isEmpty) {
      return false;
    }
    for (final OtfGlyphInfo g in glyphs) {
      if (g._placement != 0) {
        return true;
      }
    }
    return false;
  }

  // ----- Thai shaping helpers (mirrors .NET OtfGlyphInfoList) -----------

  /// Moves a contiguous block of glyphs.
  void moveGlyph(int targetEnd, int sourceStart, int count) {
    final List<OtfGlyphInfo> list = <OtfGlyphInfo>[];
    for (int i = 0; i < count; i++) {
      list.add(glyphs[sourceStart + i]);
    }
    for (int j = 0; j < count; j++) {
      glyphs[targetEnd + j] = list[j];
    }
  }

  /// Returns `true` if [charCode] is a Thai tone mark (used by Thai
  /// composition / decomposition during sara-am shaping).
  static bool thaiToneMark(int charCode) {
    // Strip the high bit to ignore combining-class differences.
    return thaiGlyphRanges(charCode & -129, 3636, 3639, 3655, 3662, 3633, 3633);
  }

  /// Returns `true` if [charCode] is inside any of the three supplied
  /// closed ranges.
  static bool thaiGlyphRanges(
    int charCode,
    int lowest1,
    int heighest1,
    int lowest2,
    int heighest2,
    int lowest3,
    int heighest3,
  ) {
    return thaiGlyphRange(charCode, lowest1, heighest1) ||
        thaiGlyphRange(charCode, lowest2, heighest2) ||
        thaiGlyphRange(charCode, lowest3, heighest3);
  }

  /// Returns `true` if [charCode] is in `[low, high]`.
  static bool thaiGlyphRange(int charCode, int low, int high) {
    return charCode >= low && charCode <= high;
  }

  // ----- CombineAlternateGlyphs -----------------------------------------
  //
  // The three overloads below are called from the GSUB lookup
  // substitution code (`LookupSubTable1`, `LookupSubTable4`,
  // `LookupSubTable2`) to splice new glyphs into the list.  Each one
  // mirrors the .NET `OtfGlyphInfoList.CombineAlternateGlyphs(...)`
  // overload of the same name and arity.

  /// 1 → 1 substitution.  Replaces the glyph at [index] with
  /// [alternateGlyph] (an existing `OtfGlyphInfo`).
  ///
  /// Returns the original glyph so call-sites can recover its width or
  /// text data.
  OtfGlyphInfo combineAlternateGlyphsSingle(
    int index,
    OtfGlyphInfo alternateGlyph,
  ) {
    final OtfGlyphInfo old = glyphs[index];
    alternateGlyph.unicodeText = old.unicodeText;
    glyphs[index] = alternateGlyph;
    return old;
  }

  /// 1 → N substitution.  Replaces the glyph at [index] with the
  /// sequence of [alternateGlyphs].  The list grows by
  /// `alternateGlyphs.length - 1` elements.
  void combineAlternateGlyphsMany(
    int index,
    List<OtfGlyphInfo> alternateGlyphs, {
    List<String>? sourceTextSegments,
  }) {
    if (alternateGlyphs.isEmpty) {
      return;
    }
    if (sourceTextSegments != null &&
        sourceTextSegments.length != alternateGlyphs.length) {
      throw ArgumentError.value(
        sourceTextSegments.length,
        'sourceTextSegments.length',
        'Must match alternateGlyphs.length.',
      );
    }
    final OtfGlyphInfo old = glyphs[index];
    glyphs.removeAt(index);
    glyphs.insertAll(index, alternateGlyphs);
    end += alternateGlyphs.length - 1;
    for (int i = 0; i < alternateGlyphs.length; i++) {
      alternateGlyphs[i].unicodeText = i == 0 ? old.unicodeText : '';
    }
    // Preserve text-array alignment: if the parallel [text] array was
    // populated, mirror the removal/insertion on it.
    if (text.isNotEmpty && index < text.length) {
      text.removeAt(index);
      for (int i = 0; i < alternateGlyphs.length; i++) {
        text.insert(
          index + i,
          sourceTextSegments?[i] ?? old.characters?.join() ?? '',
        );
      }
    }
  }

  /// N → 1 ligature substitution.  Replaces [startIndex..endIndex]
  /// (inclusive) with the single [ligatureGlyph].
  ///
  /// The list shrinks by `endIndex - startIndex` elements.
  void combineAlternateGlyphsLigature(
    int startIndex,
    int endIndex,
    OtfGlyphInfo ligatureGlyph,
  ) {
    ligatureGlyph.unicodeText = glyphs
        .sublist(startIndex, endIndex + 1)
        .map((OtfGlyphInfo glyph) => glyph.unicodeText ?? '')
        .join();
    if (startIndex == endIndex) {
      glyphs[startIndex] = ligatureGlyph;
      return;
    }
    for (int i = endIndex; i > startIndex; i--) {
      glyphs.removeAt(i);
    }
    glyphs[startIndex] = ligatureGlyph;
    end -= endIndex - startIndex;
    if (text.isNotEmpty && startIndex < text.length) {
      for (int i = endIndex; i > startIndex; i--) {
        if (i < text.length) {
          text.removeAt(i);
        }
      }
      if (startIndex < text.length) {
        text[startIndex] = ligatureGlyph.characters?.join() ?? '';
      }
    }
  }

  // ----- C# `CombineAlternateGlyphs(OtfTable, ...)` overloads --------------
  //
  // The .NET OpenType lookup subtables call into the
  // `OtfGlyphInfoList` with a small set of overloads that map glyph
  // indices returned by the font's `cmap` back onto the live glyph
  // list.  The Dart stubs in `open_type/` already use the
  // `combineAlternateGlyphsSingle` / `Many` / `Ligature` methods on
  // this list, but the Indic path also needs the legacy 1/N array
  // shape.  We delegate to the existing helpers so behavior is
  // identical.

  /// `OtfGlyphInfoList.CombineAlternateGlyphs(OtfTable, int[])`.
  /// Replaces the glyph at [index] with an N-glyph sequence.  [table]
  /// is currently unused — kept for API parity with C#.
  void combineAlternateGlyphsFromIndexes(
    Object? table,
    List<int> glyphIndexes, {
    List<int>? characterCodes,
  }) {
    if (glyphIndexes.isEmpty) {
      return;
    }
    if (characterCodes != null &&
        characterCodes.length != glyphIndexes.length) {
      throw ArgumentError.value(
        characterCodes.length,
        'characterCodes.length',
        'Must match glyphIndexes.length.',
      );
    }
    if (glyphIndexes.length == 1) {
      final OtfGlyphInfo replace = OtfGlyphInfo(
        characterCodes?.first ?? glyphs[index].charCode,
        glyphIndexes[0],
        glyphs[index].width,
      );
      combineAlternateGlyphsSingle(index, replace);
      return;
    }
    final List<OtfGlyphInfo> alts = <OtfGlyphInfo>[];
    for (int i = 0; i < glyphIndexes.length; i++) {
      final OtfGlyphInfo template = glyphs[index];
      alts.add(
        OtfGlyphInfo(
          characterCodes?[i] ?? (i == 0 ? template.charCode : -1),
          glyphIndexes[i],
          template.width,
        )..unicodeText = i == 0 ? template.unicodeText : '',
      );
    }
    final List<String>? sourceTextSegments = characterCodes == null
        ? null
        : <String>[
            glyphs[index].characters?.join() ?? '',
            ...List<String>.filled(glyphIndexes.length - 1, ''),
          ];
    combineAlternateGlyphsMany(
      index,
      alts,
      sourceTextSegments: sourceTextSegments,
    );
  }

  /// `OtfGlyphInfoList.CombineAlternateGlyphs(OtfTable, int)`.  The
  /// 1:1 alternate branch — delegates to
  /// [combineAlternateGlyphsSingle].
  void combineAlternateGlyphsFromIndex(Object? table, int glyphIndex) {
    final OtfGlyphInfo template = glyphs[index];
    final OtfGlyphInfo replace = OtfGlyphInfo(
      template.charCode,
      glyphIndex,
      template.width,
    );
    combineAlternateGlyphsSingle(index, replace);
  }

  /// `OtfGlyphInfoList.CombineAlternateGlyphs(OtfTable, int, int, int)`.
  /// The most complex overload — produces [length] glyphs, the first
  /// of which is at position [offset] and replacements are gathered
  /// from [glyphIndex] either as a single substitution or as a
  /// sequence.  Mirrors the .NET implementation that consults the
  /// table.
  void combineAlternateGlyphsRange(
    Object? table,
    int offset,
    int length,
    int glyphIndex,
  ) {
    if (length <= 0) {
      return;
    }
    if (length == 1) {
      combineAlternateGlyphsFromIndex(table, glyphIndex);
      return;
    }
    final OtfGlyphInfo template = glyphs[offset];
    final List<OtfGlyphInfo> alts = <OtfGlyphInfo>[];
    for (int i = 0; i < length; i++) {
      alts.add(
        OtfGlyphInfo(
          i == 0 ? template.charCode : -1,
          (i == 0) ? glyphIndex : -1,
          template.width,
        )..unicodeText = i == 0 ? template.unicodeText : '',
      );
    }
    combineAlternateGlyphsMany(offset, alts);
  }

  /// `OtfGlyphInfoList.Rearrange(int d, int s, int count)` — moves a
  /// contiguous block of glyphs from `[s, s+count)` to start at [d].
  void rearrange(int d, int s, int count) {
    if (count <= 0 || s == d) {
      return;
    }
    final List<OtfGlyphInfo> list = <OtfGlyphInfo>[];
    for (int i = 0; i < count; i++) {
      list.add(glyphs[s + i]);
    }
    if (s > d) {
      for (int j = 0; j < count; j++) {
        glyphs[d + j] = list[j];
      }
    } else {
      // Move right: shift the intermediate glyphs left.
      for (int j = 0; j < count; j++) {
        glyphs[d + j] = list[j];
      }
      for (int i = s + count; i < d + count; i++) {
        if (i < glyphs.length) {
          glyphs[i - count] = glyphs[i];
        }
      }
    }
  }

  /// `OtfGlyphInfoList.GetText` — helper used by `IndicGlyphInfoList`
  /// to read back the joined text for a syllable block.
  String? getText() {
    if (text.isEmpty) {
      return null;
    }
    final StringBuffer sb = StringBuffer();
    text.forEach(sb.write);
    return sb.toString();
  }
}
