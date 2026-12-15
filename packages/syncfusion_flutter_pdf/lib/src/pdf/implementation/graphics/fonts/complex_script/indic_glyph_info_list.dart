import 'indic_character_classifier.dart';
import 'otf_glyph_info.dart';
import 'script_feature.dart';

// Avoid importing `indic_script.dart` to prevent a cycle with
// `GlyphComparer` until that consumer is wired in.

/// Per-glyph state for an Indic syllable: category (group), position
/// within the syllable, mask bits used by the feature-apply phase,
/// plus the substitute / ligate flags consumed by `Reorder`.
///
/// Mirrors the .NET `IndicGlyphInfo` class.  It is stored back into
/// the parent list as an [OtfGlyphInfo] thanks to the dynamic dispatch
/// used elsewhere in the shaping pipeline.
class IndicGlyphInfo extends OtfGlyphInfo {
  IndicGlyphInfo(
    OtfGlyphInfo glyph, {
    this.group = -1,
    this.position = -1,
    int mask = 0,
    this.substitute = false,
    this.ligate = false,
  }) : super.fromGlyph(glyph) {
    this.mask = mask; // surface to OtfGlyphInfo.mask
    if (charCode > -1 && group == -1) {
      update();
    }
  }

  /// Codepoints that mark a glyph as belonging to the Indic consonant
  /// class on the U+0900..U+17FF plane.
  static const List<int> _initialChars = <int>[
    0x0930, // Ra
    0x09B0, // Bengali Ra
    0x09F0, // Bengali Ra with lower diagonal
    0x0A30, // Gurmukhi Ra
    0x0AB0, // Gujarati Ra
    0x0B30, // Oriya Ra
    0x0BB0, // Tamil Ra
    0x0C30, // Telugu Ra
    0x0CB0, // Kannada Ra
    0x0D30, // Malayalam Ra
    0x0DBB, // Sinhala Repaya
    0x179A, // Khmer Ro
  ];

  int group;
  int position;
  bool substitute;
  bool ligate;

  /// Override of [OtfGlyphInfo.mask] — typed access.
  int get indicMask {
    return mask;
  }

  set indicMask(int value) {
    mask = value;
  }

  /// Re-runs the [IndicCharacterClassifier.getClass] / [getPosition]
  /// routine for the current `charCode`.  Mirrors .NET `Update()`.
  void update() {
    if (charCode <= -1) {
      return;
    }
    final int c = charCode;
    final IndicCharacterClassifier icc = IndicCharacterClassifier();
    final int code = icc.getClass(c);
    int u1 = code & 0x7F;
    int u2 = code >> 8;
    // Hand-picked character groups (mirrors the .NET cascade at the
    // top of `Update()`).
    if (((c >= 2385 && c <= 2386) ||
            (c >= 7376 && c <= 7378) ||
            (c >= 7380 && c <= 7393)) ||
        c == 7412) {
      u1 = 10;
    } else if (c >= 2387 && c <= 2388) {
      u1 = 8;
    } else if ((c >= 2674 && c <= 2675) || (c >= 7413 && c <= 7414)) {
      u1 = 1;
    } else if (c >= 7394 && c <= 7400) {
      u1 = 10;
    } else if (c == 7405) {
      u1 = 10;
    } else if ((c >= 43250 && c <= 43255) ||
        (c >= 7401 && c <= 7404) ||
        (c >= 7406 && c <= 7409)) {
      u1 = 18;
    } else if ((c >= 6093 && c <= 6097) ||
        c == 6091 ||
        c == 6099 ||
        c == 6109) {
      u1 = 7;
      u2 = 6;
    } else if (c == 6086) {
      u1 = 3;
    } else if (c == 6098) {
      u1 = 14;
    } else if (c >= 8208 && c <= 8209) {
      u1 = 11;
    } else if (c == 9676) {
      u1 = 12;
    } else if (c == 43394) {
      u1 = 8;
    } else if (c == 43454) {
      u1 = 31;
    } else if (c == 43453) {
      u1 = 7;
      u2 = 11;
    }
    // Consonant group.
    if ((1 << u1) & (1 << 13) != 0 ||
        (1 << u1) & ((1 << 13) | (1 << 31)) != 0) {
      u2 = 4;
      for (final int ic in _initialChars) {
        if (ic == c) {
          u1 = 16;
          break;
        }
      }
    } else if (u1 == 7) {
      u2 = icc.getPosition(c, u2);
    } else if ((1 << u1) & ((1 << 8) | (1 << 9) | (1 << 10) | (1 << 18)) != 0) {
      u2 = 14;
    }
    if (c == 2817) {
      u2 = 7;
    }
    group = u1;
    position = u2;
  }
}

/// A syllable-bounded view over an [OtfGlyphInfoList].  Mirrors the
/// .NET `IndicGlyphInfoList` class.
class IndicGlyphInfoList extends OtfGlyphInfoList {
  IndicGlyphInfoList(
    OtfGlyphInfoList glyphInfoList,
    int start,
    int end,
    String? text,
  ) : super(glyphInfoList.glyphs, start, end) {
    final List<OtfGlyphInfo> list = <OtfGlyphInfo>[];
    for (int i = start; i < end; i++) {
      final OtfGlyphInfo g = glyphInfoList.glyphs[i];
      list.add(g is IndicGlyphInfo ? g : IndicGlyphInfo(g));
    }
    setGlyphs(list);
    glyphInfoStart = start;
    glyphInfoEnd = end;
    this.text = List<String>.filled(list.length, text ?? '', growable: true);
  }

  int glyphInfoStart = 0;
  int glyphInfoEnd = 0;

  /// Returns the canonical text associated with this syllable block.
  /// Mirrors .NET `GetText()` — returns the first non-empty entry in
  /// the parallel text array.
  @override
  String? getText() {
    if (text.isEmpty) {
      return null;
    }
    for (final String s in text) {
      if (s.isNotEmpty) {
        return s;
      }
    }
    return text.first;
  }

  /// Overridden `[]` accessor that promotes plain [OtfGlyphInfo] to
  /// [IndicGlyphInfo] on demand.  Mirrors .NET
  /// `IndicGlyphInfo[int index]`.
  @override
  OtfGlyphInfo operator [](int index) {
    final OtfGlyphInfo g = glyphs[index];
    if (g is IndicGlyphInfo) {
      return g;
    }
    final IndicGlyphInfo promoted = IndicGlyphInfo(g);
    glyphs[index] = promoted;
    return promoted;
  }

  /// `IndicGlyphInfoList[int]` accessor — promotes plain [OtfGlyphInfo]
  /// entries to [IndicGlyphInfo] on access.  Mirrors the C# indexer's
  /// conversion semantics.
  /// `void operator[]=(int index, OtfGlyphInfo value)` — accept any
  /// [OtfGlyphInfo] for replacement.
  @override
  void operator []=(int index, OtfGlyphInfo value) {
    glyphs[index] = value;
  }

  /// `IndicGlyphInfo[int]` accessor that promotes plain glyphs to
  /// [IndicGlyphInfo] on first access.  Mirrors the C# indexer's
  /// conversion behavior.
  IndicGlyphInfo indicGlyphAt(int index) {
    final OtfGlyphInfo g = glyphs[index];
    if (g is IndicGlyphInfo) {
      return g;
    }
    final IndicGlyphInfo promoted = IndicGlyphInfo(g);
    glyphs[index] = promoted;
    return promoted;
  }

  /// Replaces [glyphs] with the JS-style sorted version.  Mirrors
  /// .NET `DoOrder()` and the private `Order<T>(...)` quicksort.
  void doOrder() {
    _order(glyphs, 0, glyphs.length - 1);
  }

  void _order(List<OtfGlyphInfo> list, int l, int r) {
    if (r > l) {
      final int m = (r + l) >> 1;
      _order(list, l, m);
      _order(list, m + 1, r);
      _merge(list, l, m, r);
    }
  }

  int _compare(OtfGlyphInfo a, OtfGlyphInfo b) {
    int pa = 0;
    int pb = 0;
    if (a is IndicGlyphInfo) {
      pa = a.position;
    }
    if (b is IndicGlyphInfo) {
      pb = b.position;
    }
    if (pa == pb) {
      return 0;
    }
    return pa < pb ? -1 : 1;
  }

  void _merge(List<OtfGlyphInfo> list, int l, int m, int r) {
    final int i1 = m;
    final int i2 = r - l + 1;
    final List<OtfGlyphInfo> temp = <OtfGlyphInfo>[];
    int p = l;
    int q = m + 1;
    while (p <= i1 && q <= r) {
      if (_compare(list[p], list[q]) <= 0) {
        temp.add(list[p++]);
      } else {
        temp.add(list[q++]);
      }
    }
    while (p <= i1) {
      temp.add(list[p++]);
    }
    while (q <= r) {
      temp.add(list[q++]);
    }
    for (int i = i2 - 1; i >= 0; i--) {
      list[r--] = temp[i];
    }
  }
}

/// Convenience wrapper that carries the [ScriptFeature] match data
/// while the applyScriptFeatures_queue walks the search tree.
/// Mirrors the .NET `IndicGlyphItem` private class.
class IndicGlyphItem {
  IndicGlyphItem(this.glyphList, this.position);

  final IndicGlyphInfoList glyphList;
  final int position;
}

/// Length of the canonical glyph block used for script-feature
/// matching.  Mirrors .NET `GetIndicMask()`.
int getIndicMaskValue(int i) => 1 << i;
