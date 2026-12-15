import '../../../io/big_endian_reader.dart';
import '../complex_script/otf_glyph_info.dart';
import 'cdef_table.dart';
import 'gdef_table.dart';
import 'gpos_table.dart';
import 'gsub_table.dart';
import 'language_record.dart';
import 'lookup_sub_table.dart';
import 'lookup_sub_table1.dart';
import 'lookup_sub_table2.dart';
import 'lookup_sub_table3.dart';
import 'lookup_sub_table4.dart';
import 'lookup_sub_table5.dart';
import 'lookup_sub_table6.dart';
import 'lookup_table.dart';
import 'lookup_table2.dart';

/// Base OpenType table reader.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OpenType.OtfTable`.
/// Responsible for parsing the font's table directory and exposing
/// `GSUB`, `GPOS`, `GDEF`, and `cmap` accessors used by the shaping
/// pipeline.
class OtfTable {
  OtfTable();

  /// Byte content of the `cmap` table (parsed lazily on first
  /// `getGlyph` / `getCmap` call).
  List<int>? _cmapBytes;

  /// Byte content of the `GSUB` table.
  List<int>? _gsubBytes;

  /// Byte content of the `GPOS` table.
  List<int>? _gposBytes;

  /// Byte content of the `GDEF` table.
  List<int>? _gdefBytes;

  /// Parsed `cmap` mapping (`unicode codepoint` → `glyph id`).
  Map<int, int> _charToGlyph = <int, int>{};

  /// Parsed `GSUB` table.
  GSUBTable? _gsub;

  /// Parsed `GPOS` table.
  GPOSTable? _gpos;

  /// Parsed `GDEF` table.
  GDEFTable? _gdef;

  /// Parsed `CDEF` table (part of `GDEF`).
  CDEFTable? _cdef;

  /// `true` once the lazy `cmap` parse has run.
  bool _cmapLoaded = false;

  /// Initializes the table reader with the raw bytes of the font's
  /// `cmap`, `GSUB`, `GPOS`, and `GDEF` sub-tables.
  ///
  /// Each parameter may be `null` if the font doesn't ship the
  /// corresponding table.
  void initialize({
    List<int>? cmapBytes,
    List<int>? gsubBytes,
    List<int>? gposBytes,
    List<int>? gdefBytes,
  }) {
    _cmapBytes = cmapBytes;
    _gsubBytes = gsubBytes;
    _gposBytes = gposBytes;
    _gdefBytes = gdefBytes;
    _cmapLoaded = false;
    _charToGlyph = <int, int>{};
    _gsub = null;
    _gpos = null;
    _gdef = null;
    _cdef = null;
  }

  /// Returns the glyph id for [code] using the parsed `cmap`.
  ///
  /// When no `cmap` is loaded the method returns `code` as a
  /// identity-mapping fallback so that downstream code can still run.
  int getGlyph(int code) {
    if (!_cmapLoaded) {
      _parseCmap();
    }
    return _charToGlyph[code] ?? code;
  }

  /// Builds an [OtfGlyphInfo] for the given Unicode [code], looking
  /// the glyph id up in `cmap` and reading its advance width from
  /// [widthTable] (or `0` if no width was supplied).
  OtfGlyphInfo buildGlyphInfo(int code, {double width = 0}) {
    final int glyphId = getGlyph(code);
    return OtfGlyphInfo(code, glyphId, width);
  }

  /// Returns the parsed `GSUB` table, parsing the bytes on first
  /// access.
  GSUBTable? get gsub {
    if (_gsubBytes == null) {
      return null;
    }
    _gsub ??= _parseGsub(_gsubBytes!);
    return _gsub;
  }

  /// Returns the parsed `GPOS` table.
  GPOSTable? get gpos {
    if (_gposBytes == null) {
      return null;
    }
    _gpos ??= _parseGpos(_gposBytes!);
    return _gpos;
  }

  /// Returns the parsed `GDEF` table.
  GDEFTable? get gdef {
    if (_gdefBytes == null) {
      return null;
    }
    _gdef ??= _parseGdef(_gdefBytes!);
    return _gdef;
  }

  /// Returns the parsed `CDEF` table (extracted from `GDEF`).
  CDEFTable? get cdef => _cdef;

  // ----- cmap parsing -----------------------------------------------------

  void _parseCmap() {
    _cmapLoaded = true;
    final List<int>? bytes = _cmapBytes;
    if (bytes == null || bytes.isEmpty) {
      return;
    }
    final BigEndianReader reader = BigEndianReader(bytes);
    final int version = reader.readUInt16();
    if (version != 0) {
      return; // unsupported cmap version
    }
    final int numTables = reader.readUInt16();
    for (int i = 0; i < numTables; i++) {
      final int platformID = reader.readUInt16();
      final int encodingID = reader.readUInt16();
      final int subtableOffset = reader.readUInt32();
      // Prefer the Microsoft Unicode (3,1) or Microsoft UCS-4 (3,10)
      // sub-table when present.
      final bool preferred =
          (platformID == 3 && (encodingID == 1 || encodingID == 10)) ||
          (platformID == 0 && encodingID < 4);
      if (preferred || _charToGlyph.isEmpty) {
        _parseCmapSubtable(bytes, subtableOffset);
        if (preferred) {
          return;
        }
      }
    }
  }

  void _parseCmapSubtable(List<int> bytes, int offset) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    final int format = reader.readUInt16();
    switch (format) {
      case 4:
        _parseCmapFormat4(reader);
        break;
      case 6:
        _parseCmapFormat6(reader);
        break;
      case 12:
        _parseCmapFormat12(reader);
        break;
      default:
        // Format 0/2/8/10/13/14 are not currently needed.
        break;
    }
  }

  void _parseCmapFormat4(BigEndianReader reader) {
    final int length = reader.readUInt16();
    final int segCountX2 = reader.readUInt16();
    final int segCount = segCountX2 ~/ 2;
    final List<int> endCode = reader.readUInt16Array(segCount);
    reader.readUInt16(); // reservedPad
    final List<int> startCode = reader.readUInt16Array(segCount);
    final List<int> idDelta = reader.readUInt16Array(segCount);
    final List<int> idRangeOffset = reader.readUInt16Array(segCount);
    final int glyphIdArrayStart = reader.position;
    for (int i = 0; i < segCount; i++) {
      if (startCode[i] == 0xFFFF) {
        continue;
      }
      for (int c = startCode[i]; c <= endCode[i]; c++) {
        int glyphId;
        if (idRangeOffset[i] == 0) {
          glyphId = (c + idDelta[i]) & 0xFFFF;
        } else {
          final int glyphIdArrayIndex =
              (idRangeOffset[i] ~/ 2) + (c - startCode[i]) + i - segCount;
          final int absolute = glyphIdArrayStart + glyphIdArrayIndex * 2;
          if (absolute < 0 || absolute + 2 > reader.position + length) {
            continue;
          }
          reader.seek(absolute);
          glyphId = reader.readUInt16();
          if (glyphId != 0) {
            glyphId = (glyphId + idDelta[i]) & 0xFFFF;
          }
        }
        if (glyphId != 0) {
          _charToGlyph[c] = glyphId;
        }
      }
    }
  }

  void _parseCmapFormat6(BigEndianReader reader) {
    final int firstCode = reader.readUInt16();
    final int entryCount = reader.readUInt16();
    for (int i = 0; i < entryCount; i++) {
      final int glyphId = reader.readUInt16();
      if (glyphId != 0) {
        _charToGlyph[firstCode + i] = glyphId;
      }
    }
  }

  void _parseCmapFormat12(BigEndianReader reader) {
    final int numGroups = reader.readUInt32();
    for (int i = 0; i < numGroups; i++) {
      final int startCharCode = reader.readUInt32();
      final int endCharCode = reader.readUInt32();
      int startGlyphID = reader.readUInt32();
      for (int c = startCharCode; c <= endCharCode; c++) {
        _charToGlyph[c] = startGlyphID;
        startGlyphID++;
      }
    }
  }

  // ----- GSUB parsing -----------------------------------------------------

  GSUBTable _parseGsub(List<int> bytes) {
    final GSUBTable table = GSUBTable();
    final BigEndianReader reader = BigEndianReader(bytes);
    final int version = reader.readUInt32();
    if (version != 0x00010000) {
      return table; // unsupported
    }
    final int scriptListOffset = reader.readUInt16();
    final int featureListOffset = reader.readUInt16();
    final int lookupListOffset = reader.readUInt16();
    _parseScriptList(bytes, scriptListOffset, table);
    _parseFeatureList(bytes, featureListOffset, table);
    _parseLookupList(bytes, lookupListOffset, table, isGpos: false);
    return table;
  }

  GPOSTable _parseGpos(List<int> bytes) {
    final GPOSTable table = GPOSTable();
    final BigEndianReader reader = BigEndianReader(bytes);
    final int version = reader.readUInt32();
    if (version != 0x00010000 && version != 0x00010002) {
      return table; // unsupported
    }
    final int scriptListOffset = reader.readUInt16();
    final int featureListOffset = reader.readUInt16();
    final int lookupListOffset = reader.readUInt16();
    _parseScriptListGpos(bytes, scriptListOffset, table);
    _parseFeatureListGpos(bytes, featureListOffset, table);
    _parseLookupList(bytes, lookupListOffset, table, isGpos: true);
    return table;
  }

  GDEFTable _parseGdef(List<int> bytes) {
    final GDEFTable table = GDEFTable();
    final BigEndianReader reader = BigEndianReader(bytes);
    final int version = reader.readUInt32();
    if (version != 0x00010000 && version != 0x00010002) {
      return table;
    }
    final int glyphClassDefOffset = reader.readUInt16();
    if (glyphClassDefOffset > 0) {
      _cdef = CDEFTable();
      _parseClassDef(bytes, glyphClassDefOffset, _cdef!);
      table.glyphClasses = _cdef!.glyphClass;
    }
    return table;
  }

  void _parseScriptList(List<int> bytes, int offset, GSUBTable table) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    final int scriptCount = reader.readUInt16();
    for (int i = 0; i < scriptCount; i++) {
      final String tag = reader.readTag();
      final int scriptOffset = reader.readUInt16();
      final int absoluteOffset = offset + scriptOffset;
      table.scripts[tag] = _readScriptRecord(bytes, absoluteOffset);
    }
  }

  void _parseScriptListGpos(List<int> bytes, int offset, GPOSTable table) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    final int scriptCount = reader.readUInt16();
    for (int i = 0; i < scriptCount; i++) {
      final String tag = reader.readTag();
      final int scriptOffset = reader.readUInt16();
      final int absoluteOffset = offset + scriptOffset;
      table.scripts[tag] = _readScriptRecord(bytes, absoluteOffset);
    }
  }

  void _parseFeatureList(List<int> bytes, int offset, GSUBTable table) {
    final List<FeatureRecord> records = _readFeatureRecords(bytes, offset);
    table.otFeature = FeatureList(records);
    for (final FeatureRecord record in records) {
      table.features[record.tag] = record.lookupIndices;
    }
  }

  void _parseFeatureListGpos(List<int> bytes, int offset, GPOSTable table) {
    final List<FeatureRecord> records = _readFeatureRecords(bytes, offset);
    table.otFeature = FeatureList(records);
    for (final FeatureRecord record in records) {
      table.features[record.tag] = record.lookupIndices;
    }
  }

  List<FeatureRecord> _readFeatureRecords(List<int> bytes, int offset) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int count = reader.readUInt16();
    final List<MapEntry<String, int>> records = <MapEntry<String, int>>[];
    for (int i = 0; i < count; i++) {
      records.add(MapEntry<String, int>(reader.readTag(), reader.readUInt16()));
    }
    return records
        .map(
          (MapEntry<String, int> record) => FeatureRecord(
            record.key,
            _readFeatureTable(bytes, offset + record.value),
          ),
        )
        .toList();
  }

  List<int> _readFeatureTable(List<int> bytes, int offset) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    reader.readUInt16(); // FeatureParams offset is unused by shaping.
    final int lookupCount = reader.readUInt16();
    return reader.readUInt16Array(lookupCount);
  }

  ScriptRecord _readScriptRecord(List<int> bytes, int offset) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    final ScriptRecord record = ScriptRecord();
    final int defaultLangSysOffset = reader.readUInt16();
    if (defaultLangSysOffset > 0) {
      record.defaultLanguage = offset + defaultLangSysOffset;
      record.defaultLanguageRecord = _readLanguageRecord(
        bytes,
        offset + defaultLangSysOffset,
      );
    }
    final int langSysCount = reader.readUInt16();
    for (int i = 0; i < langSysCount; i++) {
      final String langTag = reader.readTag();
      final int langSysOffset = reader.readUInt16();
      record.languages[langTag] = offset + langSysOffset;
      record.languageRecords[langTag] = _readLanguageRecord(
        bytes,
        offset + langSysOffset,
      );
    }
    return record;
  }

  LanguageRecord _readLanguageRecord(List<int> bytes, int offset) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final LanguageRecord record = LanguageRecord();
    reader.readUInt16();
    final int requiredFeatureIndex = reader.readUInt16();
    record.requiredFeatureIndex = requiredFeatureIndex == 0xFFFF
        ? -1
        : requiredFeatureIndex;
    final int featureCount = reader.readUInt16();
    record.featureIndices = reader.readUInt16Array(featureCount);
    if (record.requiredFeatureIndex >= 0 &&
        !record.featureIndices.contains(record.requiredFeatureIndex)) {
      record.featureIndices.insert(0, record.requiredFeatureIndex);
    }
    return record;
  }

  void _parseLookupList(
    List<int> bytes,
    int offset,
    Object table, {
    required bool isGpos,
  }) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    final int lookupCount = reader.readUInt16();
    final List<Object> lookups = isGpos
        ? (table as GPOSTable).lookups
        : (table as GSUBTable).lookups;
    for (int i = 0; i < lookupCount; i++) {
      final int lookupOffset = reader.readUInt16();
      lookups.add(_parseLookup(bytes, offset + lookupOffset, isGpos));
    }
    if (!isGpos) {
      final List<LookupTable> typedLookups = lookups.cast<LookupTable>();
      for (final LookupTable lookup in typedLookups) {
        for (final LookupSubTable subTable in lookup.subTables) {
          if (subTable is LookupSubTable5) {
            subTable.lookupList = typedLookups;
          } else if (subTable is LookupSubTable6) {
            subTable.lookupList = typedLookups;
          }
        }
      }
    }
  }

  LookupTable _parseLookup(List<int> bytes, int offset, bool isGpos) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    final int type = reader.readUInt16();
    final int flags = reader.readUInt16();
    final int count = reader.readUInt16();
    final List<int> offsets = reader.readUInt16Array(count);
    if ((flags & 0x0010) != 0) {
      reader.readUInt16();
    }
    final LookupTable lookup = LookupTable2()
      ..lookupFlag = flags
      ..lookupType = type;
    for (final int subTableOffset in offsets) {
      final int subTableStart = offset + subTableOffset;
      int actualType = type;
      int actualOffset = subTableStart;
      if (type == 7) {
        final BigEndianReader extensionReader = BigEndianReader(bytes)
          ..seek(subTableStart);
        if (extensionReader.readUInt16() != 1) {
          continue;
        }
        actualType = extensionReader.readUInt16();
        actualOffset = subTableStart + extensionReader.readUInt32();
      } else if (isGpos && type == 9) {
        final BigEndianReader extensionReader = BigEndianReader(bytes)
          ..seek(subTableStart);
        if (extensionReader.readUInt16() != 1) {
          continue;
        }
        actualType = extensionReader.readUInt16();
        actualOffset = subTableStart + extensionReader.readUInt32();
      }
      final dynamic subTable = isGpos
          ? _parseGposSubTable(bytes, actualOffset, actualType)
          : _parseGsubSubTable(bytes, actualOffset, actualType);
      if (subTable != null) {
        lookup.subTables.add(subTable as LookupSubTable);
      }
    }
    return lookup;
  }

  GposPositioningSubTable? _parseGposSubTable(
    List<int> bytes,
    int offset,
    int type,
  ) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int format = reader.readUInt16();
    final int coverageOffset = reader.readUInt16();
    final List<int> coverage = _readCoverage(bytes, offset + coverageOffset);
    final GposPositioningSubTable result = GposPositioningSubTable(type);
    if (type == 1) {
      final int valueFormat = reader.readUInt16();
      if (format == 1) {
        final GposValue value = _readGposValue(reader, valueFormat);
        for (final int glyph in coverage) {
          result.singleAdjustments[glyph] = value;
        }
      } else if (format == 2) {
        final int count = reader.readUInt16();
        for (int i = 0; i < count && i < coverage.length; i++) {
          result.singleAdjustments[coverage[i]] = _readGposValue(
            reader,
            valueFormat,
          );
        }
      }
      return result;
    }
    if (type == 2) {
      final int valueFormat1 = reader.readUInt16();
      final int valueFormat2 = reader.readUInt16();
      if (format == 1) {
        final int pairSetCount = reader.readUInt16();
        final List<int> pairSetOffsets = reader.readUInt16Array(pairSetCount);
        for (int i = 0; i < pairSetCount && i < coverage.length; i++) {
          final BigEndianReader pairReader = BigEndianReader(bytes)
            ..seek(offset + pairSetOffsets[i]);
          final int pairCount = pairReader.readUInt16();
          final Map<int, GposPairValue> pairs = <int, GposPairValue>{};
          for (int j = 0; j < pairCount; j++) {
            final int secondGlyph = pairReader.readUInt16();
            pairs[secondGlyph] = GposPairValue(
              _readGposValue(pairReader, valueFormat1),
              _readGposValue(pairReader, valueFormat2),
            );
          }
          result.pairAdjustments[coverage[i]] = pairs;
        }
      } else if (format == 2) {
        final int classDef1Offset = reader.readUInt16();
        final int classDef2Offset = reader.readUInt16();
        result.firstGlyphClasses = _readClassDefinition(
          bytes,
          offset + classDef1Offset,
        );
        result.secondGlyphClasses = _readClassDefinition(
          bytes,
          offset + classDef2Offset,
        );
        final int class1Count = reader.readUInt16();
        final int class2Count = reader.readUInt16();
        for (int i = 0; i < class1Count; i++) {
          final List<GposPairValue> row = <GposPairValue>[];
          for (int j = 0; j < class2Count; j++) {
            row.add(
              GposPairValue(
                _readGposValue(reader, valueFormat1),
                _readGposValue(reader, valueFormat2),
              ),
            );
          }
          result.classPairAdjustments.add(row);
        }
      }
      return result;
    }
    if (type == 3 && format == 1) {
      final int count = reader.readUInt16();
      for (int i = 0; i < count && i < coverage.length; i++) {
        final int entryOffset = reader.readUInt16();
        final int exitOffset = reader.readUInt16();
        result.cursiveAnchors[coverage[i]] = GposAnchorPair(
          entryOffset == 0
              ? null
              : _readGposAnchor(bytes, offset + entryOffset),
          exitOffset == 0 ? null : _readGposAnchor(bytes, offset + exitOffset),
        );
      }
      return result;
    }
    if (type == 4 && format == 1) {
      final int markCoverageOffset = reader.readUInt16();
      final int baseCoverageOffset = reader.readUInt16();
      final int classCount = reader.readUInt16();
      final int markArrayOffset = reader.readUInt16();
      final int baseArrayOffset = reader.readUInt16();
      result.markAnchors = _readMarkArray(
        bytes,
        offset + markArrayOffset,
        _readCoverage(bytes, offset + markCoverageOffset),
      );
      result.baseAnchors = _readBaseArray(
        bytes,
        offset + baseArrayOffset,
        classCount,
        _readCoverage(bytes, offset + baseCoverageOffset),
      );
      return result;
    }
    if (type == 5 && format == 1) {
      final int ligatureCoverageOffset = reader.readUInt16();
      final int classCount = reader.readUInt16();
      final int markArrayOffset = reader.readUInt16();
      final int ligatureArrayOffset = reader.readUInt16();
      result.markAnchors = _readMarkArray(
        bytes,
        offset + markArrayOffset,
        coverage,
      );
      final List<int> ligatureGlyphs = _readCoverage(
        bytes,
        offset + ligatureCoverageOffset,
      );
      final BigEndianReader ligatureReader = BigEndianReader(bytes)
        ..seek(offset + ligatureArrayOffset);
      final int ligatureCount = ligatureReader.readUInt16();
      final List<int> ligatureOffsets = ligatureReader.readUInt16Array(
        ligatureCount,
      );
      for (int i = 0; i < ligatureCount && i < ligatureGlyphs.length; i++) {
        final int attachStart =
            offset + ligatureArrayOffset + ligatureOffsets[i];
        final BigEndianReader attachReader = BigEndianReader(bytes)
          ..seek(attachStart);
        final int componentCount = attachReader.readUInt16();
        final List<List<GposAnchor?>> components = <List<GposAnchor?>>[];
        for (int c = 0; c < componentCount; c++) {
          final List<GposAnchor?> anchors = <GposAnchor?>[];
          for (int cls = 0; cls < classCount; cls++) {
            final int anchorOffset = attachReader.readUInt16();
            anchors.add(
              anchorOffset == 0
                  ? null
                  : _readGposAnchor(bytes, attachStart + anchorOffset),
            );
          }
          components.add(anchors);
        }
        result.ligatureAnchors[ligatureGlyphs[i]] = components;
      }
      return result;
    }
    if (type == 6 && format == 1) {
      final int mark2CoverageOffset = reader.readUInt16();
      final int classCount = reader.readUInt16();
      final int markArrayOffset = reader.readUInt16();
      final int mark2ArrayOffset = reader.readUInt16();
      result.markAnchors = _readMarkArray(
        bytes,
        offset + markArrayOffset,
        coverage,
      );
      final List<int> mark2Glyphs = _readCoverage(
        bytes,
        offset + mark2CoverageOffset,
      );
      final BigEndianReader mark2Reader = BigEndianReader(bytes)
        ..seek(offset + mark2ArrayOffset);
      final int mark2Count = mark2Reader.readUInt16();
      for (int i = 0; i < mark2Count && i < mark2Glyphs.length; i++) {
        final List<GposAnchor?> anchors = <GposAnchor?>[];
        for (int cls = 0; cls < classCount; cls++) {
          final int anchorOffset = mark2Reader.readUInt16();
          anchors.add(
            anchorOffset == 0
                ? null
                : _readGposAnchor(
                    bytes,
                    offset + mark2ArrayOffset + anchorOffset,
                  ),
          );
        }
        result.mark2Anchors[mark2Glyphs[i]] = anchors;
      }
      return result;
    }
    return null;
  }

  GposValue _readGposValue(BigEndianReader reader, int format) {
    final GposValue value = GposValue();
    if ((format & 0x0001) != 0) {
      value.xPlacement = reader.readInt16();
    }
    if ((format & 0x0002) != 0) {
      value.yPlacement = reader.readInt16();
    }
    if ((format & 0x0004) != 0) {
      value.xAdvance = reader.readInt16();
    }
    if ((format & 0x0008) != 0) {
      value.yAdvance = reader.readInt16();
    }
    for (int bit = 0x0010; bit <= 0x8000; bit <<= 1) {
      if ((format & bit) != 0) {
        reader.readUInt16();
      }
    }
    return value;
  }

  GposAnchor? _readGposAnchor(List<int> bytes, int offset) {
    if (offset <= 0 || offset + 6 > bytes.length) {
      return null;
    }
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int format = reader.readUInt16();
    final GposAnchor anchor = GposAnchor(
      reader.readInt16(),
      reader.readInt16(),
    );
    if (format == 2) {
      reader.readUInt16();
    } else if (format == 3) {
      reader.readUInt16();
      reader.readUInt16();
    }
    return anchor;
  }

  Map<int, GposMarkAnchor> _readMarkArray(
    List<int> bytes,
    int offset,
    List<int> glyphs,
  ) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int count = reader.readUInt16();
    final List<int> classes = <int>[];
    final List<int> anchorOffsets = <int>[];
    for (int i = 0; i < count; i++) {
      classes.add(reader.readUInt16());
      anchorOffsets.add(reader.readUInt16());
    }
    final Map<int, GposMarkAnchor> result = <int, GposMarkAnchor>{};
    for (int i = 0; i < count; i++) {
      final GposAnchor? anchor = _readGposAnchor(
        bytes,
        offset + anchorOffsets[i],
      );
      if (anchor != null && i < glyphs.length) {
        result[glyphs[i]] = GposMarkAnchor(classes[i], anchor);
      }
    }
    return result;
  }

  Map<int, List<GposAnchor?>> _readBaseArray(
    List<int> bytes,
    int offset,
    int classCount,
    List<int> glyphs,
  ) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int baseCount = reader.readUInt16();
    final List<List<int>> offsets = <List<int>>[];
    for (int i = 0; i < baseCount; i++) {
      offsets.add(reader.readUInt16Array(classCount));
    }
    final Map<int, List<GposAnchor?>> result = <int, List<GposAnchor?>>{};
    for (int i = 0; i < baseCount && i < glyphs.length; i++) {
      result[glyphs[i]] = offsets[i]
          .map(
            (int anchorOffset) => anchorOffset == 0
                ? null
                : _readGposAnchor(bytes, offset + anchorOffset),
          )
          .toList();
    }
    return result;
  }

  Map<int, int> _readClassDefinition(List<int> bytes, int offset) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int format = reader.readUInt16();
    final Map<int, int> result = <int, int>{};
    if (format == 1) {
      final int start = reader.readUInt16();
      final int count = reader.readUInt16();
      for (int i = 0; i < count; i++) {
        result[start + i] = reader.readUInt16();
      }
    } else if (format == 2) {
      final int count = reader.readUInt16();
      for (int i = 0; i < count; i++) {
        final int start = reader.readUInt16();
        final int end = reader.readUInt16();
        final int glyphClass = reader.readUInt16();
        for (int glyph = start; glyph <= end; glyph++) {
          result[glyph] = glyphClass;
        }
      }
    }
    return result;
  }

  dynamic _parseGsubSubTable(List<int> bytes, int offset, int type) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int format = reader.readUInt16();
    if (type == 5) {
      return _parseContextSubTable5(bytes, offset, format);
    }
    if (type == 6) {
      return _parseContextSubTable6(bytes, offset, format);
    }
    final int coverageOffset = reader.readUInt16();
    final List<int> coverage = _readCoverage(bytes, offset + coverageOffset);
    switch (type) {
      case 1:
        final LookupSubTable1 subTable = LookupSubTable1();
        if (format == 1) {
          final int delta = reader.readInt16();
          for (final int glyph in coverage) {
            subTable.substitutions[glyph] = (glyph + delta) & 0xFFFF;
          }
        } else if (format == 2) {
          final int glyphCount = reader.readUInt16();
          for (int i = 0; i < glyphCount && i < coverage.length; i++) {
            subTable.substitutions[coverage[i]] = reader.readUInt16();
          }
        }
        return subTable;
      case 2:
      case 3:
        final int sequenceCount = reader.readUInt16();
        final List<int> sequenceOffsets = reader.readUInt16Array(sequenceCount);
        final Map<int, List<int>> mappings = <int, List<int>>{};
        for (int i = 0; i < sequenceCount && i < coverage.length; i++) {
          final BigEndianReader sequenceReader = BigEndianReader(bytes)
            ..seek(offset + sequenceOffsets[i]);
          final int glyphCount = sequenceReader.readUInt16();
          mappings[coverage[i]] = sequenceReader.readUInt16Array(glyphCount);
        }
        if (type == 2) {
          return LookupSubTable2()..substitutions = mappings;
        }
        return LookupSubTable3()..alternatives = mappings;
      case 4:
        final LookupSubTable4 subTable = LookupSubTable4();
        final int setCount = reader.readUInt16();
        final List<int> setOffsets = reader.readUInt16Array(setCount);
        for (int i = 0; i < setCount && i < coverage.length; i++) {
          final int setStart = offset + setOffsets[i];
          final BigEndianReader setReader = BigEndianReader(bytes)
            ..seek(setStart);
          final int ligatureCount = setReader.readUInt16();
          final List<int> ligatureOffsets = setReader.readUInt16Array(
            ligatureCount,
          );
          final List<LigatureRecord> records = <LigatureRecord>[];
          for (final int ligatureOffset in ligatureOffsets) {
            final BigEndianReader ligatureReader = BigEndianReader(bytes)
              ..seek(setStart + ligatureOffset);
            final LigatureRecord record = LigatureRecord()
              ..ligatureGlyph = ligatureReader.readUInt16();
            final int componentCount = ligatureReader.readUInt16();
            record.components = ligatureReader.readUInt16Array(
              componentCount - 1,
            );
            records.add(record);
          }
          subTable.ligatures[coverage[i]] = records;
        }
        return subTable;
      default:
        return null;
    }
  }

  LookupSubTable5? _parseContextSubTable5(
    List<int> bytes,
    int offset,
    int format,
  ) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset + 2);
    final LookupSubTable5 result = LookupSubTable5()..format = format;
    if (format == 1) {
      final int coverageOffset = reader.readUInt16();
      final List<int> coverage = _readCoverage(bytes, offset + coverageOffset);
      final int setCount = reader.readUInt16();
      final List<int> setOffsets = reader.readUInt16Array(setCount);
      for (int i = 0; i < setCount && i < coverage.length; i++) {
        if (setOffsets[i] == 0) {
          continue;
        }
        final int setStart = offset + setOffsets[i];
        final BigEndianReader setReader = BigEndianReader(bytes)
          ..seek(setStart);
        final int ruleCount = setReader.readUInt16();
        final List<int> ruleOffsets = setReader.readUInt16Array(ruleCount);
        for (final int ruleOffset in ruleOffsets) {
          final BigEndianReader ruleReader = BigEndianReader(bytes)
            ..seek(setStart + ruleOffset);
          final int glyphCount = ruleReader.readUInt16();
          final int recordCount = ruleReader.readUInt16();
          final List<Set<int>> input = <Set<int>>[
            <int>{coverage[i]},
          ];
          for (final int glyph in ruleReader.readUInt16Array(glyphCount - 1)) {
            input.add(<int>{glyph});
          }
          _addContextRule(
            result.rules,
            coverage[i],
            ContextualRule(
              input: input,
              lookupRecords: _readContextLookupRecords(ruleReader, recordCount),
            ),
          );
        }
      }
      return result;
    }
    if (format == 3) {
      final int glyphCount = reader.readUInt16();
      final int recordCount = reader.readUInt16();
      final List<int> coverageOffsets = reader.readUInt16Array(glyphCount);
      final List<Set<int>> input = coverageOffsets
          .map((int value) => _readCoverage(bytes, offset + value).toSet())
          .toList();
      if (input.isNotEmpty) {
        final ContextualRule rule = ContextualRule(
          input: input,
          lookupRecords: _readContextLookupRecords(reader, recordCount),
        );
        for (final int glyph in input.first) {
          _addContextRule(result.rules, glyph, rule);
        }
      }
      return result;
    }
    return null;
  }

  LookupSubTable6? _parseContextSubTable6(
    List<int> bytes,
    int offset,
    int format,
  ) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset + 2);
    final LookupSubTable6 result = LookupSubTable6()..format = format;
    if (format == 1) {
      final int coverageOffset = reader.readUInt16();
      final List<int> coverage = _readCoverage(bytes, offset + coverageOffset);
      final int setCount = reader.readUInt16();
      final List<int> setOffsets = reader.readUInt16Array(setCount);
      for (int i = 0; i < setCount && i < coverage.length; i++) {
        if (setOffsets[i] == 0) {
          continue;
        }
        final int setStart = offset + setOffsets[i];
        final BigEndianReader setReader = BigEndianReader(bytes)
          ..seek(setStart);
        final int ruleCount = setReader.readUInt16();
        final List<int> ruleOffsets = setReader.readUInt16Array(ruleCount);
        for (final int ruleOffset in ruleOffsets) {
          final BigEndianReader ruleReader = BigEndianReader(bytes)
            ..seek(setStart + ruleOffset);
          final int backtrackCount = ruleReader.readUInt16();
          final List<Set<int>> backtrack = ruleReader
              .readUInt16Array(backtrackCount)
              .map((int glyph) => <int>{glyph})
              .toList();
          final int inputCount = ruleReader.readUInt16();
          final List<Set<int>> input = <Set<int>>[
            <int>{coverage[i]},
          ];
          for (final int glyph in ruleReader.readUInt16Array(inputCount - 1)) {
            input.add(<int>{glyph});
          }
          final int lookaheadCount = ruleReader.readUInt16();
          final List<Set<int>> lookahead = ruleReader
              .readUInt16Array(lookaheadCount)
              .map((int glyph) => <int>{glyph})
              .toList();
          final int recordCount = ruleReader.readUInt16();
          _addContextRule(
            result.rules,
            coverage[i],
            ContextualRule(
              input: input,
              backtrack: backtrack,
              lookahead: lookahead,
              lookupRecords: _readContextLookupRecords(ruleReader, recordCount),
            ),
          );
        }
      }
      return result;
    }
    if (format == 3) {
      final int backtrackCount = reader.readUInt16();
      final List<int> backtrackOffsets = reader.readUInt16Array(backtrackCount);
      final List<Set<int>> backtrack = backtrackOffsets
          .map((int value) => _readCoverage(bytes, offset + value).toSet())
          .toList();
      final int inputCount = reader.readUInt16();
      final List<int> inputOffsets = reader.readUInt16Array(inputCount);
      final List<Set<int>> input = inputOffsets
          .map((int value) => _readCoverage(bytes, offset + value).toSet())
          .toList();
      final int lookaheadCount = reader.readUInt16();
      final List<int> lookaheadOffsets = reader.readUInt16Array(lookaheadCount);
      final List<Set<int>> lookahead = lookaheadOffsets
          .map((int value) => _readCoverage(bytes, offset + value).toSet())
          .toList();
      final int recordCount = reader.readUInt16();
      if (input.isNotEmpty) {
        final ContextualRule rule = ContextualRule(
          input: input,
          backtrack: backtrack,
          lookahead: lookahead,
          lookupRecords: _readContextLookupRecords(reader, recordCount),
        );
        for (final int glyph in input.first) {
          _addContextRule(result.rules, glyph, rule);
        }
      }
      return result;
    }
    return null;
  }

  void _addContextRule(
    Map<int, List<ContextualRule>> rules,
    int firstGlyph,
    ContextualRule rule,
  ) {
    (rules[firstGlyph] ??= <ContextualRule>[]).add(rule);
  }

  List<ContextLookupRecord> _readContextLookupRecords(
    BigEndianReader reader,
    int count,
  ) {
    final List<ContextLookupRecord> records = <ContextLookupRecord>[];
    for (int i = 0; i < count; i++) {
      records.add(
        ContextLookupRecord(reader.readUInt16(), reader.readUInt16()),
      );
    }
    return records;
  }

  List<int> _readCoverage(List<int> bytes, int offset) {
    final BigEndianReader reader = BigEndianReader(bytes)..seek(offset);
    final int format = reader.readUInt16();
    final List<int> glyphs = <int>[];
    if (format == 1) {
      final int count = reader.readUInt16();
      glyphs.addAll(reader.readUInt16Array(count));
    } else if (format == 2) {
      final int rangeCount = reader.readUInt16();
      for (int i = 0; i < rangeCount; i++) {
        final int start = reader.readUInt16();
        final int end = reader.readUInt16();
        reader.readUInt16();
        for (int glyph = start; glyph <= end; glyph++) {
          glyphs.add(glyph);
        }
      }
    }
    return glyphs;
  }

  void _parseClassDef(List<int> bytes, int offset, CDEFTable table) {
    final BigEndianReader reader = BigEndianReader(bytes);
    reader.seek(offset);
    final int format = reader.readUInt16();
    if (format == 1) {
      final int startGlyphID = reader.readUInt16();
      final int glyphCount = reader.readUInt16();
      for (int i = 0; i < glyphCount; i++) {
        final int cls = reader.readUInt16();
        if (cls != 0) {
          table.glyphClass[startGlyphID + i] = cls;
        }
      }
    } else if (format == 2) {
      final int classRangeCount = reader.readUInt16();
      for (int i = 0; i < classRangeCount; i++) {
        final int startGlyphID = reader.readUInt16();
        final int endGlyphID = reader.readUInt16();
        final int cls = reader.readUInt16();
        if (cls == 0) {
          continue;
        }
        for (int g = startGlyphID; g <= endGlyphID; g++) {
          table.glyphClass[g] = cls;
        }
      }
    }
  }
}

/// Compatibility stub used by the existing OpenType code while the
/// shaping pipeline is being progressively wired up.  Will be removed
/// once `OtfTable` is the sole entry point.
class OtfGlyphInfoStub {
  OtfGlyphInfoStub(this.code);
  final int code;
}
