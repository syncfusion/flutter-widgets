/// Parses the OpenType `ScriptList` table.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.ScriptRecordReader`.
class ScriptRecordReader {
  ScriptRecordReader();

  /// Parses the `ScriptList` table from the font bytes.
  void parse(List<int> tableBytes, int offset, int count) {
    // TODO(parse): implement when wiring up real font bytes.
    scripts = <String, ScriptRecordShim>{};
  }

  /// Script tag → script record.
  Map<String, ScriptRecordShim> scripts = <String, ScriptRecordShim>{};
}

/// Minimal `ScriptRecord` representation used during parsing.
class ScriptRecordShim {
  ScriptRecordShim();

  /// Default language system.
  int defaultLanguage = -1;

  /// Language tag → language system index.
  Map<String, int> languages = <String, int>{};
}
