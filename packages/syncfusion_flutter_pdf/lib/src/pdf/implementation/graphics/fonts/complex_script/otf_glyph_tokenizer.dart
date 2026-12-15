import 'otf_glyph_info.dart';

/// Splits an `OtfGlyphInfoList` into word / line sub-blocks for
/// measurements applied by the OTF text pipeline.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OtfGlyphTokenizer`
/// class.  The host font-formatting concerns (`PdfTrueTypeFont`,
/// `PdfStringFormat`) are intentionally out of scope for this port —
/// width calculations live in the higher-level
/// `DrawOpenTypeString*` methods.
class OtfGlyphTokenizer {
  OtfGlyphTokenizer();

  OtfGlyphTokenizer.withList(OtfGlyphInfoList this.glyphInfoList)
    : position = 0;

  OtfGlyphInfoList? glyphInfoList;
  int position = 0;

  /// Read the next whitespace-delimited word starting at [position].
  /// Returns the glyphs and emits the joined text via [text].
  List<OtfGlyphInfo> readWord({required StringBuilder text}) {
    final StringBuffer builder = StringBuffer();
    final List<OtfGlyphInfo> newList = <OtfGlyphInfo>[];
    final OtfGlyphInfoList? list = glyphInfoList;
    if (list == null) {
      text.clear();
      return newList;
    }
    int pos = position;
    for (; pos < list.glyphs.length; pos++) {
      final OtfGlyphInfo glyph = list.glyphs[pos];
      final bool isWhitespace = glyph.index != 3 && glyph.charCode != 32;
      if (isWhitespace || glyph.unsupportedGlyph) {
        newList.add(glyph);
        if (glyph.characters != null) {
          glyph.characters!.forEach(builder.write);
        }
      } else {
        if (newList.isEmpty) {
          newList.add(glyph);
          if (glyph.characters != null) {
            glyph.characters!.forEach(builder.write);
          }
        }
        if (pos == position) {
          position++;
        } else {
          position = pos;
        }
        break;
      }
    }
    if (pos == list.glyphs.length) {
      position = pos;
    }
    text
      ..clear()
      ..write(builder.toString());
    return newList;
  }

  /// Splits the supplied [glyphs] into whitespace-delimited blocks,
  /// skipping pure-whitespace words and the leading-whitespace word.
  List<List<OtfGlyphInfo>> splitGlyphs(List<OtfGlyphInfo> glyphs) {
    final List<List<OtfGlyphInfo>> result = <List<OtfGlyphInfo>>[];
    List<OtfGlyphInfo> newList = <OtfGlyphInfo>[];
    for (int i = 0; i < glyphs.length; i++) {
      final OtfGlyphInfo glyph = glyphs[i];
      if (glyph.index != 3 && glyph.charCode != 32) {
        newList.add(glyph);
      } else {
        if (newList.isNotEmpty) {
          if (newList.length == 1 && newList[0].index == 32) {
            // Skip pure-whitespace word.
          } else {
            result.add(List<OtfGlyphInfo>.from(newList));
            newList = <OtfGlyphInfo>[];
          }
        }
      }
    }
    if (newList.isNotEmpty) {
      result.add(newList);
    }
    return result;
  }

  /// Removes trailing whitespace glyphs from [glyphList].
  OtfGlyphInfoList? trimEndSpaces(OtfGlyphInfoList glyphList) {
    for (int i = glyphList.glyphs.length - 1; i >= 0; i--) {
      if (glyphList.glyphs[i].index != 3 &&
          glyphList.glyphs[i].charCode != 32) {
        break;
      } else {
        glyphList.glyphs.removeAt(glyphList.glyphs.length - 1);
      }
    }
    return OtfGlyphInfoList(glyphList.glyphs, 0, glyphList.glyphs.length);
  }

  /// Removes leading whitespace glyphs from [glyphList].
  OtfGlyphInfoList? trimStartSpaces(OtfGlyphInfoList glyphList) {
    for (int i = 0; i <= glyphList.glyphs.length - 1; i++) {
      if (glyphList.glyphs[i].index != 3 &&
          glyphList.glyphs[i].charCode != 32) {
        break;
      } else {
        glyphList.glyphs.removeAt(0);
      }
    }
    return OtfGlyphInfoList(glyphList.glyphs, 0, glyphList.glyphs.length);
  }
}

/// Tiny mutable string buffer wrapper used by
/// [OtfGlyphTokenizer.readWord] for the `text` out-parameter.
class StringBuilder {
  StringBuilder([String initial = '']) : _value = initial;
  String _value;

  String get value => _value;
  int get length => _value.length;

  void clear() => _value = '';

  void write(Object? value) {
    _value += value?.toString() ?? '';
  }

  void writeLine([Object? value = '']) {
    _value += '${value ?? ''}\n';
  }

  @override
  String toString() => _value;
}
