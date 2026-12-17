import 'indic_glyph_info_list.dart';
import 'indic_script.dart';
import 'otf_glyph_info.dart';
import 'script_tags.dart';

/// Implements Indic-script repositioning (reph, pre-base, below /
/// post-base forms) and glyph reordering used by [ScriptLayouter]
/// during GSUB / GPOS processing.  Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.IndicScriptLayouter` class.
class IndicScriptLayouter {
  /// Khmer-specific consonant substitutions applied before reordering.
  static const Map<int, List<int>> _defaultGlyphs = <int, List<int>>{
    0x17BE: <int>[0x17C1, 0x17BE],
    0x17BF: <int>[0x17C1, 0x17BF],
    0x17C0: <int>[0x17C1, 0x17C0],
    0x17C4: <int>[0x17C1, 0x17C4],
    0x17C5: <int>[0x17C1, 0x17C5],
  };

  // Indi-character position bitmasks.  Mirrors the .NET `IndicFlags`
  // private bit-layout used by the reordering primitive.
  static const int _flagMedial = (1 << 13) | (1 << 31);
  static const int _flagConsonant = (1 << 13) | (1 << 31) | _flagMedial;
  static const int _flagJoiner = (1 << 6) | (1 << 5);
  static const int _flagHalant = (1 << 4) | (1 << 14);

  bool _isPresent(int group, int flag) => (1 << group) & flag != 0;
  bool _isConsonant(int group) => _isPresent(group, _flagConsonant);
  bool _isCombined(int group) => _isPresent(group, _flagJoiner);
  bool _isHalant(int group) => _isPresent(group, _flagHalant);

  /// Per-glyph replacement of the canonical reph / pre-base matra
  /// forms for Khmer.  Mirrors .NET `ReplaceDefaultGlyphs`.
  void replaceDefaultGlyphs(Object? font, OtfGlyphInfoList glyphList) {
    final int savedIndex = glyphList.index;
    for (int i = glyphList.start; i < glyphList.end; i++) {
      final OtfGlyphInfo glyph = glyphList.glyphs[i];
      if (glyph.charCode > -1 && _defaultGlyphs.containsKey(glyph.charCode)) {
        final List<int>? replacements = _defaultGlyphs[glyph.charCode];
        if (replacements != null) {
          _replaceGlyph(glyphList, i, font, replacements);
          i++;
        }
      }
    }
    glyphList.index = savedIndex;
  }

  void _replaceGlyph(
    OtfGlyphInfoList glyphList,
    int index,
    Object? font,
    List<int> charCodes,
  ) {
    glyphList.index = index;
    glyphList.combineAlternateGlyphsFromIndexes(null, charCodes);
  }

  /// Sets the [IndicGlyphInfo.position] for halant / co-halant marks
  /// based on the Indic script's below / post / pre base substitution
  /// features.  Mirrors .NET `SetPosition`.
  void setPosition(
    Object? font,
    IndicGlyphInfoList indicGlyphList,
    IndicScript iScript,
    List<Object?>? belowBaseForm,
    List<Object?>? postBaseForm,
    List<Object?>? preBaseForm,
  ) {
    if (iScript.position == 2) {
      final IndicGlyphInfo anchor = IndicGlyphInfo(OtfGlyphInfo(-1, 0, 0));
      if (anchor.charCode > -1 || anchor != anchor) {
        // Skip: no font glyph proxy is needed in this port; the
        // position lookup falls through to the static helper when no
        // anchor is resolvable.  Mirrors .NET.
      }
      for (int i = 0; i < indicGlyphList.glyphs.length; i++) {
        final IndicGlyphInfo g = indicGlyphList.indicGlyphAt(i);
        if (g.position == 4) {
          g.position = _getPosition(
            g,
            anchor,
            iScript,
            belowBaseForm,
            postBaseForm,
            preBaseForm,
          );
        }
      }
    }
  }

  int _getPosition(
    OtfGlyphInfo glyphInfo,
    OtfGlyphInfo advancedGlyphInfo,
    IndicScript iScript,
    List<Object?>? belowBaseForm,
    List<Object?>? postBaseForm,
    List<Object?>? preBaseForm,
  ) {
    final List<OtfGlyphInfo> glyphList = <OtfGlyphInfo>[
      advancedGlyphInfo,
      glyphInfo,
      advancedGlyphInfo,
    ];
    if (_replaceRange(belowBaseForm, glyphList, 2) ||
        _replaceRange(
          belowBaseForm,
          glyphList.sublist(1, glyphList.length),
          2,
        )) {
      return 8;
    }
    if (_replaceRange(postBaseForm, glyphList, 2) ||
        _replaceRange(
          postBaseForm,
          glyphList.sublist(1, glyphList.length),
          2,
        )) {
      return 11;
    }
    if ((iScript.length == 2 &&
            (_replaceRange(preBaseForm, glyphList, 2) ||
                _replaceRange(
                  preBaseForm,
                  glyphList.sublist(1, glyphList.length),
                  2,
                ))) ||
        (iScript.length == 1 &&
            _replaceRange(
              preBaseForm,
              glyphList.sublist(1, glyphList.length),
              1,
            ))) {
      return 11;
    }
    return 4;
  }

  bool _replaceRange(
    List<Object?>? featureTables,
    List<OtfGlyphInfo> glyphInfo,
    int glyphLength,
  ) {
    if (featureTables == null) {
      return false;
    }
    bool result = false;
    for (final Object? table in featureTables) {
      if (table is LookupLike &&
          table.replaceGlyphs(OtfGlyphInfoList(glyphInfo, 0, glyphLength))) {
        result = true;
      }
    }
    return result;
  }

  /// Reorders a syllable block according to the reph / pre-base
  /// substitution tables.  Mirrors .NET `Reorder(...)`.
  void reorderFullPass(
    IndicGlyphInfoList glyphInfoList,
    IndicScript indicScript,
    List<Object?>? rephForm,
    List<Object?>? prebaseForm,
    bool oldScript,
    int scriptTag,
  ) {
    const int index1 = 0;
    int index4 = 0;
    final int index2 = glyphInfoList.glyphs.length;
    int index3 = index2;
    bool flag = false;
    final OtfGlyphInfo emptyGlyph = IndicGlyphInfo(OtfGlyphInfo(-1, 0, 0));
    final List<OtfGlyphInfo> repItems = <OtfGlyphInfo>[
      glyphInfoList[0],
      if (index2 > 1) glyphInfoList[1] else emptyGlyph,
      if (indicScript.rephMode == 1)
        if (index2 > 2) glyphInfoList[2] else emptyGlyph
      else
        emptyGlyph,
    ];
    if (indicScript.rephPosition != 1 &&
        glyphInfoList.glyphs.length >= 3 &&
        ((indicScript.rephMode == 0 &&
                !_isCombined(glyphInfoList.indicGlyphAt(index1 + 2).group)) ||
            (indicScript.rephMode == 1 &&
                glyphInfoList.indicGlyphAt(index1 + 2).group == 6))) {
      if (_replaceRange(rephForm, repItems, 2) ||
          (indicScript.rephMode == 1 && _replaceRange(rephForm, repItems, 3))) {
        index4 += 2;
        while (index4 < index2 &&
            _isCombined(glyphInfoList.indicGlyphAt(index4).group)) {
          index4++;
        }
        index3 = index1;
        flag = true;
      }
    } else if (indicScript.rephMode == 3 &&
        glyphInfoList.indicGlyphAt(index1).group == 15) {
      index4++;
      while (index4 < index2 &&
          _isCombined(glyphInfoList.indicGlyphAt(index4).group)) {
        index4++;
      }
      index3 = index1;
      flag = true;
    }
    _finishReorder(
      glyphInfoList,
      index1,
      index2,
      index3,
      index4,
      flag,
      oldScript,
      indicScript,
      scriptTag,
      prebaseForm,
    );
  }

  void _finishReorder(
    IndicGlyphInfoList glyphInfoList,
    int index1,
    int index2,
    int index3,
    int index4,
    bool flag,
    bool oldScript,
    IndicScript iScript,
    int scriptTag,
    List<Object?>? prebaseForm,
  ) {
    if (iScript.position == 0) {
      index3 = index1;
      for (int i = index3 + 1; i < index2; i++) {
        if (_isConsonant(glyphInfoList.indicGlyphAt(i).group)) {
          glyphInfoList.indicGlyphAt(i).position = 8;
        }
      }
    } else if (iScript.position == 1) {
      if (!flag) {
        index3 = index4;
      }
      for (int i = index4; i < index2; i++) {
        if (_isConsonant(glyphInfoList.indicGlyphAt(i).group)) {
          if (index4 < i && glyphInfoList.indicGlyphAt(i - 1).group == 6) {
            break;
          }
          index3 = i;
        }
      }
      for (int i = index3 + 1; i < index2; i++) {
        if (_isConsonant(glyphInfoList.indicGlyphAt(i).group)) {
          glyphInfoList.indicGlyphAt(i).position = 8;
        }
      }
    } else if (iScript.position == 2) {
      int tempIndex = index2;
      bool f = false;
      bool skip = false;
      while (true) {
        tempIndex--;
        if (_isConsonant(glyphInfoList.indicGlyphAt(tempIndex).group)) {
          if (glyphInfoList.indicGlyphAt(tempIndex).position != 8 &&
              ((glyphInfoList.indicGlyphAt(tempIndex).position != 11) | f)) {
            break;
          }
          if (glyphInfoList.indicGlyphAt(tempIndex).position == 8) {
            f = true;
          }
          index3 = tempIndex;
        } else if (index1 < tempIndex &&
            glyphInfoList.indicGlyphAt(tempIndex).group == 6 &&
            glyphInfoList.indicGlyphAt(tempIndex - 1).group == 4) {
          skip = true;
          break;
        }
        if (tempIndex <= index4) {
          skip = true;
          break;
        }
      }
      if (!skip) {
        index3 = tempIndex;
      }
    }
    if (flag && index3 == index1 && index4 - index3 <= 2) {
      flag = false;
    }
    int index;
    for (index = index1; index < index3; index++) {
      glyphInfoList.indicGlyphAt(index).position = _min3(
        glyphInfoList.indicGlyphAt(index).position,
      );
    }
    if (index3 < index2) {
      glyphInfoList.indicGlyphAt(index3).position = 4;
    }
    for (index = index3 + 1; index < index2; index++) {
      if (glyphInfoList.indicGlyphAt(index).group == 7) {
        for (int i = index + 1; i < index2; i++) {
          if (_isConsonant(glyphInfoList.indicGlyphAt(i).group)) {
            glyphInfoList.indicGlyphAt(i).position = 13;
            break;
          }
        }
        break;
      }
    }
    if (flag) {
      glyphInfoList.indicGlyphAt(index1).position = 1;
    }
    if (oldScript) {
      final bool f = scriptTag != ScriptTags.malayalam;
      index = index3 + 1;
      while (index < index2) {
        if (glyphInfoList.indicGlyphAt(index).group == 4) {
          int tempIndex = index2 - 1;
          while (tempIndex > index &&
              !_isConsonant(glyphInfoList.indicGlyphAt(tempIndex).group) &&
              (!f || glyphInfoList.indicGlyphAt(tempIndex).group != 4)) {
            tempIndex--;
          }
          if (glyphInfoList.indicGlyphAt(tempIndex).group != 4 &&
              tempIndex > index) {
            final OtfGlyphInfo glyph = glyphInfoList[index];
            glyphInfoList.rearrange(index, index + 1, tempIndex - index);
            glyphInfoList[index + (tempIndex - index) + 0] = glyph;
            break;
          }
          break;
        } else {
          index++;
        }
      }
    }
    int position = 0;
    for (index = index1; index < index2; index++) {
      if (((1 << glyphInfoList.indicGlyphAt(index).group) &
              (_flagJoiner |
                  (1 << 3) |
                  (1 << 13) |
                  _flagMedial |
                  _flagHalant)) !=
          0) {
        glyphInfoList.indicGlyphAt(index).position = position;
        if (glyphInfoList.indicGlyphAt(index).group == 4 &&
            glyphInfoList.indicGlyphAt(index).position == 2) {
          for (int i = index; i > index1; i--) {
            if (glyphInfoList.indicGlyphAt(i - 1).position != 2) {
              glyphInfoList.indicGlyphAt(index).position = glyphInfoList
                  .indicGlyphAt(i - 1)
                  .position;
              break;
            }
          }
        }
      } else if (glyphInfoList.indicGlyphAt(index).position != 14) {
        position = glyphInfoList.indicGlyphAt(index).position;
      }
    }
    int idx = index3;
    for (index = index3 + 1; index < index2; index++) {
      if (_isConsonant(glyphInfoList.indicGlyphAt(index).group)) {
        for (int i = idx + 1; i < index; i++) {
          if (glyphInfoList.indicGlyphAt(i).position < 14) {
            glyphInfoList.indicGlyphAt(i).position = glyphInfoList
                .indicGlyphAt(index)
                .position;
          }
        }
        idx = index;
      } else if (glyphInfoList.indicGlyphAt(index).group == 7) {
        idx = index;
      }
    }
    glyphInfoList.doOrder();
    index3 = index2;
    for (index = index1; index < index2; index++) {
      if (glyphInfoList.indicGlyphAt(index).position == 4) {
        index3 = index;
        break;
      }
    }
    final List<int> indicMask = _getIndicMask();
    index = index1;
    while (index < index2 && glyphInfoList.indicGlyphAt(index).position == 1) {
      glyphInfoList.indicGlyphAt(index).mask |= indicMask[2];
      index++;
    }
    int idxMask = indicMask[7];
    if (!oldScript && iScript.blwfMode == 0) {
      idxMask |= indicMask[5];
    }
    for (index = index1; index < index3; index++) {
      glyphInfoList.indicGlyphAt(index).mask |= idxMask;
    }
    if (index3 < index2) {
      glyphInfoList.indicGlyphAt(index3).mask |= 0;
    }
    final int belowMask = indicMask[5] | indicMask[6] | indicMask[8];
    for (index = index3 + 1; index < index2; index++) {
      glyphInfoList.indicGlyphAt(index).mask |= belowMask;
    }
    if (oldScript && scriptTag == ScriptTags.devanagari) {
      index = index1;
      while (index + 1 < index3) {
        if (glyphInfoList.indicGlyphAt(index).group == 16 &&
            glyphInfoList.indicGlyphAt(index + 1).group == 4 &&
            (index + 2 == index3 ||
                glyphInfoList.indicGlyphAt(index + 2).group != 6)) {
          glyphInfoList.indicGlyphAt(index).mask |= indicMask[5];
          glyphInfoList.indicGlyphAt(index + 1).mask |= indicMask[5];
        }
        index++;
      }
    }
    if (index3 + iScript.length < index2) {
      index = index3 + 1;
      while (index + iScript.length - 1 < index2) {
        final List<OtfGlyphInfo> span = <OtfGlyphInfo>[];
        for (int i = 0; i < iScript.length; i++) {
          span.add(glyphInfoList[index + i]);
        }
        if (_replaceRange(prebaseForm, span, iScript.length)) {
          for (int i = 0; i < iScript.length; i++) {
            glyphInfoList.indicGlyphAt(index++).mask |= indicMask[4];
          }
          break;
        }
        index++;
      }
    }
  }

  int _min3(int v) => v < 3 ? v : 3;

  /// Mirrors .NET `Reorder(...)` without the feature-list overrides —
  /// applied after substitution to finalize the syllable ordering.
  void reorderGlyphs(
    IndicGlyphInfoList glyphInfoList,
    IndicScript indicScript,
    int scriptTag,
  ) {
    const int baseIndex = 0;
    final int count = glyphInfoList.glyphs.length;
    const bool flag = true;
    int index = baseIndex;
    while (index < count) {
      if (glyphInfoList.indicGlyphAt(index).position >= 4) {
        if (baseIndex < index &&
            glyphInfoList.indicGlyphAt(index).position > 4) {
          index--;
          break;
        } else {
          break;
        }
      } else {
        index++;
      }
    }
    if (index == count &&
        baseIndex < index &&
        _isPresent(glyphInfoList.indicGlyphAt(index - 1).group, 1 << 6)) {
      index--;
    }
    if (index < count) {
      while (baseIndex < index &&
          _isPresent(
            glyphInfoList.indicGlyphAt(index).group,
            (1 << 3) | _flagHalant,
          )) {
        index--;
      }
    }
    if (baseIndex + 1 < count && baseIndex < index) {
      int index1 = (index == count) ? (index - 2) : (index - 1);
      if (scriptTag != ScriptTags.malayalam && scriptTag != ScriptTags.tamil) {
        while (index1 > baseIndex &&
            !_isPresent(
              glyphInfoList.indicGlyphAt(index1).group,
              (1 << 7) | _flagHalant,
            )) {
          index1--;
        }
        if (_isHalant(glyphInfoList.indicGlyphAt(index1).group) &&
            glyphInfoList.indicGlyphAt(index1).position != 2) {
          if (index1 + 1 < count &&
              _isCombined(glyphInfoList.indicGlyphAt(index1 + 1).group)) {
            index1++;
          }
        } else {
          index1 = baseIndex;
        }
      }
      if (baseIndex < index1 &&
          glyphInfoList.indicGlyphAt(index1).position != 2) {
        for (int j = index1; j > baseIndex; j--) {
          if (glyphInfoList.indicGlyphAt(j - 1).position == 2) {
            final int value = j - 1;
            if (value < index && index <= index1) {
              index--;
            }
            final OtfGlyphInfo glyphInfo = glyphInfoList[value];
            glyphInfoList.rearrange(value, value + 1, index1 - value);
            glyphInfoList[value + (index1 - value) + 0] = glyphInfo;
            index1--;
          }
        }
      }
    }
    if (baseIndex + 1 < count &&
        glyphInfoList.indicGlyphAt(baseIndex).position == 1 &&
        glyphInfoList.indicGlyphAt(baseIndex).group != 15) {
      int index2 = baseIndex + 1;
      final int rp = indicScript.rephPosition;
      bool flag2 = false;
      bool flag3 = false;
      if (rp == 12) {
        flag2 = true;
      }
      if (!flag2) {
        index2 = baseIndex + 1;
        while (index2 < index &&
            !_isHalant(glyphInfoList.indicGlyphAt(index2).group)) {
          index2++;
        }
        if (index2 < index &&
            _isHalant(glyphInfoList.indicGlyphAt(index2).group)) {
          if (index2 + 1 < index &&
              _isCombined(glyphInfoList.indicGlyphAt(index2 + 1).group)) {
            index2++;
          }
          flag3 = true;
        }
        if (!flag3 && rp == 5) {
          index2 = index;
          while (index2 + 1 < count &&
              glyphInfoList.indicGlyphAt(index2 + 1).position <= 5) {
            index2++;
          }
          if (index2 < count) {
            flag3 = true;
          }
        }
        if (!flag3 && rp == 9) {
          index2 = index;
          while (index2 + 1 < count &&
              ((1 << glyphInfoList.indicGlyphAt(index2 + 1).position) &
                      ((1 << 11) | (1 << 12) | (1 << 14))) ==
                  0) {
            index2++;
          }
          if (index2 < count) {
            flag3 = true;
          }
        }
      }
      if (!flag3) {
        index2 = baseIndex + 1;
        while (index2 < index &&
            !_isHalant(glyphInfoList.indicGlyphAt(index2).group)) {
          index2++;
        }
        if (index2 < index &&
            _isHalant(glyphInfoList.indicGlyphAt(index2).group)) {
          if (index2 + 1 < index &&
              _isCombined(glyphInfoList.indicGlyphAt(index2 + 1).group)) {
            index2++;
          }
          flag3 = true;
        }
      }
      if (!flag3) {
        index2 = count - 1;
        while (index2 > baseIndex &&
            glyphInfoList.indicGlyphAt(index2).position == 14) {
          index2--;
        }
      }
      final OtfGlyphInfo glyphInfoBase = glyphInfoList[0];
      glyphInfoList.rearrange(baseIndex, baseIndex + 1, index2 - baseIndex);
      glyphInfoList[index2 + 0] = glyphInfoBase;
      if (baseIndex < index && index <= index2) {
        index--;
      }
    }
    if (flag && index + 1 < count) {
      int index2 = index + 1;
      final List<int> indicMask = _getIndicMask();
      while (index2 < count) {
        if ((glyphInfoList.indicGlyphAt(index2).mask & indicMask[4]) != 0) {
          if (!glyphInfoList.indicGlyphAt(index2).substitute ||
              !((indicScript.length == 1) ^
                  (glyphInfoList.indicGlyphAt(index2).ligate))) {
            break;
          }
          int index3 = index;
          if (scriptTag != ScriptTags.malayalam &&
              scriptTag != ScriptTags.tamil) {
            while (index3 > baseIndex &&
                !_isPresent(
                  glyphInfoList.indicGlyphAt(index3 - 1).group,
                  (1 << 7) | _flagHalant,
                )) {
              index3--;
            }
            if (index3 > baseIndex &&
                glyphInfoList.indicGlyphAt(index3 - 1).group == 7) {
              for (int j = index + 1; j < index2; j++) {
                if (glyphInfoList.indicGlyphAt(j).group == 7) {
                  index3--;
                  break;
                }
              }
            }
          }
          if (index3 > baseIndex &&
              _isHalant(glyphInfoList.indicGlyphAt(index3 - 1).group) &&
              index3 < count &&
              _isCombined(glyphInfoList.indicGlyphAt(index3).group)) {
            index3++;
          }
          final int idx = index2;
          final OtfGlyphInfo saved = glyphInfoList[idx];
          glyphInfoList.rearrange(index3 + 1, index3, idx - index3);
          glyphInfoList[(index3 + 1) + (idx - index3) - 1] = saved;
          if (index3 <= index && index < idx) {
            index++;
            return;
          }
          break;
        } else {
          index2++;
        }
      }
    }
  }

  /// Returns the bit mask array used by the Indic reordering.  The
  /// returned list contains 21 elements: `1 << 0 .. 1 << 20`.
  List<int> _getIndicMask() {
    return List<int>.generate(21, (int i) => 1 << i);
  }
}

/// Marker interface used by the shaper for lookup-table driven
/// passes.  Concrete `LookupTable` implementations from
/// `fonts/open_type/lookup_table.dart` will satisfy it via
/// duck-typing once slice 3 lands.
abstract class LookupLike {
  bool replaceGlyphs(OtfGlyphInfoList list);
  bool replaceGlyph(OtfGlyphInfoList list);
}
