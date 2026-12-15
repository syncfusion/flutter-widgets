import '../script_tags.dart';

/// Classifies Unicode code points by script block.
///
/// Used by `ScriptLayouter` to identify which shaping pipeline (Arabic,
/// Indic, Thai, …) a given run of text requires.
class LanguageUtil {
  /// Initializes the script-block lookup tables.
  LanguageUtil() {
    _updateLanguages();
  }

  /// Discards zero-width joiners, BOM, bidi controls and other format
  /// `LanguageUtil.IsDiscardGlyph`.
  static bool isDiscardGlyph(int charCode) {
    if (charCode < 0 || charCode > _discardCharacters.length - 1) {
      return false;
    }
    return _discardCharacters[charCode];
  }

  /// Returns the script tag for the Unicode block containing [c].
  int getLanguage(String c) {
    if (c.isEmpty) {
      return ScriptTags.unknown;
    }
    final code = c.codeUnitAt(0);
    return getGlyphTag(code);
  }

  /// Returns the script tag for the given [code] (codepoint).
  ///
  /// Uses a binary search over the sorted [tagStart] array.
  int getGlyphTag(int code) {
    if (!_isValidCode(code)) {
      return ScriptTags.unknown;
    }
    final int idx = _findIndex(_tagStart, code);
    if (idx >= 0 && idx < _unicodeTags.length) {
      return _unicodeTags[idx];
    }
    return ScriptTags.unknown;
  }

  /// Binary search helper (mirrors .NET `Array.BinarySearch`).
  int findIndex(List<int> array, int key) => _findIndex(array, key);

  bool _isValidCode(int code) {
    if (code < 0 || code > 0x10FFFF) {
      return false;
    }
    // Exclude surrogate range.
    if (code >= 0xD800 && code <= 0xDFFF) {
      return false;
    }
    return true;
  }

  int _findIndex(List<int> array, int key) {
    int lo = 0;
    int hi = array.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final v = array[mid];
      if (v == key) {
        return mid;
      }
      if (v < key) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    // Return the index of the largest entry <= key.
    return lo - 1;
  }

  void _updateLanguages() {
    _tagStart.clear();
    _unicodeTags.clear();
    _languageTags.clear();

    for (final entry in _unicodeBlocks) {
      _tagStart.add(entry.start);
      _unicodeTags.add(entry.tag);
      _languageTags[entry.start] = UnicodeLanguageInfo(
        entry.name,
        entry.start,
        entry.end,
      );
    }
  }

  // ----- tables -----------------------------------------------------------

  /// Sorted list of block start codepoints.
  final List<int> _tagStart = <int>[];

  /// Parallel list of script tags for each [_tagStart] entry.
  final List<int> _unicodeTags = <int>[];

  /// Map from block start codepoint to its info record.
  final Map<int, UnicodeLanguageInfo> _languageTags =
      <int, UnicodeLanguageInfo>{};

  /// Look up a script tag by its block start codepoint (e.g. 0x0600 for
  /// Arabic).  Returns 0 ([ScriptTags.unknown]) when not found.
  int operator [](int start) {
    final info = _languageTags[start];
    if (info == null) {
      return ScriptTags.unknown;
    }
    return info.script;
  }

  /// Direct lookup used by shaping; returns the [UnicodeLanguageInfo] for
  /// a given block start codepoint, or `null` if absent.
  UnicodeLanguageInfo? languageInfoFor(int start) => _languageTags[start];

  static final List<_Block> _unicodeBlocks = <_Block>[
    const _Block('Basic Latin', 0x0000, 0x007F, ScriptTags.latin),
    const _Block('Latin-1 Supplement', 0x0080, 0x00FF, ScriptTags.latin),
    const _Block('Latin Extended-A', 0x0100, 0x017F, ScriptTags.latin),
    const _Block('Latin Extended-B', 0x0180, 0x024F, ScriptTags.latin),
    const _Block('IPA Extensions', 0x0250, 0x02AF, ScriptTags.latin),
    const _Block('Spacing Modifier Letters', 0x02B0, 0x02FF, ScriptTags.latin),
    const _Block(
      'Combining Diacritical Marks',
      0x0300,
      0x036F,
      ScriptTags.inherited,
    ),
    const _Block('Greek and Coptic', 0x0370, 0x03FF, ScriptTags.greek),
    const _Block('Cyrillic', 0x0400, 0x04FF, ScriptTags.cyrillic),
    const _Block('Cyrillic Supplement', 0x0500, 0x052F, ScriptTags.cyrillic),
    const _Block('Armenian', 0x0530, 0x058F, ScriptTags.armenian),
    const _Block('Hebrew', 0x0590, 0x05FF, ScriptTags.hebrew),
    const _Block('Arabic', 0x0600, 0x06FF, ScriptTags.arabic),
    const _Block('Syriac', 0x0700, 0x074F, ScriptTags.syriac),
    const _Block('Arabic Supplement', 0x0750, 0x077F, ScriptTags.arabic),
    const _Block('Thaana', 0x0780, 0x07BF, ScriptTags.thaana),
    const _Block('NKo', 0x07C0, 0x07FF, ScriptTags.nko),
    const _Block('Devanagari', 0x0900, 0x097F, ScriptTags.devanagari),
    const _Block('Bengali', 0x0980, 0x09FF, ScriptTags.bengali),
    const _Block('Gurmukhi', 0x0A00, 0x0A7F, ScriptTags.gurmukhi),
    const _Block('Gujarati', 0x0A80, 0x0AFF, ScriptTags.gujarati),
    const _Block('Oriya', 0x0B00, 0x0B7F, ScriptTags.oriya),
    const _Block('Tamil', 0x0B80, 0x0BFF, ScriptTags.tamil),
    const _Block('Telugu', 0x0C00, 0x0C7F, ScriptTags.telugu),
    const _Block('Kannada', 0x0C80, 0x0CFF, ScriptTags.kannada),
    const _Block('Malayalam', 0x0D00, 0x0D7F, ScriptTags.malayalam),
    const _Block('Sinhala', 0x0D80, 0x0DFF, ScriptTags.sinhala),
    const _Block('Thai', 0x0E00, 0x0E7F, ScriptTags.thai),
    const _Block('Lao', 0x0E80, 0x0EFF, ScriptTags.lao),
    const _Block('Tibetan', 0x0F00, 0x0FFF, ScriptTags.tibetan),
    const _Block('Myanmar', 0x1000, 0x109F, ScriptTags.myanmar),
    const _Block('Georgian', 0x10A0, 0x10FF, ScriptTags.georgian),
    const _Block('Hangul Jamo', 0x1100, 0x11FF, ScriptTags.hangulJamo),
    const _Block('Ethiopic', 0x1200, 0x137F, ScriptTags.ethiopic),
    const _Block('Ethiopic Supplement', 0x1380, 0x139F, ScriptTags.ethiopic),
    const _Block('Cherokee', 0x13A0, 0x13FF, ScriptTags.cherokee),
    const _Block(
      'Unified Canadian Aboriginal Syllabics',
      0x1400,
      0x167F,
      ScriptTags.canadianAboriginal,
    ),
    const _Block('Ogham', 0x1680, 0x169F, ScriptTags.ogham),
    const _Block('Runic', 0x16A0, 0x16FF, ScriptTags.runic),
    const _Block('Khmer', 0x1780, 0x17FF, ScriptTags.khmer),
    const _Block('Mongolian', 0x1800, 0x18AF, ScriptTags.mongolian),
    const _Block('Latin Extended Additional', 0x1E00, 0x1EFF, ScriptTags.latin),
    const _Block('Greek Extended', 0x1F00, 0x1FFF, ScriptTags.greek),
    const _Block('General Punctuation', 0x2000, 0x206F, ScriptTags.common),
    const _Block(
      'Superscripts and Subscripts',
      0x2070,
      0x209F,
      ScriptTags.common,
    ),
    const _Block('Currency Symbols', 0x20A0, 0x20CF, ScriptTags.common),
    const _Block(
      'Combining Diacritical Marks for Symbols',
      0x20D0,
      0x20FF,
      ScriptTags.inherited,
    ),
    const _Block('Letterlike Symbols', 0x2100, 0x214F, ScriptTags.common),
    const _Block('Number Forms', 0x2150, 0x218F, ScriptTags.common),
    const _Block('Arrows', 0x2190, 0x21FF, ScriptTags.common),
    const _Block('Mathematical Operators', 0x2200, 0x22FF, ScriptTags.common),
    const _Block('Miscellaneous Technical', 0x2300, 0x23FF, ScriptTags.common),
    const _Block('Control Pictures', 0x2400, 0x243F, ScriptTags.common),
    const _Block(
      'Optical Character Recognition',
      0x2440,
      0x245F,
      ScriptTags.common,
    ),
    const _Block('Enclosed Alphanumerics', 0x2460, 0x24FF, ScriptTags.common),
    const _Block('Box Drawing', 0x2500, 0x257F, ScriptTags.common),
    const _Block('Block Elements', 0x2580, 0x259F, ScriptTags.common),
    const _Block('Geometric Shapes', 0x25A0, 0x25FF, ScriptTags.common),
    const _Block('Miscellaneous Symbols', 0x2600, 0x26FF, ScriptTags.common),
    const _Block('Dingbats', 0x2700, 0x27BF, ScriptTags.common),
    const _Block(
      'Miscellaneous Mathematical Symbols-A',
      0x27C0,
      0x27EF,
      ScriptTags.common,
    ),
    const _Block('Supplemental Arrows-A', 0x27F0, 0x27FF, ScriptTags.common),
    const _Block('Supplemental Arrows-B', 0x2900, 0x297F, ScriptTags.common),
    const _Block(
      'Miscellaneous Mathematical Symbols-B',
      0x2980,
      0x29FF,
      ScriptTags.common,
    ),
    const _Block(
      'Supplemental Mathematical Operators',
      0x2A00,
      0x2AFF,
      ScriptTags.common,
    ),
    const _Block(
      'Miscellaneous Symbols and Arrows',
      0x2B00,
      0x2BFF,
      ScriptTags.common,
    ),
    const _Block('CJK Radicals Supplement', 0x2E80, 0x2EFF, ScriptTags.han),
    const _Block('Kangxi Radicals', 0x2F00, 0x2FDF, ScriptTags.han),
    const _Block(
      'Ideographic Description Characters',
      0x2FF0,
      0x2FFF,
      ScriptTags.common,
    ),
    const _Block('CJK Symbols and Punctuation', 0x3000, 0x303F, ScriptTags.han),
    const _Block('Hiragana', 0x3040, 0x309F, ScriptTags.hiragana),
    const _Block('Katakana', 0x30A0, 0x30FF, ScriptTags.katakana),
    const _Block('Bopomofo', 0x3100, 0x312F, ScriptTags.bopomofo),
    const _Block(
      'Hangul Compatibility Jamo',
      0x3130,
      0x318F,
      ScriptTags.hangulJamo,
    ),
    const _Block('Kanbun', 0x3190, 0x319F, ScriptTags.common),
    const _Block('Bopomofo Extended', 0x31A0, 0x31BF, ScriptTags.bopomofo),
    const _Block('CJK Strokes', 0x31C0, 0x31EF, ScriptTags.common),
    const _Block(
      'Katakana Phonetic Extensions',
      0x31F0,
      0x31FF,
      ScriptTags.katakana,
    ),
    const _Block(
      'Enclosed CJK Letters and Months',
      0x3200,
      0x32FF,
      ScriptTags.han,
    ),
    const _Block('CJK Compatibility', 0x3300, 0x33FF, ScriptTags.han),
    const _Block(
      'CJK Unified Ideographs Extension A',
      0x3400,
      0x4DBF,
      ScriptTags.han,
    ),
    const _Block('Hangul Syllables', 0xAC00, 0xD7A3, ScriptTags.hangul),
    const _Block('CJK Unified Ideographs', 0x4E00, 0x9FFF, ScriptTags.han),
    const _Block('Yi Syllables', 0xA000, 0xA48F, ScriptTags.yi),
    const _Block('Yi Radicals', 0xA490, 0xA4CF, ScriptTags.yi),
    const _Block(
      'Hangul Jamo Extended-A',
      0xA960,
      0xA97F,
      ScriptTags.hangulJamo,
    ),
    const _Block(
      'Hangul Jamo Extended-B',
      0xD7B0,
      0xD7FF,
      ScriptTags.hangulJamo,
    ),
    const _Block('Private Use Area', 0xE000, 0xF8FF, ScriptTags.common),
    const _Block(
      'CJK Compatibility Ideographs',
      0xF900,
      0xFAFF,
      ScriptTags.han,
    ),
    const _Block(
      'Alphabetic Presentation Forms',
      0xFB00,
      0xFB4F,
      ScriptTags.latin,
    ),
    const _Block(
      'Arabic Presentation Forms-A',
      0xFB50,
      0xFDFF,
      ScriptTags.arabic,
    ),
    const _Block('Variation Selectors', 0xFE00, 0xFE0F, ScriptTags.inherited),
    const _Block('Vertical Forms', 0xFE10, 0xFE1F, ScriptTags.common),
    const _Block('Combining Half Marks', 0xFE20, 0xFE2F, ScriptTags.inherited),
    const _Block('CJK Compatibility Forms', 0xFE30, 0xFE4F, ScriptTags.common),
    const _Block('Small Form Variants', 0xFE50, 0xFE6F, ScriptTags.common),
    const _Block(
      'Arabic Presentation Forms-B',
      0xFE70,
      0xFEFF,
      ScriptTags.arabic,
    ),
    const _Block(
      'Halfwidth and Fullwidth Forms',
      0xFF00,
      0xFFEF,
      ScriptTags.common,
    ),
    const _Block('Specials', 0xFFF0, 0xFFFF, ScriptTags.common),
    const _Block('Linear B Syllabary', 0x10000, 0x1007F, ScriptTags.linearB),
    const _Block('Linear B Ideograms', 0x10080, 0x100FF, ScriptTags.linearB),
    const _Block('Aegean Numbers', 0x10100, 0x1013F, ScriptTags.common),
    const _Block('Old Italic', 0x10300, 0x1032F, ScriptTags.oldItalic),
    const _Block('Gothic', 0x10330, 0x1034F, ScriptTags.gothic),
    const _Block('Ugaritic', 0x10380, 0x1039F, ScriptTags.ugariticCuneiform),
    const _Block('Deseret', 0x10400, 0x1044F, ScriptTags.deseret),
    const _Block('Shavian', 0x10450, 0x1047F, ScriptTags.shavian),
    const _Block('Osmanya', 0x10480, 0x104AF, ScriptTags.osmanya),
    const _Block(
      'Cypriot Syllabary',
      0x10800,
      0x1083F,
      ScriptTags.cypriotSyllabary,
    ),
    const _Block('Phoenician', 0x10900, 0x1091F, ScriptTags.phoenician),
    const _Block('Lydian', 0x10920, 0x1093F, ScriptTags.lydian),
    const _Block('Kharoshthi', 0x10A00, 0x10A5F, ScriptTags.kharosthi),
    const _Block('Coptic', 0x2C80, 0x2CFF, ScriptTags.coptic),
    const _Block(
      'Old South Arabian',
      0x10A60,
      0x10A7F,
      ScriptTags.oldSouthArabian,
    ),
    const _Block('Avestan', 0x10B00, 0x10B3F, ScriptTags.avestan),
    const _Block(
      'Inscriptional Parthian',
      0x10B40,
      0x10B5F,
      ScriptTags.inscriptionalParthian,
    ),
    const _Block(
      'Inscriptional Pahlavi',
      0x10B60,
      0x10B7F,
      ScriptTags.inscriptionalPahlavi,
    ),
    const _Block('Old Turkic', 0x10C00, 0x10C4F, ScriptTags.oldTurkic),
    const _Block('Rumi Numeral Symbols', 0x10E60, 0x10E7F, ScriptTags.common),
    const _Block('Brahmi', 0x11000, 0x1107F, ScriptTags.brahmi),
    const _Block('Kaithi', 0x11080, 0x110CF, ScriptTags.kaithi),
    const _Block('Sora Sompeng', 0x110D0, 0x110FF, ScriptTags.soraSompeng),
    const _Block('Chakma', 0x11100, 0x1114F, ScriptTags.chakma),
    const _Block('Sharada', 0x11180, 0x111DF, ScriptTags.sharada),
    const _Block('Takri', 0x11680, 0x116CF, ScriptTags.takri),
    const _Block('Lepcha', 0x1C00, 0x1C4F, ScriptTags.lepcha),
    const _Block('Ol Chiki', 0x1C50, 0x1C7F, ScriptTags.olChiki),
    const _Block('Sundanese', 0x1B80, 0x1BBF, ScriptTags.sundanese),
    const _Block('Vai', 0xA500, 0xA63F, ScriptTags.vai),
    const _Block('Saurashtra', 0xA880, 0xA8DF, ScriptTags.saurashtra),
    const _Block('Batak', 0x1BC0, 0x1BFF, ScriptTags.batak),
    const _Block('Lisu', 0xA4D0, 0xA4FF, ScriptTags.lisu),
    const _Block('Bamum', 0xA6A0, 0xA6FF, ScriptTags.bamum),
    const _Block('Kayah Li', 0xA900, 0xA92F, ScriptTags.kayahLi),
    const _Block('Rejang', 0xA930, 0xA95F, ScriptTags.rejang),
    const _Block('Cham', 0xAA00, 0xAA5F, ScriptTags.cham),
    const _Block('Tai Viet', 0xAA80, 0xAADF, ScriptTags.taiViet),
    const _Block('Meetei Mayek', 0xABC0, 0xABFF, ScriptTags.meeteiMayek),
    const _Block('Samaritan', 0x0800, 0x083F, ScriptTags.samaritan),
    const _Block('Mandaic', 0x0840, 0x085F, ScriptTags.mandaic),
    const _Block('Tai Tham', 0x1A20, 0x1AAF, ScriptTags.taiTham),
    const _Block('Miao', 0x16F00, 0x16F9F, ScriptTags.miao),
    const _Block('Javanese', 0xA980, 0xA9DF, ScriptTags.javanese),
    const _Block('Lycian', 0x10280, 0x1029F, ScriptTags.lycian),
    const _Block('Carian', 0x102A0, 0x102DF, ScriptTags.carian),
    const _Block(
      'Egyptian Hieroglyphs',
      0x13000,
      0x1342F,
      ScriptTags.egyptianHieroglyphs,
    ),
    const _Block(
      'Imperial Aramaic',
      0x10840,
      0x1085F,
      ScriptTags.imperialAramaic,
    ),
    const _Block('Cuneiform', 0x12000, 0x123FF, ScriptTags.cuneiform),
    const _Block('New Tai Lue', 0x1980, 0x19DF, ScriptTags.newTaiLue),
    const _Block('Buginese', 0x1A00, 0x1A1F, ScriptTags.buginese),
    const _Block('Tagalog', 0x1700, 0x171F, ScriptTags.tagalog),
    const _Block('Hanunoo', 0x1720, 0x173F, ScriptTags.hanunoo),
    const _Block('Buhid', 0x1740, 0x175F, ScriptTags.buhid),
    const _Block('Tagbanwa', 0x1760, 0x177F, ScriptTags.tagbanwa),
    const _Block('Limbu', 0x1900, 0x194F, ScriptTags.limbu),
    const _Block('Syloti Nagri', 0xA800, 0xA82F, ScriptTags.sylotiNagri),
    const _Block('Balinese', 0x1B00, 0x1B7F, ScriptTags.balinese),
    const _Block(
      'Old Persian',
      0x103A0,
      0x103DF,
      ScriptTags.oldPersianCuneiform,
    ),
    const _Block(
      'Meroitic Hieroglyphs',
      0x10980,
      0x1099F,
      ScriptTags.meroiticHieroglyphs,
    ),
    const _Block(
      'Meroitic Cursive',
      0x109A0,
      0x109FF,
      ScriptTags.meroiticCursive,
    ),
    const _Block('Phags-pa', 0xA840, 0xA87F, ScriptTags.phagspa),
    const _Block(
      'Musical Symbols',
      0x1D100,
      0x1D1FF,
      ScriptTags.musicalSymbols,
    ),
    const _Block(
      'Mathematical Alphanumeric Symbols',
      0x1D400,
      0x1D7FF,
      ScriptTags.mathematicalAlphanumericSymbols,
    ),
    const _Block(
      'Byzantine Musical Symbols',
      0x1D000,
      0x1D0FF,
      ScriptTags.byzantineMusic,
    ),
    const _Block('Braille Patterns', 0x2800, 0x28FF, ScriptTags.braille),
    const _Block(
      'CJK Unified Ideographs Extension B',
      0x20000,
      0x2A6DF,
      ScriptTags.han,
    ),
    const _Block(
      'CJK Unified Ideographs Extension C',
      0x2A700,
      0x2B73F,
      ScriptTags.han,
    ),
    const _Block(
      'CJK Unified Ideographs Extension D',
      0x2B740,
      0x2B81F,
      ScriptTags.han,
    ),
    const _Block(
      'CJK Compatibility Ideographs Supplement',
      0x2F800,
      0x2FA1F,
      ScriptTags.han,
    ),
    const _Block('Glagolitic', 0x2C00, 0x2C5F, ScriptTags.glagolitic),
    const _Block('Tifinagh', 0x2D30, 0x2D7F, ScriptTags.tifinagh),
    const _Block(
      'Variation Selectors Supplement',
      0xE0100,
      0xE01EF,
      ScriptTags.inherited,
    ),
  ];

  /// A precomputed bitmap of the discardable code points (0..917632).
  /// Indexed by codepoint; `true` means the codepoint should be dropped
  /// during shaping.  Mirrors .NET `LanguageUtil.dicardCharacters`.
  static final List<bool> _discardCharacters = _buildDiscardTable();

  static List<bool> _buildDiscardTable() {
    const int max = 917632;
    final List<bool> t = List<bool>.filled(max + 1, false);

    // Control chars (0..31) and DEL (127).
    for (int i = 0; i < 32; i++) {
      t[i] = true;
    }
    t[127] = true;

    // Format / zero-width / bidi marks.
    for (final int c in const <int>[
      0x034F, // combining grapheme joiner
      0x200B, // zero-width space
      0x200C, // ZWNJ
      0x200D, // ZWJ
      0x200E, // LRM
      0x200F, // RLM
      0x202A, 0x202B, 0x202C, 0x202D, 0x202E, // embedding/override
      0x2060, // word joiner
      0x2061, 0x2062, 0x2063, 0x2064, // invisible math
      0xFEFF, // BOM / ZWNBSP
      0xFFF9, 0xFFFA, 0xFFFB, // interlinear annotations
      0xE0001, // language tag
    ]) {
      if (c <= max) {
        t[c] = true;
      }
    }

    // Variation selectors U+FE00..U+FE0F and U+E0100..U+E01EF.
    for (int i = 0xFE00; i <= 0xFE0F; i++) {
      t[i] = true;
    }
    for (int i = 0xE0100; i <= 0xE01EF; i++) {
      t[i] = true;
    }

    return t;
  }
}

/// Block entry used while building the lookup tables.
class _Block {
  const _Block(this.name, this.start, this.end, this.tag);
  final String name;
  final int start;
  final int end;
  final int tag;
}

/// Information record about a Unicode block (used during shaping).
class UnicodeLanguageInfo {
  /// Creates a new instance.
  UnicodeLanguageInfo(
    this.languageName,
    this.startAt,
    this.endAt, [
    this.script = ScriptTags.unknown,
  ]);

  /// Human-readable name of the block (e.g. "Arabic").
  final String languageName;

  /// Block start codepoint.
  final int startAt;

  /// Block end codepoint (inclusive).
  final int endAt;

  /// Resolved OpenType script tag for this block.
  final int script;
}
