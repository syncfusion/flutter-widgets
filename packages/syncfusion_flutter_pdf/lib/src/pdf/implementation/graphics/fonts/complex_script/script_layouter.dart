import '../open_type/lookup_table.dart';
import '../unicode_true_type_font.dart';
import 'indic_character_classifier.dart';
import 'indic_glyph_info_list.dart';
import 'indic_script.dart';
import 'indic_script_layouter.dart';
import 'language_util/feature_tags.dart';
import 'language_util/language_util.dart';
import 'otf_glyph_info.dart';
import 'script_feature.dart';
import 'script_tags.dart';

const Map<int, List<int>> _tamilCanonicalDecompositions = <int, List<int>>{
  0x0BCA: <int>[0x0BC6, 0x0BBE],
  0x0BCB: <int>[0x0BC7, 0x0BBE],
  0x0BCC: <int>[0x0BC6, 0x0BD7],
};

String normalizeTamilUnicode(String input) {
  final List<int> codePoints = <int>[];
  for (final int codePoint in input.runes) {
    codePoints.addAll(
      _tamilCanonicalDecompositions[codePoint] ?? <int>[codePoint],
    );
  }
  return String.fromCharCodes(codePoints);
}

/// Top-level dispatcher used by `UnicodeTrueTypeFont.getOtfGlyphs`.
///
/// Picks the matching OpenType feature tags for the script of the
/// incoming run, then runs the per-script shaping pass (Indic,
/// Khmer, Thai, Arabic, or default).  Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.ScriptLayouter` class.
class ScriptLayouter {
  ScriptLayouter() {
    _opentTypeScriptTags[ScriptTags.arabic] = <String>[
      LanguageScriptTags.arabic,
    ];
    _opentTypeScriptTags[ScriptTags.bengali] = <String>[
      LanguageScriptTags.bengaliV2,
      LanguageScriptTags.bengali,
    ];
    _opentTypeScriptTags[ScriptTags.devanagari] = <String>[
      LanguageScriptTags.devanagariV2,
      LanguageScriptTags.devanagari,
    ];
    _opentTypeScriptTags[ScriptTags.gurmukhi] = <String>[
      LanguageScriptTags.gurmukhiV2,
      LanguageScriptTags.gurmukhi,
    ];
    _opentTypeScriptTags[ScriptTags.gujarati] = <String>[
      LanguageScriptTags.gujaratiV2,
      LanguageScriptTags.gujarati,
    ];
    _opentTypeScriptTags[ScriptTags.kannada] = <String>[
      LanguageScriptTags.kannadaV2,
      LanguageScriptTags.kannada,
    ];
    _opentTypeScriptTags[ScriptTags.khmer] = <String>[LanguageScriptTags.khmer];
    _opentTypeScriptTags[ScriptTags.latin] = <String>[LanguageScriptTags.latin];
    _opentTypeScriptTags[ScriptTags.malayalam] = <String>[
      LanguageScriptTags.malayalamV2,
      LanguageScriptTags.malayalam,
    ];
    _opentTypeScriptTags[ScriptTags.oriya] = <String>[
      LanguageScriptTags.oriyaV2,
      LanguageScriptTags.oriya,
    ];
    _opentTypeScriptTags[ScriptTags.tamil] = <String>[
      LanguageScriptTags.tamilV2,
      LanguageScriptTags.tamil,
    ];
    _opentTypeScriptTags[ScriptTags.telugu] = <String>[
      LanguageScriptTags.teluguV2,
      LanguageScriptTags.telugu,
    ];
    _opentTypeScriptTags[ScriptTags.thai] = <String>[LanguageScriptTags.thai];
  }

  /// Arabic codepoints that always emit as isolated regardless of the
  /// surrounding glyphs.  Mirrors .NET `arabicIsolatedCode`.
  static final List<int> _arabicIsolatedCode = <int>[
    1575,
    1577,
    1583,
    1584,
    1585,
    1586,
    1608,
  ];

  final Map<int, List<String>> _opentTypeScriptTags = <int, List<String>>{};

  final LanguageUtil _languageUtil = LanguageUtil();

  /// Applies the appropriate shaping pass for [script] to
  /// [glyphInfoList].  Returns `true` if any substitution happened.
  ///
  /// The font argument may carry GSUB / GPOS / GDEF tables that
  /// expose `languageRecord`, `otFeature`, and `getLookups` via
  /// dynamic dispatch (see `fonts/open_type/`).  Lookup tables must
  /// implement the `LookupLike` duck-type with `bool
  /// replaceGlyphs(OtfGlyphInfoList)` and `bool
  /// replaceGlyph(OtfGlyphInfoList)`.
  bool doLayout(
    UnicodeTrueTypeFont font,
    OtfGlyphInfoList glyphInfoList,
    int script,
  ) {
    final List<String>? tags = _opentTypeScriptTags[script];
    if (tags == null) {
      return false;
    }
    final dynamic gsubTable = _getFontTable(font, 'GSUB');
    if (gsubTable == null) {
      return false;
    }
    String? otfScriptTag;
    dynamic languageRecord;
    for (final String scriptTag in tags) {
      languageRecord = gsubTable.languageRecord(scriptTag);
      if (languageRecord != null) {
        otfScriptTag = scriptTag;
        break;
      }
    }
    if (languageRecord == null || otfScriptTag == null) {
      return false;
    }
    switch (script) {
      case ScriptTags.devanagari:
      case ScriptTags.bengali:
      case ScriptTags.gurmukhi:
      case ScriptTags.gujarati:
      case ScriptTags.oriya:
      case ScriptTags.tamil:
      case ScriptTags.telugu:
      case ScriptTags.kannada:
      case ScriptTags.malayalam:
      case ScriptTags.khmer:
        return _doIndicScriptShape(
          font,
          glyphInfoList,
          script,
          gsubTable,
          otfScriptTag,
          languageRecord,
        );
      case ScriptTags.thai:
        return _doThaiScriptShape(
          font,
          glyphInfoList,
          gsubTable,
          otfScriptTag,
          languageRecord,
        );
      case ScriptTags.arabic:
        return _doArabicScriptShape(
          font,
          glyphInfoList,
          gsubTable,
          otfScriptTag,
          languageRecord,
        );
      default:
        return false;
    }
  }

  /// Internal: fetch a named table from a `TtfReader`-derived font
  /// instance via dynamic dispatch.  Returns `null` when absent.
  dynamic _getFontTable(UnicodeTrueTypeFont font, String tag) {
    try {
      final dynamic reader = (font as dynamic).reader;
      if (reader == null) {
        return null;
      }
      switch (tag) {
        case 'GSUB':
          return reader.gsub;
        case 'GPOS':
          return reader.gpos;
        case 'GDEF':
          return reader.gdef;
        case 'CMAP':
          return reader.cmap;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  bool _doIndicScriptShape(
    UnicodeTrueTypeFont font,
    OtfGlyphInfoList glyphList,
    int script,
    Object? gsubTable,
    String otfScriptTag,
    dynamic languageRecord,
  ) {
    _normalizeGlyphList(font, glyphList);
    final IndicScriptLayouter layouter = IndicScriptLayouter();
    layouter.replaceDefaultGlyphs(font, glyphList);
    final List<IndicGlyphInfoList> iGlyphList = _getIndicCharacterGroup(
      glyphList,
    );
    final Map<String, List<Object?>> lookupTables = _getLookupTables(
      font,
      gsubTable,
      otfScriptTag,
      languageRecord,
    );
    if (iGlyphList.isNotEmpty) {
      final List<ScriptFeature> scriptFeatures = _getScriptFeatures(1);
      final List<ScriptFeature> featureList = _getScriptFeatures(2);
      final List<ScriptFeature> advanceFeatures = _getScriptFeatures(3);
      final IndicScript iScript = _getIndicScript(script);
      final bool isOldSpec = iScript.oldVersion && !otfScriptTag.endsWith('2');
      final List<Object?>? opentl = lookupTables[FeatureTags.localizedForms];
      final List<Object?>? ccmp =
          lookupTables[FeatureTags.glyphCompositionDecomposition];
      final List<Object?>? blwf = lookupTables[FeatureTags.belowBaseForms];
      final List<Object?>? pstf = lookupTables[FeatureTags.postbaseForms];
      final List<Object?>? pref = lookupTables[FeatureTags.prebaseForms];
      final List<Object?>? rphf = lookupTables[FeatureTags.rephForm];
      for (int i = 0; i < iGlyphList.length; i++) {
        IndicGlyphInfoList indicGlyphInfo = iGlyphList[i];
        _replaceGlyphs(opentl, indicGlyphInfo);
        _replaceGlyphs(ccmp, indicGlyphInfo);
        layouter.setPosition(font, indicGlyphInfo, iScript, blwf, pstf, pref);
        layouter.reorderFullPass(
          indicGlyphInfo,
          iScript,
          rphf,
          pref,
          isOldSpec,
          script,
        );
        _applyScriptFeatures(scriptFeatures, indicGlyphInfo, lookupTables);
        layouter.reorderGlyphs(indicGlyphInfo, iScript, script);
        indicGlyphInfo = _applyScriptFeaturesSelection(
          indicGlyphInfo,
          featureList,
          lookupTables,
        );
        iGlyphList[i] = indicGlyphInfo;
        // Apply general GSUB ligature / contextual features after the
        // script-specific ones.  Noto Sans Devanagari (and many other
        // modern Indic fonts) encode the conjunct ligatures such as
        // प + ् + र → प्र in the OpenType `rlig` lookup, not in the
        // Indic-specific `cjct` / `akhn` lookups — the .NET layout
        // applies `rlig` / `liga` / `clig` here as well.
        final List<Object?>? requiredLigatureLookups =
            lookupTables[FeatureTags.requiredLigatures];
        _replaceGlyphs(requiredLigatureLookups, indicGlyphInfo);
        final List<Object?>? standardLigatureLookups =
            lookupTables[FeatureTags.standardLigatures];
        _replaceGlyphs(standardLigatureLookups, indicGlyphInfo);
        final List<Object?>? contextualLigatureLookups =
            lookupTables[FeatureTags.contextualLigatures];
        _replaceGlyphs(contextualLigatureLookups, indicGlyphInfo);
        final List<Object?>? contextualAlternatesLookup =
            lookupTables[FeatureTags.contextualAlternates];
        _replaceGlyphs(contextualAlternatesLookup, indicGlyphInfo);
        _applyScriptFeatures(advanceFeatures, indicGlyphInfo, lookupTables);
        if (script == ScriptTags.tamil) {
          indicGlyphInfo.doOrder();
        }
      }
      // Stitch the resulting syllable blocks back into the parent list.
      final OtfGlyphInfoList otGlyphInfoList = OtfGlyphInfoList.empty();
      for (int i = 0; i < glyphList.start; i++) {
        otGlyphInfoList.glyphs.add(glyphList.glyphs[i]);
        otGlyphInfoList.text.add('');
      }
      int index = glyphList.start;
      for (final IndicGlyphInfoList iGlyph in iGlyphList) {
        if (iGlyph.glyphInfoStart > index) {
          for (int i = index; i < iGlyph.glyphInfoStart; i++) {
            otGlyphInfoList.glyphs.add(glyphList.glyphs[i]);
            otGlyphInfoList.text.add('');
          }
        }
        final int length = otGlyphInfoList.glyphs.length;
        for (int i = 0; i < iGlyph.glyphs.length; i++) {
          otGlyphInfoList.glyphs.add(iGlyph.glyphs[i]);
          otGlyphInfoList.text.add('');
        }
        otGlyphInfoList.setText(
          length,
          otGlyphInfoList.glyphs.length,
          iGlyph.getText() ?? '',
        );
        index = iGlyph.glyphInfoEnd;
      }
      for (int i = index; i < glyphList.end; i++) {
        otGlyphInfoList.glyphs.add(glyphList.glyphs[i]);
        otGlyphInfoList.text.add('');
      }
      for (int i = glyphList.end; i < glyphList.glyphs.length; i++) {
        otGlyphInfoList.glyphs.add(glyphList.glyphs[i]);
        otGlyphInfoList.text.add('');
      }
      otGlyphInfoList.end = otGlyphInfoList.glyphs.length;
      glyphList.replaceAllContent(otGlyphInfoList);
      return true;
    }
    return false;
  }

  bool _doThaiScriptShape(
    UnicodeTrueTypeFont font,
    OtfGlyphInfoList glyphList,
    Object? gsubTable,
    String otfScriptTag,
    dynamic languageRecord,
  ) {
    glyphList.isThaiShaping = true;
    final Map<String, List<Object?>> lookupTables = _getLookupTables(
      font,
      gsubTable,
      otfScriptTag,
      languageRecord,
    );
    bool result = false;
    final List<Object?>? lkTable =
        lookupTables[FeatureTags.glyphCompositionDecomposition];
    if (_replaceGlyphs(lkTable, glyphList)) {
      result = true;
    }
    final List<Object?>? markPos = lookupTables[FeatureTags.markPositioning];
    if (_replaceGlyphs(markPos, glyphList)) {
      result = true;
    }
    final List<Object?>? markToMark =
        lookupTables[FeatureTags.markToMarkPositioning];
    if (_replaceGlyphs(markToMark, glyphList)) {
      result = true;
    }
    final List<Object?>? liga = lookupTables[FeatureTags.standardLigatures];
    if (_replaceGlyphs(liga, glyphList)) {
      result = true;
    }
    glyphList.isThaiShaping = false;
    return result;
  }

  bool _doArabicScriptShape(
    UnicodeTrueTypeFont font,
    OtfGlyphInfoList glyphList,
    Object? gsubTable,
    String otfScriptTag,
    dynamic languageRecord,
  ) {
    final Map<String, List<Object?>> lookupTables = _getLookupTables(
      font,
      gsubTable,
      otfScriptTag,
      languageRecord,
    );
    final List<Object?>? initialForms = lookupTables[FeatureTags.initialForms];
    final List<Object?>? medialForms = lookupTables[FeatureTags.medialForms];
    final List<Object?>? terminalForms =
        lookupTables[FeatureTags.terminalForms];
    final List<Object?>? ligatureForms =
        lookupTables[FeatureTags.requiredLigatures];

    glyphList.isThaiShaping = true;
    final List<Object?>? lkTable =
        lookupTables[FeatureTags.glyphCompositionDecomposition];
    bool result = _replaceGlyphs(lkTable, glyphList);
    glyphList.isThaiShaping = false;

    final dynamic gdefTable = _getFontTable(font, 'GDEF');
    final List<int> wordList = _breakArabicLineIntoWords(glyphList, gdefTable);

    if (_doInitMediFinaShaping(
      glyphList,
      initialForms,
      medialForms,
      terminalForms,
      wordList,
    )) {
      result = true;
    }

    final int startIndex = glyphList.start;
    int endIndex = glyphList.end;
    int blockCount = 0;
    for (int i = 0; i < wordList.length; i += 2) {
      final int splitStartCount = wordList[i] + blockCount;
      final int splitEndCount = wordList[i + 1] + blockCount;
      glyphList.start = splitStartCount;
      glyphList.end = splitEndCount;
      if (_doLigatureFeature(glyphList, ligatureForms)) {
        result = true;
      }
      blockCount += glyphList.end - splitEndCount;
      wordList[i] = glyphList.start;
      wordList[i + 1] = glyphList.end;
    }
    endIndex += blockCount;
    const List<String> markCollection = <String>[
      FeatureTags.cursivePositioning,
      FeatureTags.markPositioning,
      FeatureTags.markToMarkPositioning,
    ];
    for (int index = 0; index < wordList.length; index += 2) {
      glyphList.start = wordList[index];
      glyphList.end = wordList[index + 1];
      for (final String sfTag in markCollection) {
        if (_replaceGlyphs(lookupTables[sfTag], glyphList)) {
          result = true;
        }
      }
    }
    glyphList.start = startIndex;
    glyphList.end = endIndex;
    return result;
  }

  // ----- helpers ----------------------------------------------------------

  static bool _replaceGlyphs(
    List<Object?>? lookupTables,
    OtfGlyphInfoList glyphList,
  ) {
    if (lookupTables == null) {
      return false;
    }
    bool result = false;
    for (final Object? t in lookupTables) {
      if (t is LookupTable && t.replaceGlyphs(glyphList)) {
        result = true;
      }
    }
    return result;
  }

  static bool _replaceGlyphsOne(
    List<Object?>? lookupTables,
    OtfGlyphInfoList glyphList,
  ) {
    if (lookupTables == null) {
      return false;
    }
    bool result = false;
    for (final Object? t in lookupTables) {
      if (t is LookupTable && t.replaceGlyph(glyphList)) {
        result = true;
      }
    }
    return result;
  }

  static bool _replaceGlyphsFeature(
    ScriptFeature sf,
    OtfGlyphInfoList gList,
    List<Object?>? lookupTables,
  ) {
    if (lookupTables == null) {
      return false;
    }
    bool result = false;
    for (final Object? t in lookupTables) {
      if (t == null) {
        continue;
      }
      if (t is! LookupTable) {
        continue;
      }
      final LookupTable lt = t;
      if (sf.isComplete) {
        if (lt.replaceGlyphs(gList)) {
          result = true;
        }
      } else {
        final int start = gList.start;
        int end = gList.end;
        int index = gList.start;
        gList.end = end;
        while (index < end) {
          while (index < end && ((gList[index].mask & sf.mask) == 0)) {
            index++;
          }
          if (index < end) {
            int idx = index + 1;
            while (idx < end && ((gList[idx].mask & sf.mask) != 0)) {
              idx++;
            }
            gList.start = index;
            gList.end = idx;
            if (lt.replaceGlyphs(gList)) {
              result = true;
            }
            end += gList.end - idx;
            index = gList.end;
            gList.start = start;
            gList.end = end;
          }
        }
      }
    }
    return result;
  }

  static List<ScriptFeature> _getScriptFeatures(int type) {
    final List<ScriptFeature> sf = <ScriptFeature>[];
    switch (type) {
      case 1:
        sf.add(ScriptFeature(FeatureTags.nuktaForms, true, 1 << 0));
        sf.add(ScriptFeature(FeatureTags.akhands, true, 1 << 1));
        sf.add(ScriptFeature(FeatureTags.rephForm, false, 1 << 2));
        sf.add(ScriptFeature(FeatureTags.rakarForms, true, 1 << 3));
        sf.add(ScriptFeature(FeatureTags.prebaseForms, false, 1 << 4));
        sf.add(ScriptFeature(FeatureTags.belowBaseForms, false, 1 << 5));
        sf.add(ScriptFeature(FeatureTags.aboveBaseForms, false, 1 << 6));
        sf.add(ScriptFeature(FeatureTags.halfForms, false, 1 << 7));
        sf.add(ScriptFeature(FeatureTags.postbaseForms, false, 1 << 8));
        sf.add(ScriptFeature(FeatureTags.vattuVariants, true, 1 << 9));
        sf.add(ScriptFeature(FeatureTags.conjuncts, true, 1 << 10));
        sf.add(ScriptFeature(FeatureTags.conjunctformafterro, false, 1 << 11));
        break;
      case 2:
        sf.add(ScriptFeature(FeatureTags.initialForms, false, 1 << 12));
        sf.add(ScriptFeature(FeatureTags.prebaseSubstitutions, true, 1 << 13));
        sf.add(
          ScriptFeature(FeatureTags.aboveBaseSubstitutions, true, 1 << 14),
        );
        sf.add(
          ScriptFeature(FeatureTags.belowBaseSubstitutions, true, 1 << 15),
        );
        sf.add(ScriptFeature(FeatureTags.postbaseSubstitutions, true, 1 << 16));
        sf.add(ScriptFeature(FeatureTags.halantForms, true, 1 << 17));
        break;
      case 3:
        sf.add(ScriptFeature(FeatureTags.distances, true, 1 << 18));
        sf.add(
          ScriptFeature(FeatureTags.aboveBaseMarkPositioning, true, 1 << 19),
        );
        sf.add(
          ScriptFeature(FeatureTags.belowBaseMarkPositioning, true, 1 << 20),
        );
        break;
    }
    return sf;
  }

  void _applyScriptFeatures(
    List<ScriptFeature> features,
    IndicGlyphInfoList info,
    Map<String, List<Object?>> lookupTables,
  ) {
    for (final ScriptFeature f in features) {
      final List<Object?>? table = lookupTables[f.name];
      _replaceGlyphsFeature(f, info, table);
    }
  }

  IndicGlyphInfoList _applyScriptFeaturesSelection(
    IndicGlyphInfoList info,
    List<ScriptFeature> featureList,
    Map<String, List<Object?>> lookupTables,
  ) {
    final List<IndicGlyphItem> queue = <IndicGlyphItem>[];
    final List<IndicGlyphItem> outcomes = <IndicGlyphItem>[];
    queue.add(IndicGlyphItem(info, 0));
    IndicGlyphItem? best;
    while (queue.isNotEmpty) {
      final IndicGlyphItem head = queue.removeAt(0);
      bool flag = false;
      for (final ScriptFeature sf in featureList) {
        final OtfGlyphInfoList sub = head.glyphList.subSet(
          head.glyphList.start,
          head.glyphList.end,
        );
        final IndicGlyphInfoList indicSub = sub is IndicGlyphInfoList
            ? sub
            : IndicGlyphInfoList(sub, sub.start, sub.end, null);
        indicSub.glyphInfoStart = head.glyphList.glyphInfoStart;
        indicSub.glyphInfoEnd = head.glyphList.glyphInfoEnd;
        final List<Object?>? table = lookupTables[sf.name];
        if (_replaceGlyphsFeature(sf, indicSub, table)) {
          flag = true;
          final IndicGlyphItem item = IndicGlyphItem(
            indicSub,
            head.position + 1,
          );
          if (!outcomes.contains(item)) {
            outcomes.add(item);
            if (!queue.contains(item)) {
              queue.add(item);
            }
          }
        }
      }
      if (!flag &&
          (best == null ||
              best.position < head.position ||
              (best.position == head.position &&
                  best.glyphList.glyphs.length >
                      head.glyphList.glyphs.length))) {
        best = head;
      }
    }
    return best?.glyphList ?? info;
  }

  Map<String, List<Object?>> _getLookupTables(
    UnicodeTrueTypeFont font,
    Object? gsubTable,
    String otfScriptTag,
    dynamic languageRecord,
  ) {
    final Map<String, List<Object?>> lookupTables = <String, List<Object?>>{};
    final List<int>? features = _listFromDynamic(() => languageRecord?.records);
    if (features != null) {
      for (final int idx in features) {
        final dynamic record = _otFeatureRecord(gsubTable, idx);
        if (record == null) {
          continue;
        }
        final String? tag = record.tag as String?;
        if (tag == null) {
          continue;
        }
        final List<Object?>? lookups = _extractLookups(gsubTable, record);
        if (lookups != null) {
          lookupTables[tag] = lookups;
        }
      }
    }
    final dynamic gposTable = _getFontTable(font, 'GPOS');
    if (gposTable != null) {
      final dynamic gposRec = gposTable.languageRecord(otfScriptTag);
      final List<int>? gposFeatures = _listFromDynamic(() => gposRec?.records);
      if (gposFeatures != null) {
        for (final int idx in gposFeatures) {
          final dynamic record = _otFeatureRecord(gposTable, idx);
          if (record == null) {
            continue;
          }
          final String? tag = record.tag as String?;
          if (tag == null) {
            continue;
          }
          final List<Object?>? lookups = _extractLookups(gposTable, record);
          if (lookups != null) {
            lookupTables[tag] = lookups;
          }
        }
      }
    }
    return lookupTables;
  }

  dynamic _otFeatureRecord(dynamic table, int idx) {
    try {
      final dynamic feature = table.otFeature;
      if (feature == null) {
        return null;
      }
      final dynamic records = feature.records;
      if (records is List && idx >= 0 && idx < records.length) {
        return records[idx];
      }
    } catch (_) {}
    return null;
  }

  List<Object?>? _extractLookups(dynamic table, dynamic record) {
    try {
      final dynamic lk = table.getLookups(<dynamic>[record]);
      if (lk is List) {
        return List<Object?>.from(lk);
      }
    } catch (_) {}
    return null;
  }

  List<int>? _listFromDynamic(dynamic Function() getter) {
    try {
      final dynamic source = getter();
      if (source == null) {
        return null;
      }
      if (source is List) {
        return List<int>.from(source.cast<int>());
      }
    } catch (_) {}
    return null;
  }

  List<IndicGlyphInfoList> _getIndicCharacterGroup(OtfGlyphInfoList glyphList) {
    final IndicCharacterClassifier classifier = IndicCharacterClassifier();
    final String value = classifier.getClustersPattern(glyphList);
    final RegExp regex = RegExp(classifier.pattern);
    final List<IndicGlyphInfoList> indicGlyphList = <IndicGlyphInfoList>[];
    final String prefixed = '\u0058$value';
    for (final RegExpMatch match in regex.allMatches(prefixed)) {
      final String? builder = _extractString(
        glyphList,
        match.start - 1,
        match.end - 1,
      );
      indicGlyphList.add(
        IndicGlyphInfoList(
          glyphList,
          glyphList.start + match.start - 1,
          glyphList.start + (match.end) - 1,
          builder,
        ),
      );
    }
    return indicGlyphList;
  }

  String? _extractString(OtfGlyphInfoList glyphList, int from, int to) {
    final StringBuffer builder = StringBuffer();
    int num = from;
    while (num < to) {
      if (num < 0 || num >= glyphList.glyphs.length) {
        return null;
      }
      final OtfGlyphInfo glyph = glyphList.glyphs[num];
      if (glyph.charCode > -1) {
        builder.write(_runeToString(glyph.charCode));
      } else {
        return null;
      }
      num++;
    }
    return builder.toString();
  }

  void _normalizeGlyphList(UnicodeTrueTypeFont font, OtfGlyphInfoList gList) {
    for (int i = gList.start; i < gList.end; i++) {
      final OtfGlyphInfo g = gList.glyphs[i];
      String? text;
      if (g.charCode > -1) {
        text = _runeToString(g.charCode);
      } else if (g.characters != null) {
        text = g.characters!.join();
      }
      if (text != null) {
        final String normalizedText = normalizeTamilUnicode(text);
        if (text != normalizedText) {
          gList.index = i;
          final List<int> codePoints = normalizedText.runes.toList();
          final List<int> glyphIndexes = List<int>.filled(codePoints.length, 0);
          for (int j = 0; j < codePoints.length; j++) {
            final glyph = font.reader.getGlyph(charCode: codePoints[j]);
            if (glyph == null) {
              throw StateError(
                'Unable to resolve normalized code point '
                'U+${codePoints[j].toRadixString(16).toUpperCase()} in font.',
              );
            }
            glyphIndexes[j] = glyph.index;
          }
          gList.combineAlternateGlyphsFromIndexes(
            null,
            glyphIndexes,
            characterCodes: codePoints,
          );
        }
      }
    }
  }

  String _runeToString(int cp) {
    if (cp < 0x10000) {
      return String.fromCharCode(cp);
    }
    final int hi = ((cp - 0x10000) >> 10) + 0xD800;
    final int lo = ((cp - 0x10000) & 0x3FF) + 0xDC00;
    return String.fromCharCodes(<int>[hi, lo]);
  }

  IndicScript _getIndicScript(int script) {
    final IndicScript iScript = IndicScript();
    switch (script) {
      case ScriptTags.devanagari:
        iScript.oldVersion = true;
        iScript.initialChar = 2381;
        iScript.position = 2;
        iScript.rephPosition = 10;
        iScript.rephMode = 0;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
      case ScriptTags.bengali:
        iScript.oldVersion = true;
        iScript.initialChar = 2509;
        iScript.position = 2;
        iScript.rephPosition = 9;
        iScript.rephMode = 0;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
      case ScriptTags.gurmukhi:
        iScript.oldVersion = true;
        iScript.initialChar = 2637;
        iScript.position = 2;
        iScript.rephPosition = 7;
        iScript.rephMode = 0;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
      case ScriptTags.gujarati:
        iScript.oldVersion = true;
        iScript.initialChar = 2765;
        iScript.position = 2;
        iScript.rephPosition = 10;
        iScript.rephMode = 0;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
      case ScriptTags.oriya:
        iScript.oldVersion = true;
        iScript.initialChar = 2893;
        iScript.position = 2;
        iScript.rephPosition = 5;
        iScript.rephMode = 0;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
      case ScriptTags.tamil:
        iScript.oldVersion = true;
        iScript.initialChar = 3021;
        iScript.position = 2;
        iScript.rephPosition = 12;
        iScript.rephMode = 0;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
      case ScriptTags.telugu:
        iScript.oldVersion = true;
        iScript.initialChar = 3149;
        iScript.position = 2;
        iScript.rephPosition = 12;
        iScript.rephMode = 1;
        iScript.blwfMode = 1;
        iScript.length = 2;
        break;
      case ScriptTags.kannada:
        iScript.oldVersion = true;
        iScript.initialChar = 3277;
        iScript.position = 2;
        iScript.rephPosition = 12;
        iScript.rephMode = 0;
        iScript.blwfMode = 1;
        iScript.length = 2;
        break;
      case ScriptTags.malayalam:
        iScript.oldVersion = true;
        iScript.initialChar = 3405;
        iScript.position = 2;
        iScript.rephPosition = 5;
        iScript.rephMode = 3;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
      case ScriptTags.khmer:
        iScript.oldVersion = true;
        iScript.initialChar = 6098;
        iScript.position = 0;
        iScript.rephPosition = 1;
        iScript.rephMode = 2;
        iScript.blwfMode = 0;
        iScript.length = 2;
        break;
    }
    return iScript;
  }

  // ----- Arabic shaping helpers -------------------------------------------

  List<int> _breakArabicLineIntoWords(
    OtfGlyphInfoList glyphList,
    dynamic gDEFTable,
  ) {
    final List<int> wordlist = <int>[];
    bool isMark = false;
    const int hyphen = 0x0640;
    bool isMark1 = false;
    for (int i = 0; i < glyphList.glyphs.length; i++) {
      final OtfGlyphInfo glyph = glyphList.glyphs[i];
      final bool isMark2 = _gdefIsMark(gDEFTable, glyph.index);
      final bool isMark3 =
          i + 1 < glyphList.end &&
          _gdefIsMark(gDEFTable, glyphList.glyphs[i + 1].index);
      final String? firstChar =
          glyph.characters != null && glyph.characters!.isNotEmpty
          ? glyph.characters!.first
          : null;
      final bool isMark4 =
          (firstChar != null &&
              _languageUtil.getLanguage(firstChar) == ScriptTags.arabic) ||
          isMark2 ||
          glyph.charCode == hyphen;
      if (isMark) {
        final bool isMedial = !isMark2 && !_isMedialLetter(glyph);
        if ((!isMark3 && (isMedial || isMark1)) || !isMark4) {
          if (!isMark4) {
            wordlist.add(i);
          } else {
            wordlist.add(i + 1);
          }
          isMark = false;
          isMark1 = false;
        } else if (!isMark1) {
          isMark1 = isMedial;
        }
      } else if (isMark4 && _isMedialLetter(glyph)) {
        wordlist.add(i);
        isMark = true;
      }
    }
    if (wordlist.length % 2 != 0) {
      wordlist.add(glyphList.glyphs.length);
    }
    return wordlist;
  }

  bool _gdefIsMark(dynamic gdefTable, int glyphIndex) {
    if (gdefTable == null) {
      return false;
    }
    try {
      return gdefTable.isMark(glyphIndex) as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  bool _isMedialLetter(OtfGlyphInfo glyph) {
    String text;
    if (glyph.characters != null && glyph.characters!.isNotEmpty) {
      text = glyph.characters!.join();
    } else if (glyph.charCode > -1) {
      text = _runeToString(glyph.charCode);
    } else {
      text = '';
    }
    for (int i = 0; i < text.length; i++) {
      if (_arabicIsolatedCode.contains(text.codeUnitAt(i))) {
        return false;
      }
    }
    return true;
  }

  bool _doInitMediFinaShaping(
    OtfGlyphInfoList glyphLine,
    List<Object?>? initial,
    List<Object?>? medial,
    List<Object?>? terminal,
    List<int> words,
  ) {
    if (initial == null || medial == null || terminal == null) {
      return false;
    }
    bool result = false;
    for (int i = 0; i < words.length; i += 2) {
      final int count = words[i];
      final int num = words[i + 1];
      final List<int> glyphList = <int>[];
      for (int j = count; j < num; j++) {
        if (!glyphLine.glyphs[j].unsupportedGlyph) {
          glyphList.add(j);
        }
      }
      if (glyphList.length > 1) {
        glyphLine.index = glyphList[0];
        if (_replaceGlyphsOne(initial, glyphLine)) {
          result = true;
        }
      }
      for (int index = 1; index < glyphList.length - 1; index++) {
        glyphLine.index = glyphList[index];
        if (_replaceGlyphsOne(medial, glyphLine)) {
          result = true;
        }
      }
      if (glyphList.length > 1) {
        glyphLine.index = glyphList[glyphList.length - 1];
        if (_replaceGlyphsOne(terminal, glyphLine)) {
          result = true;
        }
      }
    }
    return result;
  }

  bool _doLigatureFeature(OtfGlyphInfoList glyphLine, List<Object?>? ligature) {
    if (glyphLine.glyphs.isEmpty || ligature == null) {
      return false;
    }
    bool result = false;
    for (final Object? current in ligature) {
      if (current is LookupTable && current.replaceGlyphs(glyphLine)) {
        result = true;
      }
    }
    return result;
  }
}
