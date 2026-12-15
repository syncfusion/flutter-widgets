/// OpenType feature tag constants used by the shaping pipeline.
///
/// Each constant is the 4-character ASCII tag string exactly as it appears
/// in a font's `GSUB` / `GPOS` `FeatureList`.  Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.FeatureTags` / `LanguageScriptTags` /
/// `IndicFlags` classes.
class FeatureTags {
  FeatureTags._();

  // Default and language processing.
  static const String defaultProcessing = 'dflt';
  static const String localizedForms = 'locl';

  // Glyph composition / decomposition.
  static const String glyphCompositionDecomposition = 'ccmp';
  static const String contextualAlternates = 'calt';
  static const String contextualLigatures = 'clig';
  static const String discretionaryLigatures = 'dlig';
  static const String requiredLigatures = 'rlig';
  static const String standardLigatures = 'liga';

  // Kerning.
  static const String kerning = 'kern';

  // Mark positioning.
  static const String markPositioning = 'mark';
  static const String markToMarkPositioning = 'mkmk';
  static const String cursivePositioning = 'curs';
  static const String distances = 'dist';
  static const String aboveBaseMarkPositioning = 'abvm';
  static const String belowBaseMarkPositioning = 'blwm';

  // Substitution (above / below base).
  static const String aboveBaseForms = 'abvf';
  static const String aboveBaseSubstitutions = 'abvs';
  static const String belowBaseForms = 'blwf';
  static const String belowBaseSubstitutions = 'blws';

  // Indic-specific features.
  static const String nuktaForms = 'nukt';
  static const String akhands = 'akhn';
  static const String rakarForms = 'rkrf';
  static const String rephForm = 'rphf';
  static const String prebaseForms = 'pref';
  static const String prebaseSubstitutions = 'pres';
  static const String halfForms = 'half';
  static const String postbaseForms = 'pstf';
  static const String postbaseSubstitutions = 'psts';
  static const String vattuVariants = 'vatu';
  static const String conjuncts = 'cjct';
  static const String conjunctformafterro = 'cfar';
  static const String halantForms = 'haln';
  static const String initialForms = 'init';
  static const String medialForms = 'medi';
  static const String terminalForms = 'fina';

  // Stylistic sets 01..20.
  static const String stylisticSet01 = 'ss01';
  static const String stylisticSet02 = 'ss02';
  static const String stylisticSet03 = 'ss03';
  static const String stylisticSet04 = 'ss04';
  static const String stylisticSet05 = 'ss05';
  static const String stylisticSet06 = 'ss06';
  static const String stylisticSet07 = 'ss07';
  static const String stylisticSet08 = 'ss08';
  static const String stylisticSet09 = 'ss09';
  static const String stylisticSet10 = 'ss10';
  static const String stylisticSet11 = 'ss11';
  static const String stylisticSet12 = 'ss12';
  static const String stylisticSet13 = 'ss13';
  static const String stylisticSet14 = 'ss14';
  static const String stylisticSet15 = 'ss15';
  static const String stylisticSet16 = 'ss16';
  static const String stylisticSet17 = 'ss17';
  static const String stylisticSet18 = 'ss18';
  static const String stylisticSet19 = 'ss19';
  static const String stylisticSet20 = 'ss20';

  // Alternate features.
  static const String accessAllAlternates = 'aalt';
  static const String alternateAnnotationForms = 'nalt';
  static const String stylisticAlternates = 'salt';

  // Character variants.
  static const String characterVariants01 = 'cv01';
  static const String characterVariants02 = 'cv02';
  static const String characterVariants03 = 'cv03';
  static const String characterVariants04 = 'cv04';
  static const String characterVariants05 = 'cv05';
  static const String characterVariants06 = 'cv06';
  static const String characterVariants07 = 'cv07';
  static const String characterVariants08 = 'cv08';
  static const String characterVariants09 = 'cv09';
  static const String characterVariants10 = 'cv10';
  static const String characterVariants11 = 'cv11';
  static const String characterVariants12 = 'cv12';
  static const String characterVariants13 = 'cv13';
  static const String characterVariants14 = 'cv14';
  static const String characterVariants15 = 'cv15';
  static const String characterVariants16 = 'cv16';
  static const String characterVariants17 = 'cv17';
  static const String characterVariants18 = 'cv18';
  static const String characterVariants19 = 'cv19';
  static const String characterVariants20 = 'cv20';

  // Ornaments and decoration.
  static const String ornaments = 'ornm';
  static const String swash = 'swsh';
  static const String historicalForms = 'hist';
  static const String historicalLigatures = 'hlig';
  static const String smallCaps = 'smcp';
  static const String petiteCaps = 'pcap';
  static const String unicase = 'unic';
  static const String titling = 'titl';

  // Numeric features.
  static const String liningFigures = 'lnum';
  static const String oldStyleFigures = 'onum';
  static const String proportionalFigures = 'pnum';
  static const String tabularFigures = 'tnum';
  static const String slashedZero = 'zero';
  static const String ordinalForms = 'ordn';

  // East Asian features.
  static const String jis78Forms = 'jp78';
  static const String jis83Forms = 'jp83';
  static const String jis90Forms = 'jp90';
  static const String jis04Forms = 'jp04';
  static const String simplifiedForms = 'smpl';
  static const String traditionalForms = 'trad';
  static const String fullWidths = 'fwid';
  static const String halfWidths = 'hwid';
  static const String thirdWidths = 'twid';
  static const String quarterWidths = 'qwrd';
  static const String proportionalWidths = 'pwid';
  static const String horizontalKanaAlternates = 'hkna';
  static const String verticalKanaAlternates = 'vkna';
  static const String verticalWriting = 'vert';
  static const String verticalAlternates = 'vrt2';
  static const String verticalAlternatesRotation = 'vrtr';

  // Subscript / superscript.
  static const String superiors = 'sups';
  static const String inferiors = 'subs';

  // Ruby.
  static const String rubyNotationForms = 'ruby';

  // Required features.
  static const String requiredVariationAlternates = 'rvrn';

  // Diacritic / case handling.
  static const String caseSensitiveForms = 'case';
  static const String glyphCompositionDecompositionAlt = 'ccmp';
}

/// OpenType script tags (4-letter ISO 15924 tags).
class LanguageScriptTags {
  LanguageScriptTags._();

  static const String defaultScript = 'DFLT';
  static const String arabic = 'arab';
  static const String bengali = 'beng';
  static const String bengaliV2 = 'bng2';
  static const String devanagari = 'deva';
  static const String devanagariV2 = 'dev2';
  static const String gujarati = 'gujr';
  static const String gujaratiV2 = 'gjr2';
  static const String gurmukhi = 'guru';
  static const String gurmukhiV2 = 'gur2';
  static const String kannada = 'knda';
  static const String kannadaV2 = 'knd2';
  static const String khmer = 'khmr';
  static const String latin = 'latn';
  static const String malayalam = 'mlym';
  static const String malayalamV2 = 'mlm2';
  static const String oriya = 'orya';
  static const String oriyaV2 = 'ory2';
  static const String tamil = 'taml';
  static const String tamilV2 = 'tml2';
  static const String telugu = 'telu';
  static const String teluguV2 = 'tel2';
  static const String thai = 'thai';
  static const String hebrew = 'hebr';
  static const String han = 'hani';
  static const String hiragana = 'kana';
  static const String katakana = 'kana';
  static const String hangul = 'hang';
}

/// Bitmask constants used during Indic shaping to describe syllable
/// positions.  Mirrors the .NET `IndicFlags` class.
class IndicFlags {
  IndicFlags._();

  static const int medial = (1 << 13) | (1 << 31);
  static const int consonant = (1 << 13) | (1 << 31) | medial;
  static const int joiner = (1 << 6) | (1 << 5);
  static const int halant = (1 << 4) | (1 << 14);
  static const int reph = 1 << 2;
  static const int preBase = 1 << 7;
  static const int belowBase = 1 << 8;
  static const int postBase = 1 << 11;
  static const int aboveBase = 1 << 13;
  static const int afterPost = 1 << 14;
}
