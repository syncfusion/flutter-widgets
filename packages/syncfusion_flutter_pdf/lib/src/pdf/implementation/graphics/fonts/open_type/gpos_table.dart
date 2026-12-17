import '../complex_script/otf_glyph_info.dart';
import 'language_record.dart';
import 'lookup_sub_table.dart';

/// Parses the OpenType `GPOS` (Glyph Positioning) table.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OpenType.GPOSTable`.
/// Used by the shapers to compute cursive connections, mark-to-base
/// and mark-to-mark offsets.
class GPOSTable {
  GPOSTable();

  /// All script records keyed by 4-letter OpenType tag.
  Map<String, ScriptRecord> scripts = <String, ScriptRecord>{};

  /// All language records keyed by (script, language) tag.
  Map<String, LanguageRecord> languages = <String, LanguageRecord>{};

  /// Feature records keyed by 4-letter feature tag.
  Map<String, List<int>> features = <String, List<int>>{};

  /// Lookup tables referenced by feature indices.
  List<Object> lookups = <Object>[];

  FeatureList otFeature = FeatureList(<FeatureRecord>[]);

  LanguageRecord? languageRecord(String tag) =>
      scripts[tag]?.defaultLanguageRecord;

  List<Object> getLookups(List<dynamic> featureRecords) {
    final List<Object> result = <Object>[];
    for (final dynamic feature in featureRecords) {
      if (feature is FeatureRecord) {
        for (final int index in feature.lookupIndices) {
          if (index >= 0 && index < lookups.length) {
            result.add(lookups[index]);
          }
        }
      }
    }
    return result;
  }
}

class GposPositioningSubTable extends LookupSubTable {
  GposPositioningSubTable(this.type);

  final int type;
  Map<int, GposValue> singleAdjustments = <int, GposValue>{};
  Map<int, Map<int, GposPairValue>> pairAdjustments =
      <int, Map<int, GposPairValue>>{};
  Map<int, int> firstGlyphClasses = <int, int>{};
  Map<int, int> secondGlyphClasses = <int, int>{};
  List<List<GposPairValue>> classPairAdjustments = <List<GposPairValue>>[];
  Map<int, GposAnchorPair> cursiveAnchors = <int, GposAnchorPair>{};
  Map<int, GposMarkAnchor> markAnchors = <int, GposMarkAnchor>{};
  Map<int, List<GposAnchor?>> baseAnchors = <int, List<GposAnchor?>>{};
  Map<int, List<List<GposAnchor?>>> ligatureAnchors =
      <int, List<List<GposAnchor?>>>{};
  Map<int, List<GposAnchor?>> mark2Anchors = <int, List<GposAnchor?>>{};

  @override
  bool replaceGlyph(Object list) {
    if (list is! OtfGlyphInfoList ||
        list.index < list.start ||
        list.index >= list.end) {
      return false;
    }
    final OtfGlyphInfo glyph = list[list.index];
    if (type == 1) {
      final GposValue? value = singleAdjustments[glyph.index];
      if (value == null) {
        return false;
      }
      value.apply(glyph);
      return true;
    }
    if (type == 2) {
      if (list.index + 1 >= list.end) {
        return false;
      }
      final int secondGlyph = list[list.index + 1].index;
      final GposPairValue? value =
          pairAdjustments[glyph.index]?[secondGlyph] ??
          _getClassPairValue(glyph.index, secondGlyph);
      if (value == null) {
        return false;
      }
      value.first.apply(glyph);
      value.second.apply(list[list.index + 1]);
      return true;
    }
    if (type == 3) {
      if (list.index + 1 >= list.end) {
        return false;
      }
      final GposAnchorPair? current = cursiveAnchors[glyph.index];
      final GposAnchorPair? next = cursiveAnchors[list[list.index + 1].index];
      if (current?.exit == null || next?.entry == null) {
        return false;
      }
      glyph.xAdvance += current!.exit!.x - next!.entry!.x;
      list[list.index + 1].leadingY += current.exit!.y - next.entry!.y;
      return true;
    }
    if (type == 5) {
      return _positionMark(glyph, list, ligatureAnchors);
    }
    if (type == 6) {
      return _positionMark(glyph, list, <int, List<List<GposAnchor?>>>{
        for (final MapEntry<int, List<GposAnchor?>> entry
            in mark2Anchors.entries)
          entry.key: <List<GposAnchor?>>[entry.value],
      }, markToMark: true);
    }
    if (type == 4) {
      return _positionBaseMark(glyph, list);
    }
    return false;
  }

  GposPairValue? _getClassPairValue(int first, int second) {
    final int class1 = firstGlyphClasses[first] ?? 0;
    final int class2 = secondGlyphClasses[second] ?? 0;
    if (class1 < 0 ||
        class1 >= classPairAdjustments.length ||
        class2 < 0 ||
        class2 >= classPairAdjustments[class1].length) {
      return null;
    }
    return classPairAdjustments[class1][class2];
  }

  bool _positionBaseMark(OtfGlyphInfo mark, OtfGlyphInfoList list) {
    final GposMarkAnchor? markAnchor = markAnchors[mark.index];
    if (markAnchor == null) {
      return false;
    }
    for (int i = list.index - 1; i >= list.start; i--) {
      final List<GposAnchor?>? anchors = baseAnchors[list[i].index];
      if (anchors == null || markAnchor.markClass >= anchors.length) {
        continue;
      }
      final GposAnchor? baseAnchor = anchors[markAnchor.markClass];
      if (baseAnchor != null) {
        mark.leadingX += baseAnchor.x - markAnchor.anchor.x;
        mark.leadingY += baseAnchor.y - markAnchor.anchor.y;
        return true;
      }
    }
    return false;
  }

  bool _positionMark(
    OtfGlyphInfo mark,
    OtfGlyphInfoList list,
    Map<int, List<List<GposAnchor?>>> bases, {
    bool markToMark = false,
  }) {
    final GposMarkAnchor? markAnchor = markAnchors[mark.index];
    if (markAnchor == null) {
      return false;
    }
    for (int i = list.index - 1; i >= list.start; i--) {
      final List<List<GposAnchor?>>? components = bases[list[i].index];
      if (components == null || components.isEmpty) {
        continue;
      }
      final List<GposAnchor?> anchors = components.last;
      if (markAnchor.markClass >= anchors.length) {
        continue;
      }
      final GposAnchor? baseAnchor = anchors[markAnchor.markClass];
      if (baseAnchor != null) {
        mark.leadingX += baseAnchor.x - markAnchor.anchor.x;
        mark.leadingY += baseAnchor.y - markAnchor.anchor.y;
        return true;
      }
      if (markToMark) {
        continue;
      }
    }
    return false;
  }
}

class GposValue {
  GposValue({
    this.xPlacement = 0,
    this.yPlacement = 0,
    this.xAdvance = 0,
    this.yAdvance = 0,
  });

  int xPlacement;
  int yPlacement;
  int xAdvance;
  int yAdvance;

  void apply(OtfGlyphInfo glyph) {
    glyph.leadingX += xPlacement;
    glyph.leadingY += yPlacement;
    glyph.xAdvance += xAdvance;
    glyph.yAdvance += yAdvance;
  }
}

class GposPairValue {
  GposPairValue(this.first, this.second);

  final GposValue first;
  final GposValue second;
}

class GposAnchor {
  const GposAnchor(this.x, this.y);

  final int x;
  final int y;
}

class GposMarkAnchor {
  const GposMarkAnchor(this.markClass, this.anchor);

  final int markClass;
  final GposAnchor anchor;
}

class GposAnchorPair {
  const GposAnchorPair(this.entry, this.exit);

  final GposAnchor? entry;
  final GposAnchor? exit;
}
