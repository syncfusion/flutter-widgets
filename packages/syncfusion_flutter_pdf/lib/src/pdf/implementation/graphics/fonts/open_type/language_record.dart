/// Represents an OpenType language-system record (the default `LangSys`
/// table referenced from a `ScriptRecord`).
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.LanguageRecord` class.
class LanguageRecord {
  LanguageRecord();

  /// Lookup order (feature indices) excluding required features.
  List<int> lookupOrder = <int>[];

  /// Index of the required feature in `GSUB.FeatureList`, or `-1`.
  int requiredFeatureIndex = -1;

  /// Indices of feature records that apply to this language.
  List<int> featureIndices = <int>[];

  List<int> get records => featureIndices;
}

/// Per-script record exposed by `GSUB` and `GPOS` tables.
///
/// Mirrors the .NET `ScriptRecord` struct used during binary parsing.
class ScriptRecord {
  ScriptRecord();

  /// Offset of the default `LangSys` table (relative to the start of
  /// the `ScriptTable`).
  int defaultLanguage = -1;

  /// Language tag → language system table offset.
  Map<String, int> languages = <String, int>{};

  LanguageRecord? defaultLanguageRecord;
  Map<String, LanguageRecord> languageRecords = <String, LanguageRecord>{};
}

class FeatureRecord {
  FeatureRecord(this.tag, this.lookupIndices);

  final String tag;
  final List<int> lookupIndices;
}

class FeatureList {
  FeatureList(this.records);

  final List<FeatureRecord> records;
}
